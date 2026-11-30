import 'dart:async';

import 'abstractions/first_player_policy.dart';
import 'abstractions/game_clock.dart';
import 'abstractions/insufficient_cards_policy.dart';
import 'abstractions/random_source.dart';
import 'actions/action_result.dart';
import 'actions/game_action.dart';
import 'deck/deck_builder.dart';
import 'events/game_event.dart';
import 'mode/game_mode.dart';
import 'mode/session_engine.dart';
import 'models/card_colour.dart';
import 'models/card_type.dart';
import 'models/game_config.dart';
import 'models/game_phase.dart';
import 'models/game_state.dart';
import 'models/player.dart';
import 'models/turn_direction.dart';
import 'models/uno_card.dart';
import 'rules/card_matcher.dart';
import 'rules/draw_pile_manager.dart';
import 'rules/game_invariants.dart';
import 'rules/turn_manager.dart';

/// Authoritative, UI-independent state machine for UNO X.
///
/// Owns all deck setup, matching rules, turn rotation, +2/+4 penalties,
/// Skip/Reverse/Skip Everyone effects, UNO declaration timing, finishing order,
/// and draw-pile recycling.
class UnoGameEngine implements UnoSessionEngine {
  UnoGameEngine._(
    this._state,
    List<GameEvent> initialEvents,
    this._randomSource,
    this._clock,
    this._insufficientCardsPolicy,
    this._unoWindowDuration,
  ) {
    _eventHistory.addAll(initialEvents);
  }

  /// Creates and deals a brand-new match from a validated [GameConfig].
  factory UnoGameEngine.start({
    required GameConfig config,
    RandomSource? randomSource,
    GameClock? clock,
    FirstPlayerPolicy? firstPlayerPolicy,
    InsufficientCardsPolicy? insufficientCardsPolicy,
    Duration unoWindowDuration = const Duration(milliseconds: 2500),
  }) {
    if (unoWindowDuration <= Duration.zero) {
      throw ArgumentError.value(
        unoWindowDuration,
        'unoWindowDuration',
        'UNO declaration window duration must be positive.',
      );
    }

    final rng = randomSource ?? SystemRandomSource();
    final effectiveClock = clock ?? const SystemGameClock();
    final starterPolicy =
        firstPlayerPolicy ?? const ProvisionalFirstPlayerPolicy();
    final shortagePolicy =
        insufficientCardsPolicy ?? const UnresolvedInsufficientCardsPolicy();

    // 1. Build and shuffle the exact 116-card deck.
    final deck = List<UnoCard>.from(DeckBuilder.buildStandardDeck());
    rng.shuffle(deck);

    // 2. Deal 7 cards round-robin to each configured player.
    final hands = <List<UnoCard>>[
      for (var i = 0; i < config.players.length; i++) <UnoCard>[],
    ];
    for (var round = 0; round < GameConfig.initialHandSize; round++) {
      for (var p = 0; p < config.players.length; p++) {
        hands[p].add(deck.removeLast());
      }
    }

    final players = <Player>[
      for (var i = 0; i < config.players.length; i++)
        Player(
          id: config.players[i].id,
          name: config.players[i].name,
          kind: config.players[i].kind,
          hand: hands[i],
        ),
    ];

    // 3. Reveal opening cards until a coloured card is found.
    final discardPile = <UnoCard>[];
    final skippedWilds = <UnoCard>[];
    UnoCard? openingCard;

    while (deck.isNotEmpty) {
      final revealed = deck.removeLast();
      discardPile.add(revealed);
      if (revealed.colour != null) {
        openingCard = revealed;
        break;
      }
      skippedWilds.add(revealed);
    }

    if (openingCard == null || openingCard.colour == null) {
      throw StateError(
        'Failed to find an opening coloured card in the 116-card deck.',
      );
    }

    final activeColour = openingCard.colour!;
    const direction = TurnDirection.clockwise;
    final firstPlayerId = starterPolicy.selectFirstPlayerId(
      players: players,
      randomSource: rng,
    );
    if (!players.any((p) => p.id == firstPlayerId)) {
      throw ArgumentError(
        'FirstPlayerPolicy returned unknown player ID "$firstPlayerId".',
      );
    }

    final initialState = GameState(
      players: players,
      drawPile: deck,
      discardPile: discardPile,
      activeColour: activeColour,
      direction: direction,
      currentPlayerId: firstPlayerId,
      phase: GamePhase.awaitingPlayerAction,
      turnNumber: 1,
    );

    final initialEvents = <GameEvent>[
      GameStarted(
        playerIds: players.map((p) => p.id).toList(growable: false),
        firstPlayerId: firstPlayerId,
        direction: direction,
      ),
      CardsDealt(
        cardsPerPlayer: GameConfig.initialHandSize,
        playerCardCounts: {for (final p in players) p.id: p.cardCount},
      ),
      OpeningCardRevealed(
        openingCard: openingCard,
        skippedWildCards: List<UnoCard>.unmodifiable(skippedWilds),
        activeColour: activeColour,
      ),
      TurnStarted(playerId: firstPlayerId, turnNumber: 1),
    ];

    return UnoGameEngine._(
      initialState,
      initialEvents,
      rng,
      effectiveClock,
      shortagePolicy,
      unoWindowDuration,
    );
  }

  /// Restores an engine directly from a validated [GameState] snapshot.
  ///
  /// Primarily intended for deterministic scenario testing and future
  /// save/resume integration.
  factory UnoGameEngine.fromState({
    required GameState state,
    RandomSource? randomSource,
    GameClock? clock,
    InsufficientCardsPolicy? insufficientCardsPolicy,
    Duration unoWindowDuration = const Duration(milliseconds: 2500),
  }) {
    final check = GameInvariants.check(state);
    if (!check.isValid) {
      throw ArgumentError(
        'Invalid initial GameState: ${check.violations.join('; ')}',
      );
    }
    return UnoGameEngine._(
      state,
      const [],
      randomSource ?? SystemRandomSource(),
      clock ?? const SystemGameClock(),
      insufficientCardsPolicy ?? const UnresolvedInsufficientCardsPolicy(),
      unoWindowDuration,
    );
  }

  GameState _state;
  bool _isSubmitting = false;
  final RandomSource _randomSource;
  final GameClock _clock;
  final InsufficientCardsPolicy _insufficientCardsPolicy;
  final Duration _unoWindowDuration;

  final List<GameEvent> _eventHistory = <GameEvent>[];
  final StreamController<GameEvent> _eventController =
      StreamController<GameEvent>.broadcast();

  /// Current immutable game-state snapshot.
  @override
  GameState get state => _state;

  /// Monotonically incremented revision of [state].
  @override
  int get stateRevision => _state.stateRevision;

  /// Unmodifiable ordered log of all events emitted since engine creation.
  @override
  List<GameEvent> get eventHistory =>
      List<GameEvent>.unmodifiable(_eventHistory);

  /// Broadcast stream of domain events emitted by the engine.
  @override
  Stream<GameEvent> get events => _eventController.stream;

  /// Current active player, or `null` if the match has ended.
  @override
  Player? get currentPlayer => _state.currentPlayer;

  /// Stable ID of the current player, or `null` if the match has ended.
  @override
  String? get currentPlayerId => _state.currentPlayerId;

  /// Ordered list of finished player IDs (`1st`, `2nd`, ...).
  @override
  List<String> get finishedPlayerIds => _state.finishedOrder;

  /// Ordered list of finished [Player] snapshots.
  @override
  List<Player> get finishedPlayers => _state.finishedPlayers;

  @override
  GameMode get mode => GameMode.unoX;

  @override
  bool get supportsPointScoring => false;

  @override
  int? get classicGoalPoints => null;

  @override
  int get roundNumber => 1;

  @override
  bool get isRoundComplete => false;

  @override
  Map<String, int> get cumulativeScoresByPlayerId => const {};

  @override
  ClassicRoundSummary? get lastRoundSummary => null;

  /// Whether the match has finished.
  @override
  bool get isGameComplete => _state.isGameComplete;

  /// Whether the human player has finished.
  @override
  bool get isHumanFinished => _state.isHumanFinished;

  /// Whether the human has finished while CPUs continue playing.
  @override
  bool get isSpectatorEligible => _state.isSpectatorEligible;

  /// Returns a safe snapshot scoped to [playerId], hiding opponents' hands.
  @override
  PlayerPerspectiveSnapshot snapshotForPlayer(String playerId) =>
      _state.toPerspectiveSnapshot(playerId);

  /// Returns a safe snapshot scoped to the human player, or `null` if none.
  @override
  PlayerPerspectiveSnapshot? humanSnapshot() {
    final human = _state.humanPlayer;
    return human == null ? null : _state.toPerspectiveSnapshot(human.id);
  }

  /// Returns all legal typed actions currently available to [currentPlayerId].
  @override
  List<GameAction> legalActionsForCurrentPlayer() {
    final pid = _state.currentPlayerId;
    if (pid == null || _state.isGameComplete) {
      return const [];
    }
    return legalActionsForPlayer(pid);
  }

  /// Returns all legal typed actions currently available to [playerId].
  ///
  /// Includes [DeclareUnoAction] whenever [playerId] has an open UNO window at
  /// the current clock timestamp, even if another player's turn has started.
  @override
  List<GameAction> legalActionsForPlayer(String playerId) {
    final player = _state.playerById(playerId);
    if (player == null) return const [];

    final actions = <GameAction>[];
    final now = _clock.now();

    if (!_state.isGameComplete && _state.currentPlayerId == playerId) {
      switch (_state.phase) {
        case GamePhase.awaitingPlayerAction:
          for (final card in player.hand) {
            if (CardMatcher.isNormallyPlayable(
              candidate: card,
              topDiscard: _state.topDiscard,
              activeColour: _state.activeColour,
            )) {
              actions.add(PlayCardAction(playerId: playerId, cardId: card.id));
            }
          }
          actions.add(DrawCardAction(playerId: playerId));

        case GamePhase.awaitingNormalDrawDecision:
          final drawnId = _state.pendingNormalDrawnCardId;
          if (drawnId != null) {
            actions.add(
              PlayDrawnCardAction(playerId: playerId, cardId: drawnId),
            );
          }
          actions.add(KeepDrawnCardAction(playerId: playerId));

        case GamePhase.awaitingWildColour:
          for (final colour in CardColour.values) {
            actions.add(
              ChooseWildColourAction(playerId: playerId, colour: colour),
            );
          }

        case GamePhase.awaitingPlusTwoDecision:
          for (final card in player.hand) {
            if (CardMatcher.isPlusTwoStackable(card)) {
              actions.add(
                PlayHeldPlusTwoAction(playerId: playerId, cardId: card.id),
              );
            }
          }
          actions.add(AcceptPlusTwoPenaltyAction(playerId: playerId));
          actions.add(LastChanceDrawAction(playerId: playerId));

        case GamePhase.awaitingLastChancePlusTwoDecision:
          actions.add(PlayLastChancePlusTwoAction(playerId: playerId));
          actions.add(KeepLastChancePlusTwoAndAcceptAction(playerId: playerId));

        case GamePhase.roundComplete:
        case GamePhase.gameComplete:
          break;
      }
    }

    final window = _state.unoWindow;
    if (!_state.isGameComplete &&
        window != null &&
        window.playerId == playerId &&
        window.isOpenAt(now) &&
        player.isActive &&
        player.cardCount == 1) {
      actions.add(DeclareUnoAction(playerId: playerId));
    }

    return List<GameAction>.unmodifiable(actions);
  }

  /// Convenience wrapper for [ChooseWildColourAction].
  @override
  ActionResult chooseWildColour(String playerId, CardColour colour) =>
      submitAction(ChooseWildColourAction(playerId: playerId, colour: colour));

  /// Convenience wrapper for [DeclareUnoAction].
  @override
  ActionResult declareUno(String playerId) =>
      submitAction(DeclareUnoAction(playerId: playerId));

  @override
  ActionResult startNextRound() => ActionResult.rejected(
    state: _state,
    errorCode: ActionErrorCode.invalidPhaseForAction,
    message: 'UNO-X mode uses single-match ranking and has no multi-round flow.',
  );

  /// Evaluates whether an open UNO declaration window has timed out at
  /// `clock.now()`.
  ///
  /// Idempotent: once resolved or cleared, subsequent calls return `[]`.
  @override
  List<GameEvent> checkUnoTimeout() {
    final window = _state.unoWindow;
    if (window == null) return const [];

    final now = _clock.now();
    if (window.isOpenAt(now)) {
      return const [];
    }

    final targetPlayer = _state.playerById(window.playerId);
    if (targetPlayer == null ||
        targetPlayer.isFinished ||
        targetPlayer.cardCount != 1 ||
        targetPlayer.hasDeclaredUno ||
        _state.isGameComplete) {
      _state = _state.copyWith(clearUnoWindow: true);
      return const [];
    }

    // Apply 2-card missed UNO penalty atomically.
    const penaltyCount = 2;
    final drawResult = DrawPileManager.drawCards(
      state: _state,
      count: penaltyCount,
      randomSource: _randomSource,
    );

    switch (drawResult) {
      case DrawInsufficient(:final requestedCount, :final availableCount):
        _insufficientCardsPolicy.handleInsufficientCards(
          playerId: targetPlayer.id,
          requestedCount: requestedCount,
          availableCount: availableCount,
          context: 'uno_missed_penalty',
        );
        final event = InsufficientPenaltyCards(
          playerId: targetPlayer.id,
          requestedCount: requestedCount,
          availableCount: availableCount,
          context: 'uno_missed_penalty',
        );
        _state = _state.copyWith(clearUnoWindow: true);
        _recordEvents([event]);
        return List<GameEvent>.unmodifiable([event]);

      case DrawSuccess(
        :final drawnCards,
        :final drawPile,
        :final discardPile,
        :final events,
      ):
        final updatedHand = <UnoCard>[...targetPlayer.hand, ...drawnCards];
        final updatedPlayers = _replacePlayer(
          _state.players,
          targetPlayer.copyWith(hand: updatedHand, hasDeclaredUno: false),
        );
        _state = _state.copyWith(
          players: updatedPlayers,
          drawPile: drawPile,
          discardPile: discardPile,
          clearUnoWindow: true,
          stateRevision: _state.stateRevision + 1,
        );
        final emitted = <GameEvent>[
          ...events,
          UnoMissed(playerId: targetPlayer.id, penaltyCardsDrawn: penaltyCount),
        ];
        _recordEvents(emitted);
        return List<GameEvent>.unmodifiable(emitted);
    }
  }

  /// Validates and applies [action] against the current state machine.
  ///
  /// Illegal or stale actions are rejected cleanly without mutating state.
  /// When [expectedRevision] is supplied, rejects the action with
  /// [ActionErrorCode.staleGameRevision] if [stateRevision] has moved.
  @override
  ActionResult submitAction(GameAction action, {int? expectedRevision}) {
    if (_isSubmitting) {
      return ActionResult.rejected(
        state: _state,
        errorCode: ActionErrorCode.concurrentActionRejected,
        message: 'Another engine action is already in progress.',
      );
    }

    _isSubmitting = true;
    try {
      return _submitActionSynchronized(
        action,
        expectedRevision: expectedRevision,
      );
    } finally {
      _isSubmitting = false;
    }
  }

  ActionResult _submitActionSynchronized(
    GameAction action, {
    int? expectedRevision,
  }) {
    if (_state.isGameComplete) {
      return ActionResult.rejected(
        state: _state,
        errorCode: ActionErrorCode.gameAlreadyComplete,
        message: 'The game is already complete.',
      );
    }

    if (expectedRevision != null && expectedRevision != _state.stateRevision) {
      return ActionResult.rejected(
        state: _state,
        errorCode: ActionErrorCode.staleGameRevision,
        message:
            'Stale game revision: expected $expectedRevision, actual ${_state.stateRevision}.',
      );
    }

    final actor = _state.playerById(action.playerId);
    if (actor == null) {
      return ActionResult.rejected(
        state: _state,
        errorCode: ActionErrorCode.unknownPlayer,
        message: 'Unknown player "${action.playerId}".',
      );
    }

    // Handle UNO declaration separately because it may occur during an
    // opponent's turn while the 2-3s window is open.
    if (action is DeclareUnoAction) {
      return _handleDeclareUno(actor);
    }

    if (actor.isFinished &&
        !(_state.phase == GamePhase.awaitingWildColour &&
            _state.currentPlayerId == actor.id)) {
      return ActionResult.rejected(
        state: _state,
        errorCode: ActionErrorCode.playerAlreadyFinished,
        message: 'Finished player "${actor.id}" cannot act.',
      );
    }

    if (_state.currentPlayerId != actor.id) {
      return ActionResult.rejected(
        state: _state,
        errorCode: ActionErrorCode.notPlayersTurn,
        message:
            'It is "${_state.currentPlayerId}"\'s turn, not "${actor.id}"\'s.',
      );
    }

    // Expire any overdue UNO window automatically before processing a valid
    // turn action so missed penalties cannot be dodged if checkUnoTimeout
    // wasn't polled explicitly. checkUnoTimeout() records its own events once.
    final preEvents = <GameEvent>[...checkUnoTimeout()];
    final refreshedActor = _state.playerById(action.playerId)!;

    switch (action) {
      case PlayCardAction(:final cardId):
        return _handlePlayCard(refreshedActor, cardId, preEvents);
      case DrawCardAction():
        return _handleNormalDraw(refreshedActor, preEvents);
      case PlayDrawnCardAction(:final cardId):
        return _handlePlayDrawnCard(refreshedActor, cardId, preEvents);
      case KeepDrawnCardAction():
        return _handleKeepDrawnCard(refreshedActor, preEvents);
      case ChooseWildColourAction(:final colour):
        return _handleChooseWildColour(refreshedActor, colour, preEvents);
      case PlayHeldPlusTwoAction(:final cardId):
        return _handlePlayHeldPlusTwo(refreshedActor, cardId, preEvents);
      case AcceptPlusTwoPenaltyAction():
        return _handleAcceptPlusTwo(refreshedActor, preEvents);
      case LastChanceDrawAction():
        return _handleLastChanceDraw(refreshedActor, preEvents);
      case PlayLastChancePlusTwoAction():
        return _handlePlayLastChancePlusTwo(refreshedActor, preEvents);
      case KeepLastChancePlusTwoAndAcceptAction():
        return _handleKeepLastChancePlusTwo(refreshedActor, preEvents);
      case DeclareUnoAction():
        // Handled above.
        throw StateError('Unreachable DeclareUnoAction branch.');
    }
  }

  /// Releases stream resources when the engine is no longer needed.
  @override
  Future<void> dispose() => _eventController.close();

  // ---------------------------------------------------------------------------
  // Action handlers
  // ---------------------------------------------------------------------------

  ActionResult _handleDeclareUno(Player actor) {
    final window = _state.unoWindow;
    if (window == null || window.playerId != actor.id) {
      return ActionResult.rejected(
        state: _state,
        errorCode: ActionErrorCode.noActiveUnoWindow,
        message: 'No active UNO declaration window for "${actor.id}".',
      );
    }

    final now = _clock.now();
    if (window.isExpiredAt(now)) {
      return ActionResult.rejected(
        state: _state,
        errorCode: ActionErrorCode.unoWindowExpired,
        message: 'UNO declaration window has expired.',
      );
    }

    if (actor.isFinished || actor.cardCount != 1) {
      return ActionResult.rejected(
        state: _state,
        errorCode: ActionErrorCode.noActiveUnoWindow,
        message: 'UNO declaration is only valid with exactly 1 card in hand.',
      );
    }

    final updatedPlayers = _replacePlayer(
      _state.players,
      actor.copyWith(hasDeclaredUno: true),
    );
    _state = _state.copyWith(players: updatedPlayers, clearUnoWindow: true);

    final event = UnoDeclared(playerId: actor.id, isAutomatic: false);
    return _acceptAction(const [], [event]);
  }

  ActionResult _handlePlayCard(
    Player actor,
    String cardId,
    List<GameEvent> preEvents,
  ) {
    if (_state.phase != GamePhase.awaitingPlayerAction) {
      return ActionResult.rejected(
        state: _state,
        errorCode: ActionErrorCode.invalidPhaseForAction,
        message:
            'Cannot play a normal hand card during phase ${_state.phase.name}.',
      );
    }

    final cardIndex = actor.hand.indexWhere((c) => c.id == cardId);
    if (cardIndex == -1) {
      return ActionResult.rejected(
        state: _state,
        errorCode: ActionErrorCode.cardNotInHand,
        message: 'Card "$cardId" is not in "${actor.id}"\'s hand.',
      );
    }

    final card = actor.hand[cardIndex];
    if (!CardMatcher.isNormallyPlayable(
      candidate: card,
      topDiscard: _state.topDiscard,
      activeColour: _state.activeColour,
    )) {
      return ActionResult.rejected(
        state: _state,
        errorCode: ActionErrorCode.cardNotPlayable,
        message:
            'Card ${card.label} does not match ${_state.activeColour.name} or ${_state.topDiscard.label}.',
      );
    }

    return _executePlayedCard(actor, card, preEvents);
  }

  ActionResult _handleNormalDraw(Player actor, List<GameEvent> preEvents) {
    if (_state.phase != GamePhase.awaitingPlayerAction) {
      return ActionResult.rejected(
        state: _state,
        errorCode: ActionErrorCode.invalidPhaseForAction,
        message:
            'Normal draw is not allowed during phase ${_state.phase.name}.',
      );
    }

    final hadPlayableBeforeDraw = CardMatcher.hasNormallyPlayableCard(
      hand: actor.hand,
      topDiscard: _state.topDiscard,
      activeColour: _state.activeColour,
    );

    final drawResult = DrawPileManager.drawCards(
      state: _state,
      count: 1,
      randomSource: _randomSource,
    );

    switch (drawResult) {
      case DrawInsufficient(:final requestedCount, :final availableCount):
        return _abortForInsufficientCards(
          playerId: actor.id,
          requestedCount: requestedCount,
          availableCount: availableCount,
          context: 'normal_draw',
          preEvents: preEvents,
        );

      case DrawSuccess(
        :final drawnCards,
        :final drawPile,
        :final discardPile,
        :final events,
      ):
        final drawnCard = drawnCards.single;
        final updatedHand = <UnoCard>[...actor.hand, drawnCard];
        final updatedPlayers = _replacePlayer(
          _state.players,
          actor.copyWith(hand: updatedHand, hasDeclaredUno: false),
        );

        final visibleCard = actor.kind == PlayerKind.human ? drawnCard : null;
        final emitted = <GameEvent>[
          ...events,
          CardDrawn(playerId: actor.id, count: 1, visibleCard: visibleCard),
        ];

        // Clear UNO window if the actor themselves just drew back above 1 card.
        final clearWindow = _state.unoWindow?.playerId == actor.id;

        if (hadPlayableBeforeDraw) {
          // Case B: player already had a playable card -> keep drawn card and end turn immediately.
          final nextPlayer = TurnManager.nextActivePlayer(
            players: updatedPlayers,
            direction: _state.direction,
            fromPlayerId: actor.id,
          )!;
          final nextTurn = _state.turnNumber + 1;

          _state = _state.copyWith(
            players: updatedPlayers,
            drawPile: drawPile,
            discardPile: discardPile,
            currentPlayerId: nextPlayer.id,
            phase: GamePhase.awaitingPlayerAction,
            turnNumber: nextTurn,
            clearUnoWindow: clearWindow,
          );
          emitted.add(
            TurnStarted(playerId: nextPlayer.id, turnNumber: nextTurn),
          );
          return _acceptAction(preEvents, emitted);
        }

        // Case A: player had NO playable card before drawing.
        final isDrawnPlayable = CardMatcher.isNormallyPlayable(
          candidate: drawnCard,
          topDiscard: discardPile.last,
          activeColour: _state.activeColour,
        );

        if (isDrawnPlayable) {
          _state = _state.copyWith(
            players: updatedPlayers,
            drawPile: drawPile,
            discardPile: discardPile,
            phase: GamePhase.awaitingNormalDrawDecision,
            pendingNormalDrawnCardId: drawnCard.id,
            clearUnoWindow: clearWindow,
          );
          emitted.add(
            DrawnCardPlayable(playerId: actor.id, visibleCard: visibleCard),
          );
          return _acceptAction(preEvents, emitted);
        } else {
          final nextPlayer = TurnManager.nextActivePlayer(
            players: updatedPlayers,
            direction: _state.direction,
            fromPlayerId: actor.id,
          )!;
          final nextTurn = _state.turnNumber + 1;

          _state = _state.copyWith(
            players: updatedPlayers,
            drawPile: drawPile,
            discardPile: discardPile,
            currentPlayerId: nextPlayer.id,
            phase: GamePhase.awaitingPlayerAction,
            turnNumber: nextTurn,
            clearUnoWindow: clearWindow,
          );
          emitted.add(
            TurnStarted(playerId: nextPlayer.id, turnNumber: nextTurn),
          );
          return _acceptAction(preEvents, emitted);
        }
    }
  }

  ActionResult _handlePlayDrawnCard(
    Player actor,
    String cardId,
    List<GameEvent> preEvents,
  ) {
    if (_state.phase != GamePhase.awaitingNormalDrawDecision) {
      return ActionResult.rejected(
        state: _state,
        errorCode: ActionErrorCode.invalidPhaseForAction,
        message:
            'PlayDrawnCardAction is only valid in awaitingNormalDrawDecision.',
      );
    }

    if (cardId != _state.pendingNormalDrawnCardId) {
      return ActionResult.rejected(
        state: _state,
        errorCode: ActionErrorCode.onlyNewlyDrawnCardPlayable,
        message:
            'Only the newly drawn card "${_state.pendingNormalDrawnCardId}" may be played.',
      );
    }

    final card = actor.hand.firstWhere((c) => c.id == cardId);
    return _executePlayedCard(actor, card, preEvents);
  }

  ActionResult _handleKeepDrawnCard(Player actor, List<GameEvent> preEvents) {
    if (_state.phase != GamePhase.awaitingNormalDrawDecision) {
      return ActionResult.rejected(
        state: _state,
        errorCode: ActionErrorCode.invalidPhaseForAction,
        message:
            'KeepDrawnCardAction is only valid in awaitingNormalDrawDecision.',
      );
    }

    final nextPlayer = TurnManager.nextActivePlayer(
      players: _state.players,
      direction: _state.direction,
      fromPlayerId: actor.id,
    )!;
    final nextTurn = _state.turnNumber + 1;

    _state = _state.copyWith(
      currentPlayerId: nextPlayer.id,
      phase: GamePhase.awaitingPlayerAction,
      turnNumber: nextTurn,
      clearPendingNormalDrawnCardId: true,
    );

    final emitted = <GameEvent>[
      TurnStarted(playerId: nextPlayer.id, turnNumber: nextTurn),
    ];
    return _acceptAction(preEvents, emitted);
  }

  ActionResult _handleChooseWildColour(
    Player actor,
    CardColour chosenColour,
    List<GameEvent> preEvents,
  ) {
    if (_state.phase != GamePhase.awaitingWildColour) {
      return ActionResult.rejected(
        state: _state,
        errorCode: ActionErrorCode.invalidPhaseForAction,
        message: 'ChooseWildColourAction is only valid in awaitingWildColour.',
      );
    }

    final previousColour = _state.activeColour;
    final emitted = <GameEvent>[];

    if (_state.pendingWildDrawFour) {
      // Find next active player BEFORE applying penalty.
      final victim = TurnManager.nextActivePlayer(
        players: _state.players,
        direction: _state.direction,
        fromPlayerId: actor.id,
      )!;

      // Check card availability for 4 penalty cards BEFORE mutating state.
      final drawResult = DrawPileManager.drawCards(
        state: _state,
        count: 4,
        randomSource: _randomSource,
      );

      switch (drawResult) {
        case DrawInsufficient(:final requestedCount, :final availableCount):
          return _abortForInsufficientCards(
            playerId: victim.id,
            requestedCount: requestedCount,
            availableCount: availableCount,
            context: 'wild_draw_four_penalty',
            preEvents: preEvents,
          );

        case DrawSuccess(
          :final drawnCards,
          :final drawPile,
          :final discardPile,
          :final events,
        ):
          emitted.add(
            ColourChanged(
              previousColour: previousColour,
              newColour: chosenColour,
              chosenByPlayerId: actor.id,
            ),
          );
          emitted.addAll(events);

          final updatedVictim = victim.copyWith(
            hand: <UnoCard>[...victim.hand, ...drawnCards],
            hasDeclaredUno: false,
          );
          var updatedPlayers = _replacePlayer(_state.players, updatedVictim);
          var unoWindow = _state.unoWindow;
          if (unoWindow?.playerId == victim.id) {
            unoWindow = null;
          }

          emitted.add(
            PlusFourApplied(
              sourcePlayerId: actor.id,
              targetPlayerId: victim.id,
              chosenColour: chosenColour,
              cardsDrawnCount: 4,
            ),
          );
          emitted.add(
            PlayerSkipped(
              playerId: victim.id,
              reason: SkipReason.wildDrawFour,
              causedByPlayerId: actor.id,
            ),
          );

          // Check UNO for the player who played +4 (if not already finished).
          final refreshedActor = updatedPlayers.firstWhere(
            (p) => p.id == actor.id,
          );
          final unoCheck = _applyUnoAfterCardPlay(
            player: refreshedActor,
            players: updatedPlayers,
            currentUnoWindow: unoWindow,
          );
          updatedPlayers = unoCheck.players;
          unoWindow = unoCheck.unoWindow;
          emitted.addAll(unoCheck.events);

          // Update base state before completion/next-turn check.
          _state = _state.copyWith(
            players: updatedPlayers,
            drawPile: drawPile,
            discardPile: discardPile,
            activeColour: chosenColour,
            pendingWildDrawFour: false,
            unoWindow: unoWindow,
            clearUnoWindow: unoWindow == null,
          );

          return _finalizeTurnOrCompletion(
            actingPlayer: refreshedActor,
            nextTurnFromPlayerId: victim.id,
            preEvents: preEvents,
            emitted: emitted,
          );
      }
    } else {
      // Ordinary Wild: change colour, no skip, no penalty.
      emitted.add(
        ColourChanged(
          previousColour: previousColour,
          newColour: chosenColour,
          chosenByPlayerId: actor.id,
        ),
      );
      emitted.add(
        WildEffectResolved(playerId: actor.id, chosenColour: chosenColour),
      );

      var updatedPlayers = _state.players;
      var unoWindow = _state.unoWindow;
      final unoCheck = _applyUnoAfterCardPlay(
        player: actor,
        players: updatedPlayers,
        currentUnoWindow: unoWindow,
      );
      updatedPlayers = unoCheck.players;
      unoWindow = unoCheck.unoWindow;
      emitted.addAll(unoCheck.events);

      _state = _state.copyWith(
        players: updatedPlayers,
        activeColour: chosenColour,
        pendingWildDrawFour: false,
        unoWindow: unoWindow,
        clearUnoWindow: unoWindow == null,
      );

      return _finalizeTurnOrCompletion(
        actingPlayer: actor,
        nextTurnFromPlayerId: actor.id,
        preEvents: preEvents,
        emitted: emitted,
      );
    }
  }

  ActionResult _handlePlayHeldPlusTwo(
    Player actor,
    String cardId,
    List<GameEvent> preEvents,
  ) {
    if (_state.phase != GamePhase.awaitingPlusTwoDecision) {
      return ActionResult.rejected(
        state: _state,
        errorCode: ActionErrorCode.invalidPhaseForAction,
        message:
            'PlayHeldPlusTwoAction is only valid in awaitingPlusTwoDecision.',
      );
    }

    final cardIndex = actor.hand.indexWhere((c) => c.id == cardId);
    if (cardIndex == -1) {
      return ActionResult.rejected(
        state: _state,
        errorCode: ActionErrorCode.cardNotInHand,
        message: 'Card "$cardId" is not in "${actor.id}"\'s hand.',
      );
    }

    final card = actor.hand[cardIndex];
    if (!CardMatcher.isPlusTwoStackable(card)) {
      return ActionResult.rejected(
        state: _state,
        errorCode: ActionErrorCode.cardIsNotPlusTwo,
        message: 'Only a +2 card may be stacked during a +2 challenge.',
      );
    }

    final remainingHand = List<UnoCard>.from(actor.hand)..removeAt(cardIndex);
    var updatedActor = actor.copyWith(
      hand: remainingHand,
      hasDeclaredUno: remainingHand.length == 1 ? actor.hasDeclaredUno : false,
    );
    var updatedPlayers = _replacePlayer(_state.players, updatedActor);
    final updatedDiscard = <UnoCard>[..._state.discardPile, card];
    final newPenalty = _state.pendingPlusTwoPenalty + 2;
    final newColour = card.colour!;

    final emitted = <GameEvent>[
      CardPlayed(
        playerId: actor.id,
        card: card,
        remainingHandCount: remainingHand.length,
      ),
    ];

    var finishedOrder = _state.finishedOrder;
    var unoWindow = _state.unoWindow;
    if (unoWindow?.playerId == actor.id && remainingHand.length != 1) {
      unoWindow = null;
    }

    if (remainingHand.isEmpty) {
      final position = finishedOrder.length + 1;
      updatedActor = updatedActor.copyWith(finishingPosition: position);
      updatedPlayers = _replacePlayer(updatedPlayers, updatedActor);
      finishedOrder = <String>[...finishedOrder, actor.id];
      emitted.add(
        PlayerFinished(
          playerId: actor.id,
          finishingPosition: position,
          isHuman: actor.kind == PlayerKind.human,
        ),
      );
    } else if (remainingHand.length == 1) {
      final unoCheck = _applyUnoAfterCardPlay(
        player: updatedActor,
        players: updatedPlayers,
        currentUnoWindow: unoWindow,
      );
      updatedPlayers = unoCheck.players;
      unoWindow = unoCheck.unoWindow;
      emitted.addAll(unoCheck.events);
    }

    final activeAfter = updatedPlayers
        .where((p) => p.isActive)
        .toList(growable: false);

    if (activeAfter.length == 1) {
      return _resolveLoneSurvivorPlusTwo(
        actor: updatedActor,
        playedCard: card,
        loneSurvivor: activeAfter.single,
        updatedPlayers: updatedPlayers,
        updatedDiscard: updatedDiscard,
        newColour: newColour,
        newPenalty: newPenalty,
        unoWindow: unoWindow,
        finishedOrder: finishedOrder,
        preEvents: preEvents,
        emitted: emitted,
      );
    }

    final nextTarget = TurnManager.nextActivePlayer(
      players: updatedPlayers,
      direction: _state.direction,
      fromPlayerId: actor.id,
    )!;
    final nextTurn = _state.turnNumber + 1;

    emitted.add(
      PlusTwoStacked(
        playerId: actor.id,
        card: card,
        accumulatedPenalty: newPenalty,
        targetPlayerId: nextTarget.id,
      ),
    );
    if (updatedActor.isFinished &&
        updatedActor.kind == PlayerKind.human &&
        activeAfter.length >= 2) {
      emitted.add(
        SpectatorEligible(
          humanPlayerId: updatedActor.id,
          remainingActivePlayerIds: activeAfter
              .map((p) => p.id)
              .toList(growable: false),
        ),
      );
    }
    emitted.add(TurnStarted(playerId: nextTarget.id, turnNumber: nextTurn));

    _state = _state.copyWith(
      players: updatedPlayers,
      discardPile: updatedDiscard,
      activeColour: newColour,
      currentPlayerId: nextTarget.id,
      phase: GamePhase.awaitingPlusTwoDecision,
      turnNumber: nextTurn,
      pendingPlusTwoPenalty: newPenalty,
      unoWindow: unoWindow,
      clearUnoWindow: unoWindow == null,
      finishedOrder: finishedOrder,
    );
    return _acceptAction(preEvents, emitted);
  }

  ActionResult _handleAcceptPlusTwo(Player actor, List<GameEvent> preEvents) {
    if (_state.phase != GamePhase.awaitingPlusTwoDecision) {
      return ActionResult.rejected(
        state: _state,
        errorCode: ActionErrorCode.invalidPhaseForAction,
        message: 'AcceptPlusTwoPenaltyAction is only valid in awaitingPlusTwoDecision.',
      );
    }

    final penalty = _state.pendingPlusTwoPenalty;
    final drawResult = DrawPileManager.drawCards(
      state: _state,
      count: penalty,
      randomSource: _randomSource,
    );

    switch (drawResult) {
      case DrawInsufficient(:final requestedCount, :final availableCount):
        return _abortForInsufficientCards(
          playerId: actor.id,
          requestedCount: requestedCount,
          availableCount: availableCount,
          context: 'accept_plus_two_penalty',
          preEvents: preEvents,
        );

      case DrawSuccess(
        :final drawnCards,
        :final drawPile,
        :final discardPile,
        :final events,
      ):
        final updatedHand = <UnoCard>[...actor.hand, ...drawnCards];
        final updatedPlayers = _replacePlayer(
          _state.players,
          actor.copyWith(hand: updatedHand, hasDeclaredUno: false),
        );
        final nextPlayer = TurnManager.nextActivePlayer(
          players: updatedPlayers,
          direction: _state.direction,
          fromPlayerId: actor.id,
        )!;
        final nextTurn = _state.turnNumber + 1;
        final clearWindow = _state.unoWindow?.playerId == actor.id;

        _state = _state.copyWith(
          players: updatedPlayers,
          drawPile: drawPile,
          discardPile: discardPile,
          currentPlayerId: nextPlayer.id,
          phase: GamePhase.awaitingPlayerAction,
          turnNumber: nextTurn,
          pendingPlusTwoPenalty: 0,
          clearUnoWindow: clearWindow,
        );

        final emitted = <GameEvent>[
          ...events,
          PlusTwoAccepted(playerId: actor.id, cardsDrawnCount: penalty),
          PlayerSkipped(playerId: actor.id, reason: SkipReason.plusTwoPenalty),
          TurnStarted(playerId: nextPlayer.id, turnNumber: nextTurn),
        ];
        return _acceptAction(preEvents, emitted);
    }
  }

  ActionResult _handleLastChanceDraw(Player actor, List<GameEvent> preEvents) {
    if (_state.phase != GamePhase.awaitingPlusTwoDecision) {
      return ActionResult.rejected(
        state: _state,
        errorCode: ActionErrorCode.invalidPhaseForAction,
        message:
            'LastChanceDrawAction is only valid in awaitingPlusTwoDecision.',
      );
    }

    final firstDraw = DrawPileManager.drawCards(
      state: _state,
      count: 1,
      randomSource: _randomSource,
    );

    switch (firstDraw) {
      case DrawInsufficient(:final requestedCount, :final availableCount):
        return _abortForInsufficientCards(
          playerId: actor.id,
          requestedCount: requestedCount,
          availableCount: availableCount,
          context: 'last_chance_draw_initial',
          preEvents: preEvents,
        );

      case DrawSuccess(
        :final drawnCards,
        :final drawPile,
        :final discardPile,
        :final events,
      ):
        final drawnCard = drawnCards.single;
        final visibleCard = actor.kind == PlayerKind.human ? drawnCard : null;

        if (drawnCard.type == CardType.drawTwo) {
          // Player drew a +2: let them choose PLAY or KEEP.
          _state = _state.copyWith(
            drawPile: drawPile,
            discardPile: discardPile,
            phase: GamePhase.awaitingLastChancePlusTwoDecision,
            pendingLastChanceCard: drawnCard,
          );
          final emitted = <GameEvent>[
            ...events,
            LastChanceDrawTaken(
              playerId: actor.id,
              drawnPlusTwo: true,
              visibleCard: visibleCard,
            ),
            LastChancePlusTwoDecisionRequired(
              playerId: actor.id,
              accumulatedPenalty: _state.pendingPlusTwoPenalty,
              visibleCard: visibleCard,
            ),
          ];
          return _acceptAction(preEvents, emitted);
        }

        // Drawn card is NOT a +2: keep it AND draw full accumulated penalty.
        final penalty = _state.pendingPlusTwoPenalty;
        final intermediateState = _state.copyWith(
          drawPile: drawPile,
          discardPile: discardPile,
        );
        final penaltyDraw = DrawPileManager.drawCards(
          state: intermediateState,
          count: penalty,
          randomSource: _randomSource,
        );

        switch (penaltyDraw) {
          case DrawInsufficient(:final availableCount):
            // Roll back atomically so neither the 1 card nor partial penalty
            // leaks or corrupts invariants.
            return _abortForInsufficientCards(
              playerId: actor.id,
              requestedCount: 1 + penalty,
              availableCount: 1 + availableCount,
              context: 'last_chance_draw_penalty',
              preEvents: preEvents,
            );

          case DrawSuccess(
            drawnCards: final penaltyCards,
            drawPile: final finalDrawPile,
            discardPile: final finalDiscardPile,
            events: final penaltyEvents,
          ):
            final updatedHand = <UnoCard>[
              ...actor.hand,
              drawnCard,
              ...penaltyCards,
            ];
            final updatedPlayers = _replacePlayer(
              _state.players,
              actor.copyWith(hand: updatedHand, hasDeclaredUno: false),
            );
            final nextPlayer = TurnManager.nextActivePlayer(
              players: updatedPlayers,
              direction: _state.direction,
              fromPlayerId: actor.id,
            )!;
            final nextTurn = _state.turnNumber + 1;
            final clearWindow = _state.unoWindow?.playerId == actor.id;

            _state = _state.copyWith(
              players: updatedPlayers,
              drawPile: finalDrawPile,
              discardPile: finalDiscardPile,
              currentPlayerId: nextPlayer.id,
              phase: GamePhase.awaitingPlayerAction,
              turnNumber: nextTurn,
              pendingPlusTwoPenalty: 0,
              clearUnoWindow: clearWindow,
            );

            final emitted = <GameEvent>[
              ...events,
              LastChanceDrawTaken(
                playerId: actor.id,
                drawnPlusTwo: false,
                visibleCard: visibleCard,
              ),
              ...penaltyEvents,
              PlusTwoAccepted(playerId: actor.id, cardsDrawnCount: penalty),
              PlayerSkipped(
                playerId: actor.id,
                reason: SkipReason.plusTwoPenalty,
              ),
              TurnStarted(playerId: nextPlayer.id, turnNumber: nextTurn),
            ];
            return _acceptAction(preEvents, emitted);
        }
    }
  }

  ActionResult _handlePlayLastChancePlusTwo(
    Player actor,
    List<GameEvent> preEvents,
  ) {
    if (_state.phase != GamePhase.awaitingLastChancePlusTwoDecision) {
      return ActionResult.rejected(
        state: _state,
        errorCode: ActionErrorCode.invalidPhaseForAction,
        message: 'PlayLastChancePlusTwoAction is only valid in awaitingLastChancePlusTwoDecision.',
      );
    }

    final drawnPlusTwo = _state.pendingLastChanceCard!;
    final newPenalty = _state.pendingPlusTwoPenalty + 2;
    final newColour = drawnPlusTwo.colour!;
    final updatedDiscard = <UnoCard>[..._state.discardPile, drawnPlusTwo];
    final nextTarget = TurnManager.nextActivePlayer(
      players: _state.players,
      direction: _state.direction,
      fromPlayerId: actor.id,
    )!;
    final nextTurn = _state.turnNumber + 1;

    _state = _state.copyWith(
      discardPile: updatedDiscard,
      activeColour: newColour,
      currentPlayerId: nextTarget.id,
      phase: GamePhase.awaitingPlusTwoDecision,
      turnNumber: nextTurn,
      pendingPlusTwoPenalty: newPenalty,
      clearPendingLastChanceCard: true,
    );

    final emitted = <GameEvent>[
      CardPlayed(
        playerId: actor.id,
        card: drawnPlusTwo,
        remainingHandCount: actor.cardCount,
      ),
      PlusTwoStacked(
        playerId: actor.id,
        card: drawnPlusTwo,
        accumulatedPenalty: newPenalty,
        targetPlayerId: nextTarget.id,
      ),
      TurnStarted(playerId: nextTarget.id, turnNumber: nextTurn),
    ];
    return _acceptAction(preEvents, emitted);
  }

  ActionResult _handleKeepLastChancePlusTwo(
    Player actor,
    List<GameEvent> preEvents,
  ) {
    if (_state.phase != GamePhase.awaitingLastChancePlusTwoDecision) {
      return ActionResult.rejected(
        state: _state,
        errorCode: ActionErrorCode.invalidPhaseForAction,
        message: 'KeepLastChancePlusTwoAndAcceptAction is only valid in awaitingLastChancePlusTwoDecision.',
      );
    }

    final penalty = _state.pendingPlusTwoPenalty;
    final drawResult = DrawPileManager.drawCards(
      state: _state,
      count: penalty,
      randomSource: _randomSource,
    );

    switch (drawResult) {
      case DrawInsufficient(:final requestedCount, :final availableCount):
        return _abortForInsufficientCards(
          playerId: actor.id,
          requestedCount: requestedCount,
          availableCount: availableCount,
          context: 'last_chance_keep_penalty',
          preEvents: preEvents,
        );

      case DrawSuccess(
        :final drawnCards,
        :final drawPile,
        :final discardPile,
        :final events,
      ):
        final keptPlusTwo = _state.pendingLastChanceCard!;
        final updatedHand = <UnoCard>[
          ...actor.hand,
          keptPlusTwo,
          ...drawnCards,
        ];
        final updatedPlayers = _replacePlayer(
          _state.players,
          actor.copyWith(hand: updatedHand, hasDeclaredUno: false),
        );
        final nextPlayer = TurnManager.nextActivePlayer(
          players: updatedPlayers,
          direction: _state.direction,
          fromPlayerId: actor.id,
        )!;
        final nextTurn = _state.turnNumber + 1;
        final clearWindow = _state.unoWindow?.playerId == actor.id;

        _state = _state.copyWith(
          players: updatedPlayers,
          drawPile: drawPile,
          discardPile: discardPile,
          currentPlayerId: nextPlayer.id,
          phase: GamePhase.awaitingPlayerAction,
          turnNumber: nextTurn,
          pendingPlusTwoPenalty: 0,
          clearPendingLastChanceCard: true,
          clearUnoWindow: clearWindow,
        );

        final emitted = <GameEvent>[
          ...events,
          PlusTwoAccepted(playerId: actor.id, cardsDrawnCount: penalty),
          PlayerSkipped(playerId: actor.id, reason: SkipReason.plusTwoPenalty),
          TurnStarted(playerId: nextPlayer.id, turnNumber: nextTurn),
        ];
        return _acceptAction(preEvents, emitted);
    }
  }

  // ---------------------------------------------------------------------------
  // Shared play resolution & helpers
  // ---------------------------------------------------------------------------

  ActionResult _executePlayedCard(
    Player actor,
    UnoCard card,
    List<GameEvent> preEvents,
  ) {
    final activeCountBeforePlay = _state.activePlayers.length;
    final remainingHand = List<UnoCard>.from(actor.hand)
      ..removeWhere((c) => c.id == card.id);

    var updatedActor = actor.copyWith(
      hand: remainingHand,
      hasDeclaredUno: remainingHand.length == 1 ? actor.hasDeclaredUno : false,
    );
    var updatedPlayers = _replacePlayer(_state.players, updatedActor);
    final updatedDiscard = <UnoCard>[..._state.discardPile, card];
    var finishedOrder = _state.finishedOrder;
    var unoWindow = _state.unoWindow;
    if (unoWindow?.playerId == actor.id && remainingHand.length != 1) {
      unoWindow = null;
    }

    final emitted = <GameEvent>[
      CardPlayed(
        playerId: actor.id,
        card: card,
        remainingHandCount: remainingHand.length,
      ),
    ];

    if (remainingHand.isEmpty) {
      final position = finishedOrder.length + 1;
      updatedActor = updatedActor.copyWith(finishingPosition: position);
      updatedPlayers = _replacePlayer(updatedPlayers, updatedActor);
      finishedOrder = <String>[...finishedOrder, actor.id];
      emitted.add(
        PlayerFinished(
          playerId: actor.id,
          finishingPosition: position,
          isHuman: actor.kind == PlayerKind.human,
        ),
      );
    }

    switch (card.type) {
      case CardType.wild:
      case CardType.wildDrawFour:
        _state = _state.copyWith(
          players: updatedPlayers,
          discardPile: updatedDiscard,
          phase: GamePhase.awaitingWildColour,
          pendingWildDrawFour: card.type == CardType.wildDrawFour,
          clearPendingNormalDrawnCardId: true,
          unoWindow: unoWindow,
          clearUnoWindow: unoWindow == null,
          finishedOrder: finishedOrder,
        );
        return _acceptAction(preEvents, emitted);

      case CardType.number:
        if (remainingHand.length == 1) {
          final unoCheck = _applyUnoAfterCardPlay(
            player: updatedActor,
            players: updatedPlayers,
            currentUnoWindow: unoWindow,
          );
          updatedPlayers = unoCheck.players;
          unoWindow = unoCheck.unoWindow;
          emitted.addAll(unoCheck.events);
        }
        _state = _state.copyWith(
          players: updatedPlayers,
          discardPile: updatedDiscard,
          activeColour: card.colour!,
          clearPendingNormalDrawnCardId: true,
          unoWindow: unoWindow,
          clearUnoWindow: unoWindow == null,
          finishedOrder: finishedOrder,
        );
        return _finalizeTurnOrCompletion(
          actingPlayer: updatedActor,
          nextTurnFromPlayerId: actor.id,
          preEvents: preEvents,
          emitted: emitted,
        );

      case CardType.skip:
        final skippedPlayer = TurnManager.nextActivePlayer(
          players: updatedPlayers,
          direction: _state.direction,
          fromPlayerId: actor.id,
        )!;
        emitted.add(
          PlayerSkipped(
            playerId: skippedPlayer.id,
            reason: SkipReason.skipCard,
            causedByPlayerId: actor.id,
          ),
        );
        if (remainingHand.length == 1) {
          final unoCheck = _applyUnoAfterCardPlay(
            player: updatedActor,
            players: updatedPlayers,
            currentUnoWindow: unoWindow,
          );
          updatedPlayers = unoCheck.players;
          unoWindow = unoCheck.unoWindow;
          emitted.addAll(unoCheck.events);
        }
        _state = _state.copyWith(
          players: updatedPlayers,
          discardPile: updatedDiscard,
          activeColour: card.colour!,
          clearPendingNormalDrawnCardId: true,
          unoWindow: unoWindow,
          clearUnoWindow: unoWindow == null,
          finishedOrder: finishedOrder,
        );
        return _finalizeTurnOrCompletion(
          actingPlayer: updatedActor,
          nextTurnFromPlayerId: skippedPlayer.id,
          preEvents: preEvents,
          emitted: emitted,
        );

      case CardType.reverse:
        final newDirection = _state.direction.reversed;
        emitted.add(
          DirectionReversed(
            newDirection: newDirection,
            causedByPlayerId: actor.id,
          ),
        );

        var nextFromId = actor.id;
        if (activeCountBeforePlay == 2 && !updatedActor.isFinished) {
          // With 2 active players, Reverse behaves like Skip and grants the
          // current player another turn.
          final skippedOpponent = TurnManager.nextActivePlayer(
            players: updatedPlayers,
            direction: newDirection,
            fromPlayerId: actor.id,
          )!;
          emitted.add(
            PlayerSkipped(
              playerId: skippedOpponent.id,
              reason: SkipReason.twoPlayerReverse,
              causedByPlayerId: actor.id,
            ),
          );
          nextFromId = skippedOpponent.id;
        }

        if (remainingHand.length == 1) {
          final unoCheck = _applyUnoAfterCardPlay(
            player: updatedActor,
            players: updatedPlayers,
            currentUnoWindow: unoWindow,
          );
          updatedPlayers = unoCheck.players;
          unoWindow = unoCheck.unoWindow;
          emitted.addAll(unoCheck.events);
        }

        _state = _state.copyWith(
          players: updatedPlayers,
          discardPile: updatedDiscard,
          activeColour: card.colour!,
          direction: newDirection,
          clearPendingNormalDrawnCardId: true,
          unoWindow: unoWindow,
          clearUnoWindow: unoWindow == null,
          finishedOrder: finishedOrder,
        );
        return _finalizeTurnOrCompletion(
          actingPlayer: updatedActor,
          nextTurnFromPlayerId: nextFromId,
          preEvents: preEvents,
          emitted: emitted,
        );

      case CardType.skipEveryone:
        final skippedOthers = TurnManager.otherActivePlayersInOrder(
          players: updatedPlayers,
          direction: _state.direction,
          fromPlayerId: actor.id,
        );
        final extraTurnGranted = !updatedActor.isFinished;
        emitted.add(
          SkipEveryoneApplied(
            causedByPlayerId: actor.id,
            skippedPlayerIds: skippedOthers
                .map((p) => p.id)
                .toList(growable: false),
            extraTurnGranted: extraTurnGranted,
          ),
        );
        for (final skipped in skippedOthers) {
          emitted.add(
            PlayerSkipped(
              playerId: skipped.id,
              reason: SkipReason.skipEveryone,
              causedByPlayerId: actor.id,
            ),
          );
        }

        if (remainingHand.length == 1) {
          final unoCheck = _applyUnoAfterCardPlay(
            player: updatedActor,
            players: updatedPlayers,
            currentUnoWindow: unoWindow,
          );
          updatedPlayers = unoCheck.players;
          unoWindow = unoCheck.unoWindow;
          emitted.addAll(unoCheck.events);
        }

        _state = _state.copyWith(
          players: updatedPlayers,
          discardPile: updatedDiscard,
          activeColour: card.colour!,
          clearPendingNormalDrawnCardId: true,
          unoWindow: unoWindow,
          clearUnoWindow: unoWindow == null,
          finishedOrder: finishedOrder,
        );

        if (extraTurnGranted) {
          final nextTurn = _state.turnNumber + 1;
          _state = _state.copyWith(
            currentPlayerId: actor.id,
            phase: GamePhase.awaitingPlayerAction,
            turnNumber: nextTurn,
          );
          emitted.add(TurnStarted(playerId: actor.id, turnNumber: nextTurn));
          return _acceptAction(preEvents, emitted);
        }

        return _finalizeTurnOrCompletion(
          actingPlayer: updatedActor,
          nextTurnFromPlayerId: actor.id,
          preEvents: preEvents,
          emitted: emitted,
        );

      case CardType.drawTwo:
        if (remainingHand.length == 1) {
          final unoCheck = _applyUnoAfterCardPlay(
            player: updatedActor,
            players: updatedPlayers,
            currentUnoWindow: unoWindow,
          );
          updatedPlayers = unoCheck.players;
          unoWindow = unoCheck.unoWindow;
          emitted.addAll(unoCheck.events);
        }

        final activeAfter = updatedPlayers
            .where((p) => p.isActive)
            .toList(growable: false);

        if (activeAfter.length == 1) {
          return _resolveLoneSurvivorPlusTwo(
            actor: updatedActor,
            playedCard: card,
            loneSurvivor: activeAfter.single,
            updatedPlayers: updatedPlayers,
            updatedDiscard: updatedDiscard,
            newColour: card.colour!,
            newPenalty: 2,
            unoWindow: unoWindow,
            finishedOrder: finishedOrder,
            preEvents: preEvents,
            emitted: emitted,
          );
        }

        final target = TurnManager.nextActivePlayer(
          players: updatedPlayers,
          direction: _state.direction,
          fromPlayerId: actor.id,
        )!;
        final nextTurn = _state.turnNumber + 1;

        emitted.add(
          PlusTwoStacked(
            playerId: actor.id,
            card: card,
            accumulatedPenalty: 2,
            targetPlayerId: target.id,
          ),
        );
        if (updatedActor.isFinished &&
            updatedActor.kind == PlayerKind.human &&
            activeAfter.length >= 2) {
          emitted.add(
            SpectatorEligible(
              humanPlayerId: updatedActor.id,
              remainingActivePlayerIds: activeAfter
                  .map((p) => p.id)
                  .toList(growable: false),
            ),
          );
        }
        emitted.add(TurnStarted(playerId: target.id, turnNumber: nextTurn));

        _state = _state.copyWith(
          players: updatedPlayers,
          discardPile: updatedDiscard,
          activeColour: card.colour!,
          currentPlayerId: target.id,
          phase: GamePhase.awaitingPlusTwoDecision,
          turnNumber: nextTurn,
          pendingPlusTwoPenalty: 2,
          clearPendingNormalDrawnCardId: true,
          unoWindow: unoWindow,
          clearUnoWindow: unoWindow == null,
          finishedOrder: finishedOrder,
        );
        return _acceptAction(preEvents, emitted);
    }
  }

  ActionResult _resolveLoneSurvivorPlusTwo({
    required Player actor,
    required UnoCard playedCard,
    required Player loneSurvivor,
    required List<Player> updatedPlayers,
    required List<UnoCard> updatedDiscard,
    required CardColour newColour,
    required int newPenalty,
    required UnoDeclarationWindow? unoWindow,
    required List<String> finishedOrder,
    required List<GameEvent> preEvents,
    required List<GameEvent> emitted,
  }) {
    final tempState = _state.copyWith(
      players: updatedPlayers,
      discardPile: updatedDiscard,
      activeColour: newColour,
      pendingPlusTwoPenalty: newPenalty,
      clearPendingNormalDrawnCardId: true,
      unoWindow: unoWindow,
      clearUnoWindow: unoWindow == null,
      finishedOrder: finishedOrder,
    );
    final drawResult = DrawPileManager.drawCards(
      state: tempState,
      count: newPenalty,
      randomSource: _randomSource,
    );
    switch (drawResult) {
      case DrawInsufficient(:final requestedCount, :final availableCount):
        return _abortForInsufficientCards(
          playerId: loneSurvivor.id,
          requestedCount: requestedCount,
          availableCount: availableCount,
          context: 'plus_two_final_survivor_penalty',
          preEvents: preEvents,
        );
      case DrawSuccess(
        :final drawnCards,
        :final drawPile,
        :final discardPile,
        :final events,
      ):
        emitted.add(
          PlusTwoStacked(
            playerId: actor.id,
            card: playedCard,
            accumulatedPenalty: newPenalty,
            targetPlayerId: loneSurvivor.id,
          ),
        );
        emitted.addAll(events);
        emitted.add(
          PlusTwoAccepted(
            playerId: loneSurvivor.id,
            cardsDrawnCount: newPenalty,
          ),
        );
        final lastPos = finishedOrder.length + 1;
        final finishedSurvivor = loneSurvivor.copyWith(
          hand: const [],
          finishingPosition: lastPos,
          hasDeclaredUno: false,
        );
        final finalPlayers = _replacePlayer(updatedPlayers, finishedSurvivor);
        final finalOrder = <String>[...finishedOrder, loneSurvivor.id];
        final preservedTop = discardPile.last;
        final belowTop = discardPile.sublist(0, discardPile.length - 1);
        final finalDiscard = <UnoCard>[
          ...belowTop,
          ...loneSurvivor.hand,
          ...drawnCards,
          preservedTop,
        ];
        emitted.add(
          PlayerFinished(
            playerId: loneSurvivor.id,
            finishingPosition: lastPos,
            isHuman: loneSurvivor.kind == PlayerKind.human,
          ),
        );
        emitted.add(GameFinished(finishingOrder: finalOrder));
        _state = _state.copyWith(
          players: finalPlayers,
          drawPile: drawPile,
          discardPile: finalDiscard,
          activeColour: newColour,
          clearCurrentPlayerId: true,
          phase: GamePhase.gameComplete,
          pendingPlusTwoPenalty: 0,
          clearPendingNormalDrawnCardId: true,
          clearUnoWindow: true,
          finishedOrder: finalOrder,
        );
        return _acceptAction(preEvents, emitted);
    }
  }

  /// Resolves game completion (when <= 1 active player remains) or advances to
  /// the next active player after [nextTurnFromPlayerId].
  ActionResult _finalizeTurnOrCompletion({
    required Player actingPlayer,
    required String nextTurnFromPlayerId,
    required List<GameEvent> preEvents,
    required List<GameEvent> emitted,
  }) {
    final activeAfter = _state.activePlayers;

    if (activeAfter.length <= 1) {
      var updatedPlayers = _state.players;
      var finishedOrder = _state.finishedOrder;
      var updatedDiscard = _state.discardPile;

      if (activeAfter.length == 1) {
        final lastPlayer = activeAfter.single;
        final lastPos = finishedOrder.length + 1;
        // Move last player's remaining hand beneath the top discard card so
        // the 116-card conservation invariant and topDiscard remain intact.
        final preservedTop = updatedDiscard.last;
        final belowTop = updatedDiscard.sublist(0, updatedDiscard.length - 1);
        updatedDiscard = <UnoCard>[
          ...belowTop,
          ...lastPlayer.hand,
          preservedTop,
        ];
        final finishedLast = lastPlayer.copyWith(
          hand: const [],
          finishingPosition: lastPos,
          hasDeclaredUno: false,
        );
        updatedPlayers = _replacePlayer(updatedPlayers, finishedLast);
        finishedOrder = <String>[...finishedOrder, lastPlayer.id];
        emitted.add(
          PlayerFinished(
            playerId: lastPlayer.id,
            finishingPosition: lastPos,
            isHuman: lastPlayer.kind == PlayerKind.human,
          ),
        );
      }

      emitted.add(GameFinished(finishingOrder: finishedOrder));
      _state = _state.copyWith(
        players: updatedPlayers,
        discardPile: updatedDiscard,
        clearCurrentPlayerId: true,
        phase: GamePhase.gameComplete,
        clearUnoWindow: true,
        finishedOrder: finishedOrder,
      );
      return _acceptAction(preEvents, emitted);
    }

    if (actingPlayer.isFinished && actingPlayer.kind == PlayerKind.human) {
      emitted.add(
        SpectatorEligible(
          humanPlayerId: actingPlayer.id,
          remainingActivePlayerIds: activeAfter
              .map((p) => p.id)
              .toList(growable: false),
        ),
      );
    }

    final nextPlayer = TurnManager.nextActivePlayer(
      players: _state.players,
      direction: _state.direction,
      fromPlayerId: nextTurnFromPlayerId,
    )!;
    final nextTurn = _state.turnNumber + 1;

    _state = _state.copyWith(
      currentPlayerId: nextPlayer.id,
      phase: GamePhase.awaitingPlayerAction,
      turnNumber: nextTurn,
    );
    emitted.add(TurnStarted(playerId: nextPlayer.id, turnNumber: nextTurn));
    return _acceptAction(preEvents, emitted);
  }

  _UnoUpdateResult _applyUnoAfterCardPlay({
    required Player player,
    required List<Player> players,
    required UnoDeclarationWindow? currentUnoWindow,
  }) {
    if (player.isFinished || player.cardCount != 1) {
      return _UnoUpdateResult(
        players: players,
        unoWindow: currentUnoWindow,
        events: const [],
      );
    }

    if (player.kind == PlayerKind.cpu) {
      final updated = player.copyWith(hasDeclaredUno: true);
      return _UnoUpdateResult(
        players: _replacePlayer(players, updated),
        unoWindow: currentUnoWindow,
        events: [UnoDeclared(playerId: player.id, isAutomatic: true)],
      );
    }

    // Human reached 1 card: open internal 2-3s declaration window.
    final now = _clock.now();
    final expiresAt = now.add(_unoWindowDuration);
    final window = UnoDeclarationWindow(
      playerId: player.id,
      openedAt: now,
      expiresAt: expiresAt,
    );
    return _UnoUpdateResult(
      players: players,
      unoWindow: window,
      events: [
        UnoDeclarationOpened(
          playerId: player.id,
          openedAt: now,
          expiresAt: expiresAt,
        ),
      ],
    );
  }

  ActionResult _acceptAction(
    List<GameEvent> preEvents,
    List<GameEvent> actionEvents,
  ) {
    _state = _state.copyWith(stateRevision: _state.stateRevision + 1);
    _recordEvents(actionEvents);
    return ActionResult.accepted(
      state: _state,
      events: <GameEvent>[...preEvents, ...actionEvents],
    );
  }

  ActionResult _abortForInsufficientCards({
    required String playerId,
    required int requestedCount,
    required int availableCount,
    required String context,
    required List<GameEvent> preEvents,
  }) {
    _insufficientCardsPolicy.handleInsufficientCards(
      playerId: playerId,
      requestedCount: requestedCount,
      availableCount: availableCount,
      context: context,
    );
    final event = InsufficientPenaltyCards(
      playerId: playerId,
      requestedCount: requestedCount,
      availableCount: availableCount,
      context: context,
    );
    _recordEvents([event]);
    return ActionResult.unresolvedInsufficientCards(
      state: _state,
      events: <GameEvent>[...preEvents, event],
      message:
          'Insufficient cards for $context: requested $requestedCount, available $availableCount.',
    );
  }

  List<Player> _replacePlayer(List<Player> players, Player updated) {
    return List<Player>.unmodifiable([
      for (final p in players)
        if (p.id == updated.id) updated else p,
    ]);
  }

  void _recordEvents(List<GameEvent> newEvents) {
    if (newEvents.isEmpty) return;
    _eventHistory.addAll(newEvents);
    if (!_eventController.isClosed) {
      for (final event in newEvents) {
        _eventController.add(event);
      }
    }
  }
}

class _UnoUpdateResult {
  const _UnoUpdateResult({
    required this.players,
    required this.unoWindow,
    required this.events,
  });

  final List<Player> players;
  final UnoDeclarationWindow? unoWindow;
  final List<GameEvent> events;
}
