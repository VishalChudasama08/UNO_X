import 'dart:async';

import '../abstractions/first_player_policy.dart';
import '../abstractions/game_clock.dart';
import '../abstractions/insufficient_cards_policy.dart';
import '../abstractions/random_source.dart';
import '../actions/action_result.dart';
import '../actions/game_action.dart';
import '../events/game_event.dart';
import '../mode/game_mode.dart';
import '../mode/game_mode_config.dart';
import '../mode/session_engine.dart';
import '../models/card_colour.dart';
import '../models/card_type.dart';
import '../models/game_config.dart';
import '../models/game_phase.dart';
import '../models/game_state.dart';
import '../models/player.dart';
import '../models/turn_direction.dart';
import '../models/uno_card.dart';
import '../rules/card_matcher.dart';
import '../rules/draw_pile_manager.dart';
import '../rules/turn_manager.dart';
import 'classic_deck_builder.dart';
import 'classic_scoring.dart';

/// Authoritative pure-Dart state machine for **Classic** mode.
///
/// Implements the exact verified rules from the reference web game and user
/// decisions Q1–Q4:
/// - **Deck**: 108 cards (`ClassicDeckBuilder.buildClassicDeck()`, 0 `skipEveryone`).
/// - **Q1 Opening discard**: Excludes `wildDrawFour`. Applies opening `skip`,
///   `reverse`, `drawTwo`, or `wild` before Player 0's first normal turn.
/// - **Q2 Wild Draw Four**: Playable anytime, even when holding another legal card.
///   Next player draws 4 cards and is skipped (no challenge, no stacking).
/// - **Q3 Drawing**: Player may draw only when holding 0 playable cards. If the
///   drawn card is playable, they MUST play it (no Keep/Pass option).
/// - **Q4 UNO window**: `2000 ms` declaration window (human) with `+2` penalty on
///   expiration (`UnoMissed`); CPUs auto-declare UNO immediately.
/// - **Scoring**: Candidate A cumulative scoring (`0-9` face, Actions `20`, Wilds `50`),
///   winner of a round earns sum of opponents' remaining hands, multi-round play
///   until `goalPoints` (`100`–`500`).
class ClassicGameEngine implements UnoSessionEngine {
  ClassicGameEngine._({
    required this._config,
    required this._state,
    required List<GameEvent> initialEvents,
    required this._randomSource,
    required this._clock,
    required this._insufficientCardsPolicy,
    required this._unoWindowDuration,
    required this._goalPoints,
    required Map<String, int> cumulativeScores,
    required this._roundNumber,
    required this._awaitingOpeningWildChoice,
  }) : _cumulativeScores = Map<String, int>.from(cumulativeScores) {
    _eventHistory.addAll(initialEvents);
  }

  /// Creates and starts round 1 of a brand-new Classic match.
  factory ClassicGameEngine.start({
    required GameConfig config,
    int goalPoints = GameModeConfig.defaultClassicGoalPoints,
    RandomSource? randomSource,
    GameClock? clock,
    FirstPlayerPolicy? firstPlayerPolicy,
    InsufficientCardsPolicy? insufficientCardsPolicy,
    Duration unoWindowDuration = const Duration(milliseconds: 2000),
  }) {
    if (!GameModeConfig.allowedClassicGoalPoints.contains(goalPoints)) {
      throw ArgumentError.value(
        goalPoints,
        'goalPoints',
        'Classic goalPoints must be one of '
            '${GameModeConfig.allowedClassicGoalPoints}.',
      );
    }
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
    final scores = <String, int>{for (final s in config.players) s.id: 0};

    final setup = _dealRound(
      roundNumber: 1,
      stateRevision: 0,
      config: config,
      rng: rng,
      firstPlayerPolicy: starterPolicy,
    );

    return ClassicGameEngine._(
      config: config,
      state: setup.state,
      initialEvents: setup.events,
      randomSource: rng,
      clock: effectiveClock,
      insufficientCardsPolicy:
          insufficientCardsPolicy ?? const UnresolvedInsufficientCardsPolicy(),
      unoWindowDuration: unoWindowDuration,
      goalPoints: goalPoints,
      cumulativeScores: scores,
      roundNumber: 1,
      awaitingOpeningWildChoice: setup.awaitingOpeningWildChoice,
    );
  }

  static const int _cardsPerPlayer = 7;
  static const int _unoMissedPenaltyCards = 2;

  final GameConfig _config;
  final RandomSource _randomSource;
  final GameClock _clock;
  final InsufficientCardsPolicy _insufficientCardsPolicy;
  final Duration _unoWindowDuration;
  final int _goalPoints;
  final Map<String, int> _cumulativeScores;

  GameState _state;
  int _roundNumber;
  ClassicRoundSummary? _lastRoundSummary;
  bool _awaitingOpeningWildChoice;
  bool _actionInProgress = false;

  final List<GameEvent> _eventHistory = [];
  final StreamController<GameEvent> _eventController =
      StreamController<GameEvent>.broadcast();

  static _RoundSetupResult _dealRound({
    required int roundNumber,
    required int stateRevision,
    required GameConfig config,
    required RandomSource rng,
    FirstPlayerPolicy firstPlayerPolicy = const ProvisionalFirstPlayerPolicy(),
  }) {
    final deck = ClassicDeckBuilder.buildClassicDeck().toList();
    rng.shuffle(deck);

    // Candidate A deals 7 cards per player cleanly from top (`removeLast`).
    final hands = <String, List<UnoCard>>{
      for (final setup in config.players) setup.id: <UnoCard>[],
    };
    for (var c = 0; c < _cardsPerPlayer; c++) {
      for (final setup in config.players) {
        hands[setup.id]!.add(deck.removeLast());
      }
    }

    var players = config.players
        .map(
          (setup) => Player(
            id: setup.id,
            name: setup.name,
            kind: setup.kind,
            hand: hands[setup.id]!,
          ),
        )
        .toList();

    final baseStarterId = firstPlayerPolicy.selectFirstPlayerId(
      players: players,
      randomSource: rng,
    );

    // Q1 (Candidate A): Draw opening discard excluding `wildDrawFour`.
    final skippedWildDrawFours = <UnoCard>[];
    late UnoCard openingCard;
    while (true) {
      final candidate = deck.removeLast();
      if (candidate.type == CardType.wildDrawFour) {
        skippedWildDrawFours.add(candidate);
      } else {
        openingCard = candidate;
        break;
      }
    }
    if (skippedWildDrawFours.isNotEmpty) {
      deck.addAll(skippedWildDrawFours);
      rng.shuffle(deck);
    }

    final events = <GameEvent>[];
    if (roundNumber == 1) {
      events.add(
        GameStarted(
          playerIds: players.map((p) => p.id).toList(growable: false),
          firstPlayerId: baseStarterId,
          direction: TurnDirection.clockwise,
        ),
      );
    }
    events.add(
      CardsDealt(
        cardsPerPlayer: _cardsPerPlayer,
        playerCardCounts: {for (final p in players) p.id: p.cardCount},
      ),
    );

    var direction = TurnDirection.clockwise;
    var activeColour = openingCard.colour ?? CardColour.red;
    var phase = GamePhase.awaitingPlayerAction;
    var currentPlayerId = baseStarterId;
    var awaitingOpeningWild = false;

    events.add(
      OpeningCardRevealed(
        openingCard: openingCard,
        skippedWildCards: skippedWildDrawFours,
        activeColour: activeColour,
      ),
    );

    switch (openingCard.type) {
      case CardType.number:
      case CardType.skipEveryone:
        break;

      case CardType.wild:
        // Q1: Opening Wild prompts Player 0 to pick colour, then keeps turn on Player 0.
        phase = GamePhase.awaitingWildColour;
        awaitingOpeningWild = true;

      case CardType.skip:
        final next = TurnManager.nextActivePlayer(
          players: players,
          direction: direction,
          fromPlayerId: baseStarterId,
        )!;
        events.add(
          PlayerSkipped(
            playerId: baseStarterId,
            reason: SkipReason.skipCard,
          ),
        );
        currentPlayerId = next.id;

      case CardType.reverse:
        direction = TurnDirection.counterClockwise;
        events.add(
          DirectionReversed(
            newDirection: direction,
            causedByPlayerId: baseStarterId,
          ),
        );
        // Candidate A: reverseCount = 1 => previous seat (`N-1` when Player 0 is base).
        currentPlayerId = TurnManager.nextActivePlayer(
          players: players,
          direction: direction,
          fromPlayerId: baseStarterId,
        )!.id;

      case CardType.drawTwo:
        final drawn = <UnoCard>[deck.removeLast(), deck.removeLast()];
        final target = players.firstWhere((p) => p.id == baseStarterId);
        players = players
            .map(
              (p) => p.id == target.id
                  ? p.copyWith(hand: [...p.hand, ...drawn])
                  : p,
            )
            .toList();
        events.add(
          CardDrawn(
            playerId: target.id,
            count: 2,
            visibleCard: target.kind == PlayerKind.human ? drawn.last : null,
          ),
        );
        events.add(
          PlusTwoAccepted(playerId: target.id, cardsDrawnCount: 2),
        );
        events.add(
          PlayerSkipped(
            playerId: target.id,
            reason: SkipReason.plusTwoPenalty,
          ),
        );
        currentPlayerId = TurnManager.nextActivePlayer(
          players: players,
          direction: direction,
          fromPlayerId: baseStarterId,
        )!.id;

      case CardType.wildDrawFour:
        break;
    }

    if (roundNumber > 1) {
      events.add(
        ClassicRoundStarted(
          roundNumber: roundNumber,
          openingCardId: openingCard.id,
          startingPlayerId: currentPlayerId,
        ),
      );
    }
    events.add(TurnStarted(playerId: currentPlayerId, turnNumber: 1));

    final state = GameState(
      players: players,
      drawPile: deck,
      discardPile: [openingCard],
      activeColour: activeColour,
      direction: direction,
      currentPlayerId: currentPlayerId,
      phase: phase,
      turnNumber: 1,
      stateRevision: stateRevision,
    );

    return _RoundSetupResult(
      state: state,
      events: events,
      awaitingOpeningWildChoice: awaitingOpeningWild,
    );
  }

  @override
  GameMode get mode => GameMode.classic;

  @override
  bool get supportsPointScoring => true;

  @override
  int get classicGoalPoints => _goalPoints;

  @override
  int get roundNumber => _roundNumber;

  @override
  bool get isRoundComplete => _state.phase == GamePhase.roundComplete;

  @override
  Map<String, int> get cumulativeScoresByPlayerId =>
      Map<String, int>.unmodifiable(_cumulativeScores);

  @override
  ClassicRoundSummary? get lastRoundSummary => _lastRoundSummary;

  @override
  GameState get state => _state;

  @override
  Player? get currentPlayer => _state.currentPlayer;

  @override
  String? get currentPlayerId => _state.currentPlayerId;

  @override
  List<String> get finishedPlayerIds => _state.finishedOrder;

  @override
  List<Player> get finishedPlayers => _state.finishedPlayers;

  @override
  int get stateRevision => _state.stateRevision;

  @override
  bool get isGameComplete => _state.isGameComplete;

  @override
  bool get isHumanFinished => _state.isHumanFinished;

  @override
  bool get isSpectatorEligible => false;

  @override
  List<GameEvent> get eventHistory => List<GameEvent>.unmodifiable(_eventHistory);

  @override
  Stream<GameEvent> get events => _eventController.stream;

  @override
  PlayerPerspectiveSnapshot snapshotForPlayer(String playerId) =>
      _state.toPerspectiveSnapshot(playerId);

  @override
  PlayerPerspectiveSnapshot? humanSnapshot() {
    final human = _state.humanPlayer;
    return human == null ? null : _state.toPerspectiveSnapshot(human.id);
  }

  @override
  List<GameAction> legalActionsForCurrentPlayer() {
    final pid = _state.currentPlayerId;
    if (pid == null || _state.isGameComplete || isRoundComplete) {
      return const [];
    }
    return legalActionsForPlayer(pid);
  }

  @override
  List<GameAction> legalActionsForPlayer(String playerId) {
    final player = _state.playerById(playerId);
    if (player == null) return const [];

    final actions = <GameAction>[];
    final now = _clock.now();

    if (!_state.isGameComplete &&
        !isRoundComplete &&
        _state.currentPlayerId == playerId) {
      switch (_state.phase) {
        case GamePhase.awaitingPlayerAction:
          final playable = <PlayCardAction>[];
          for (final card in player.hand) {
            // Q2: Wild & Wild Draw Four are included whenever normally playable
            // (`isNormallyPlayable` returns true for any wild).
            if (CardMatcher.isNormallyPlayable(
              candidate: card,
              topDiscard: _state.topDiscard,
              activeColour: _state.activeColour,
            )) {
              playable.add(PlayCardAction(playerId: playerId, cardId: card.id));
            }
          }
          actions.addAll(playable);
          // Q3: Player can ONLY draw when holding 0 playable cards.
          if (playable.isEmpty) {
            actions.add(DrawCardAction(playerId: playerId));
          }

        case GamePhase.awaitingNormalDrawDecision:
          // Q3: Drawn playable card MUST be played (no Keep/Pass action).
          final drawnId = _state.pendingNormalDrawnCardId;
          if (drawnId != null) {
            actions.add(
              PlayDrawnCardAction(playerId: playerId, cardId: drawnId),
            );
          }

        case GamePhase.awaitingWildColour:
          for (final colour in CardColour.values) {
            actions.add(
              ChooseWildColourAction(playerId: playerId, colour: colour),
            );
          }

        case GamePhase.awaitingPlusTwoDecision:
        case GamePhase.awaitingLastChancePlusTwoDecision:
        case GamePhase.roundComplete:
        case GamePhase.gameComplete:
          break;
      }
    }

    final window = _state.unoWindow;
    if (!_state.isGameComplete &&
        !isRoundComplete &&
        window != null &&
        window.playerId == playerId &&
        window.isOpenAt(now) &&
        player.isActive &&
        player.cardCount == 1) {
      actions.add(DeclareUnoAction(playerId: playerId));
    }

    return List<GameAction>.unmodifiable(actions);
  }

  @override
  ActionResult chooseWildColour(String playerId, CardColour colour) =>
      submitAction(ChooseWildColourAction(playerId: playerId, colour: colour));

  @override
  ActionResult declareUno(String playerId) =>
      submitAction(DeclareUnoAction(playerId: playerId));

  @override
  ActionResult startNextRound() {
    if (_state.phase != GamePhase.roundComplete || _state.isGameComplete) {
      return ActionResult.rejected(
        state: _state,
        errorCode: ActionErrorCode.invalidPhaseForAction,
        message: 'Cannot start next round unless phase is roundComplete.',
      );
    }

    final nextRoundNumber = _roundNumber + 1;
    final setup = _dealRound(
      roundNumber: nextRoundNumber,
      stateRevision: _state.stateRevision + 1,
      config: _config,
      rng: _randomSource,
    );
    _roundNumber = nextRoundNumber;
    _awaitingOpeningWildChoice = setup.awaitingOpeningWildChoice;
    _commit(setup.state, setup.events);

    return ActionResult.accepted(state: _state, events: setup.events);
  }

  @override
  List<GameEvent> checkUnoTimeout() {
    final now = _clock.now();
    final window = _state.unoWindow;
    if (_state.isGameComplete ||
        isRoundComplete ||
        window == null ||
        !window.isExpiredAt(now)) {
      return const [];
    }

    final player = _state.playerById(window.playerId);
    if (player == null ||
        player.isFinished ||
        player.hasDeclaredUno ||
        player.cardCount != 1) {
      _state = _state.copyWith(
        clearUnoWindow: true,
        stateRevision: _state.stateRevision + 1,
      );
      return const [];
    }

    final drawResult = DrawPileManager.drawCards(
      state: _state,
      count: _unoMissedPenaltyCards,
      randomSource: _randomSource,
    );

    if (drawResult is DrawInsufficient) {
      _insufficientCardsPolicy.handleInsufficientCards(
        playerId: player.id,
        requestedCount: drawResult.requestedCount,
        availableCount: drawResult.availableCount,
        context: 'Classic UNO missed penalty draw',
      );
      final event = InsufficientPenaltyCards(
        playerId: player.id,
        requestedCount: drawResult.requestedCount,
        availableCount: drawResult.availableCount,
        context: 'Classic UNO missed penalty draw',
      );
      _state = _state.copyWith(
        clearUnoWindow: true,
        stateRevision: _state.stateRevision + 1,
      );
      _recordAndBroadcast([event]);
      return [event];
    }

    final success = drawResult as DrawSuccess;
    final updatedPlayer = player.copyWith(
      hand: [...player.hand, ...success.drawnCards],
      hasDeclaredUno: false,
    );
    final updatedPlayers = _replacePlayer(_state.players, updatedPlayer);
    final events = <GameEvent>[
      ...success.events,
      UnoMissed(
        playerId: player.id,
        penaltyCardsDrawn: _unoMissedPenaltyCards,
      ),
      CardDrawn(
        playerId: player.id,
        count: _unoMissedPenaltyCards,
        visibleCard: player.kind == PlayerKind.human
            ? success.drawnCards.last
            : null,
      ),
    ];

    final nextState = _state.copyWith(
      players: updatedPlayers,
      drawPile: success.drawPile,
      discardPile: success.discardPile,
      clearUnoWindow: true,
      stateRevision: _state.stateRevision + 1,
    );
    _commit(nextState, events);
    return List<GameEvent>.unmodifiable(events);
  }

  @override
  ActionResult submitAction(GameAction action, {int? expectedRevision}) {
    if (_actionInProgress) {
      return ActionResult.rejected(
        state: _state,
        errorCode: ActionErrorCode.concurrentActionRejected,
        message: 'Concurrent action rejected while another action is running.',
      );
    }

    _actionInProgress = true;
    try {
      if (expectedRevision != null &&
          expectedRevision != _state.stateRevision) {
        return ActionResult.rejected(
          state: _state,
          errorCode: ActionErrorCode.staleGameRevision,
          message:
              'Expected revision $expectedRevision, actual ${_state.stateRevision}.',
        );
      }

      if (_state.isGameComplete || isRoundComplete) {
        return ActionResult.rejected(
          state: _state,
          errorCode: ActionErrorCode.gameAlreadyComplete,
          message: 'Round or match is already complete.',
        );
      }

      if (action is DeclareUnoAction) {
        return _handleDeclareUno(action);
      }

      final preEvents = checkUnoTimeout();

      final player = _state.playerById(action.playerId);
      if (player == null) {
        return ActionResult.rejected(
          state: _state,
          errorCode: ActionErrorCode.unknownPlayer,
          message: 'Unknown player "${action.playerId}".',
        );
      }
      if (_state.currentPlayerId != action.playerId) {
        return ActionResult.rejected(
          state: _state,
          errorCode: ActionErrorCode.notPlayersTurn,
          message:
              'It is ${_state.currentPlayerId}\'s turn, not ${action.playerId}.',
        );
      }

      final result = switch (action) {
        PlayCardAction() => _handlePlayCard(action),
        DrawCardAction() => _handleDrawCard(action),
        PlayDrawnCardAction() => _handlePlayDrawnCard(action),
        ChooseWildColourAction() => _handleChooseWildColour(action),
        DeclareUnoAction() => throw StateError('Handled earlier'),
        KeepDrawnCardAction() ||
        PlayHeldPlusTwoAction() ||
        AcceptPlusTwoPenaltyAction() ||
        LastChanceDrawAction() ||
        PlayLastChancePlusTwoAction() ||
        KeepLastChancePlusTwoAndAcceptAction() => ActionResult.rejected(
          state: _state,
          errorCode: ActionErrorCode.invalidPhaseForAction,
          message: '${action.runtimeType} is not valid in Classic mode.',
        ),
      };

      if (preEvents.isNotEmpty && result.isAccepted) {
        return ActionResult.accepted(
          state: result.state,
          events: [...preEvents, ...result.events],
        );
      }
      return result;
    } finally {
      _actionInProgress = false;
    }
  }

  ActionResult _handleDeclareUno(DeclareUnoAction action) {
    final now = _clock.now();
    final window = _state.unoWindow;
    if (window == null || window.playerId != action.playerId) {
      return ActionResult.rejected(
        state: _state,
        errorCode: ActionErrorCode.noActiveUnoWindow,
        message: 'No active UNO window for player "${action.playerId}".',
      );
    }
    if (window.isExpiredAt(now)) {
      checkUnoTimeout();
      return ActionResult.rejected(
        state: _state,
        errorCode: ActionErrorCode.unoWindowExpired,
        message: 'UNO declaration window has expired.',
      );
    }

    final player = _state.playerById(action.playerId)!;
    if (player.cardCount != 1) {
      return ActionResult.rejected(
        state: _state,
        errorCode: ActionErrorCode.invalidPhaseForAction,
        message: 'Player must have exactly 1 card to declare UNO.',
      );
    }

    final updatedPlayer = player.copyWith(hasDeclaredUno: true);
    final events = <GameEvent>[
      UnoDeclared(playerId: player.id, isAutomatic: false),
    ];
    final nextState = _state.copyWith(
      players: _replacePlayer(_state.players, updatedPlayer),
      clearUnoWindow: true,
      stateRevision: _state.stateRevision + 1,
    );
    _commit(nextState, events);
    return ActionResult.accepted(state: _state, events: events);
  }

  ActionResult _handlePlayCard(PlayCardAction action) {
    if (_state.phase != GamePhase.awaitingPlayerAction) {
      return ActionResult.rejected(
        state: _state,
        errorCode: ActionErrorCode.invalidPhaseForAction,
        message: 'Cannot play a card during phase ${_state.phase.name}.',
      );
    }
    final player = _state.playerById(action.playerId)!;
    final cardIdx = player.hand.indexWhere((c) => c.id == action.cardId);
    if (cardIdx == -1) {
      return ActionResult.rejected(
        state: _state,
        errorCode: ActionErrorCode.cardNotInHand,
        message: 'Card "${action.cardId}" is not in ${player.id}\'s hand.',
      );
    }
    final card = player.hand[cardIdx];
    if (!CardMatcher.isNormallyPlayable(
      candidate: card,
      topDiscard: _state.topDiscard,
      activeColour: _state.activeColour,
    )) {
      return ActionResult.rejected(
        state: _state,
        errorCode: ActionErrorCode.cardNotPlayable,
        message: 'Card ${card.label} cannot be played on ${_state.topDiscard.label}.',
      );
    }

    return _executeCardPlay(player: player, card: card, cardIndex: cardIdx);
  }

  ActionResult _handleDrawCard(DrawCardAction action) {
    if (_state.phase != GamePhase.awaitingPlayerAction) {
      return ActionResult.rejected(
        state: _state,
        errorCode: ActionErrorCode.invalidPhaseForAction,
        message: 'Cannot draw during phase ${_state.phase.name}.',
      );
    }

    final player = _state.playerById(action.playerId)!;
    final hasPlayable = player.hand.any(
      (c) => CardMatcher.isNormallyPlayable(
        candidate: c,
        topDiscard: _state.topDiscard,
        activeColour: _state.activeColour,
      ),
    );
    // Q3: Drawing is forbidden if player has any playable card.
    if (hasPlayable) {
      return ActionResult.rejected(
        state: _state,
        errorCode: ActionErrorCode.invalidPhaseForAction,
        message: 'Classic mode allows drawing only when holding no playable card.',
      );
    }

    final drawResult = DrawPileManager.drawCards(
      state: _state,
      count: 1,
      randomSource: _randomSource,
    );
    if (drawResult is DrawInsufficient) {
      return _unresolvedInsufficient(
        playerId: player.id,
        requested: drawResult.requestedCount,
        available: drawResult.availableCount,
        context: 'Classic normal draw',
      );
    }

    final success = drawResult as DrawSuccess;
    final drawnCard = success.drawnCards.single;
    final updatedPlayer = player.copyWith(
      hand: [...player.hand, drawnCard],
      hasDeclaredUno: false,
    );
    final updatedPlayers = _replacePlayer(_state.players, updatedPlayer);
    final events = <GameEvent>[
      ...success.events,
      CardDrawn(
        playerId: player.id,
        count: 1,
        visibleCard: player.kind == PlayerKind.human ? drawnCard : null,
      ),
    ];

    final playable = CardMatcher.isNormallyPlayable(
      candidate: drawnCard,
      topDiscard: _state.topDiscard,
      activeColour: _state.activeColour,
    );

    if (playable) {
      // Q3: Forced to play the newly drawn playable card (no Keep/Pass).
      events.add(
        DrawnCardPlayable(
          playerId: player.id,
          visibleCard: player.kind == PlayerKind.human ? drawnCard : null,
        ),
      );
      final nextState = _state.copyWith(
        players: updatedPlayers,
        drawPile: success.drawPile,
        discardPile: success.discardPile,
        phase: GamePhase.awaitingNormalDrawDecision,
        pendingNormalDrawnCardId: drawnCard.id,
        stateRevision: _state.stateRevision + 1,
      );
      _commit(nextState, events);
      return ActionResult.accepted(state: _state, events: events);
    }

    // Drawn card is unplayable -> turn immediately passes to next player.
    final nextPlayer = TurnManager.nextActivePlayer(
      players: updatedPlayers,
      direction: _state.direction,
      fromPlayerId: player.id,
    )!;
    final nextTurn = _state.turnNumber + 1;
    events.add(TurnStarted(playerId: nextPlayer.id, turnNumber: nextTurn));

    final nextState = _state.copyWith(
      players: updatedPlayers,
      drawPile: success.drawPile,
      discardPile: success.discardPile,
      currentPlayerId: nextPlayer.id,
      phase: GamePhase.awaitingPlayerAction,
      turnNumber: nextTurn,
      clearPendingNormalDrawnCardId: true,
      stateRevision: _state.stateRevision + 1,
    );
    _commit(nextState, events);
    return ActionResult.accepted(state: _state, events: events);
  }

  ActionResult _handlePlayDrawnCard(PlayDrawnCardAction action) {
    if (_state.phase != GamePhase.awaitingNormalDrawDecision) {
      return ActionResult.rejected(
        state: _state,
        errorCode: ActionErrorCode.invalidPhaseForAction,
        message: 'No drawn-card decision is pending.',
      );
    }
    if (action.cardId != _state.pendingNormalDrawnCardId) {
      return ActionResult.rejected(
        state: _state,
        errorCode: ActionErrorCode.onlyNewlyDrawnCardPlayable,
        message: 'Must play the exact newly drawn card.',
      );
    }
    final player = _state.playerById(action.playerId)!;
    final cardIdx = player.hand.indexWhere((c) => c.id == action.cardId);
    if (cardIdx == -1) {
      return ActionResult.rejected(
        state: _state,
        errorCode: ActionErrorCode.cardNotInHand,
        message: 'Drawn card missing from hand.',
      );
    }
    return _executeCardPlay(
      player: player,
      card: player.hand[cardIdx],
      cardIndex: cardIdx,
    );
  }

  ActionResult _handleChooseWildColour(ChooseWildColourAction action) {
    if (_state.phase != GamePhase.awaitingWildColour) {
      return ActionResult.rejected(
        state: _state,
        errorCode: ActionErrorCode.invalidPhaseForAction,
        message: 'Not awaiting Wild colour selection.',
      );
    }

    final player = _state.playerById(action.playerId)!;
    final prevColour = _state.activeColour;
    final events = <GameEvent>[
      ColourChanged(
        previousColour: prevColour,
        newColour: action.colour,
        chosenByPlayerId: player.id,
      ),
      WildEffectResolved(playerId: player.id, chosenColour: action.colour),
    ];

    if (_awaitingOpeningWildChoice) {
      // Q1 (Candidate A): Opening Wild -> same player (Player 0) keeps Turn 1.
      _awaitingOpeningWildChoice = false;
      final nextState = _state.copyWith(
        activeColour: action.colour,
        phase: GamePhase.awaitingPlayerAction,
        pendingWildDrawFour: false,
        stateRevision: _state.stateRevision + 1,
      );
      _commit(nextState, events);
      return ActionResult.accepted(state: _state, events: events);
    }

    var workingState = _state.copyWith(activeColour: action.colour);

    if (_state.pendingWildDrawFour) {
      final victim = TurnManager.nextActivePlayer(
        players: workingState.players,
        direction: workingState.direction,
        fromPlayerId: player.id,
      )!;
      final drawResult = DrawPileManager.drawCards(
        state: workingState,
        count: 4,
        randomSource: _randomSource,
      );
      if (drawResult is DrawInsufficient) {
        return _unresolvedInsufficient(
          playerId: victim.id,
          requested: drawResult.requestedCount,
          available: drawResult.availableCount,
          context: 'Classic Wild Draw Four penalty',
        );
      }

      final success = drawResult as DrawSuccess;
      final updatedVictim = victim.copyWith(
        hand: [...victim.hand, ...success.drawnCards],
        hasDeclaredUno: false,
      );
      final updatedPlayers = _replacePlayer(workingState.players, updatedVictim);
      events.addAll(success.events);
      events.add(
        CardDrawn(
          playerId: victim.id,
          count: 4,
          visibleCard: victim.kind == PlayerKind.human
              ? success.drawnCards.last
              : null,
        ),
      );
      events.add(
        PlusFourApplied(
          sourcePlayerId: player.id,
          targetPlayerId: victim.id,
          chosenColour: action.colour,
          cardsDrawnCount: 4,
        ),
      );
      events.add(
        PlayerSkipped(
          playerId: victim.id,
          reason: SkipReason.wildDrawFour,
          causedByPlayerId: player.id,
        ),
      );

      final nextAfterVictim = TurnManager.nextActivePlayer(
        players: updatedPlayers,
        direction: workingState.direction,
        fromPlayerId: victim.id,
      )!;
      final nextTurn = workingState.turnNumber + 1;
      events.add(TurnStarted(playerId: nextAfterVictim.id, turnNumber: nextTurn));

      final nextState = workingState.copyWith(
        players: updatedPlayers,
        drawPile: success.drawPile,
        discardPile: success.discardPile,
        currentPlayerId: nextAfterVictim.id,
        phase: GamePhase.awaitingPlayerAction,
        turnNumber: nextTurn,
        pendingWildDrawFour: false,
        stateRevision: _state.stateRevision + 1,
      );
      _commit(nextState, events);
      return ActionResult.accepted(state: _state, events: events);
    }

    // Ordinary Wild -> advance 1 turn.
    final nextPlayer = TurnManager.nextActivePlayer(
      players: workingState.players,
      direction: workingState.direction,
      fromPlayerId: player.id,
    )!;
    final nextTurn = workingState.turnNumber + 1;
    events.add(TurnStarted(playerId: nextPlayer.id, turnNumber: nextTurn));

    final nextState = workingState.copyWith(
      currentPlayerId: nextPlayer.id,
      phase: GamePhase.awaitingPlayerAction,
      turnNumber: nextTurn,
      pendingWildDrawFour: false,
      stateRevision: _state.stateRevision + 1,
    );
    _commit(nextState, events);
    return ActionResult.accepted(state: _state, events: events);
  }

  ActionResult _executeCardPlay({
    required Player player,
    required UnoCard card,
    required int cardIndex,
  }) {
    final newHand = List<UnoCard>.from(player.hand)..removeAt(cardIndex);
    var updatedPlayer = player.copyWith(
      hand: newHand,
      hasDeclaredUno: newHand.length == 1 ? player.hasDeclaredUno : false,
    );

    final events = <GameEvent>[
      CardPlayed(
        playerId: player.id,
        card: card,
        remainingHandCount: newHand.length,
      ),
    ];

    var unoWindow = _state.unoWindow;
    var clearUnoWindow = false;
    if (newHand.length == 1) {
      if (player.kind == PlayerKind.cpu) {
        updatedPlayer = updatedPlayer.copyWith(hasDeclaredUno: true);
        events.add(UnoDeclared(playerId: player.id, isAutomatic: true));
      } else {
        final now = _clock.now();
        final expiresAt = now.add(_unoWindowDuration);
        unoWindow = UnoDeclarationWindow(
          playerId: player.id,
          openedAt: now,
          expiresAt: expiresAt,
        );
        events.add(
          UnoDeclarationOpened(
            playerId: player.id,
            openedAt: now,
            expiresAt: expiresAt,
          ),
        );
      }
    } else {
      clearUnoWindow = true;
    }

    var players = _replacePlayer(_state.players, updatedPlayer);
    final newDiscardPile = [..._state.discardPile, card];
    final previousColour = _state.activeColour;
    final nextActiveColour = card.colour ?? previousColour;
    if (card.colour != null && card.colour != previousColour) {
      events.add(
        ColourChanged(
          previousColour: previousColour,
          newColour: card.colour!,
          chosenByPlayerId: player.id,
        ),
      );
    }

    var workingState = _state.copyWith(
      players: players,
      discardPile: newDiscardPile,
      activeColour: nextActiveColour,
      clearPendingNormalDrawnCardId: true,
      unoWindow: unoWindow,
      clearUnoWindow: clearUnoWindow,
    );

    // Check round win BEFORE advancing turns or asking for wild colour.
    if (newHand.isEmpty) {
      return _finishRound(
        workingState: workingState,
        winnerId: player.id,
        leadingEvents: events,
      );
    }

    switch (card.type) {
      case CardType.number:
      case CardType.skipEveryone:
        final nextPlayer = TurnManager.nextActivePlayer(
          players: workingState.players,
          direction: workingState.direction,
          fromPlayerId: player.id,
        )!;
        final nextTurn = workingState.turnNumber + 1;
        events.add(TurnStarted(playerId: nextPlayer.id, turnNumber: nextTurn));
        workingState = workingState.copyWith(
          currentPlayerId: nextPlayer.id,
          phase: GamePhase.awaitingPlayerAction,
          turnNumber: nextTurn,
          stateRevision: _state.stateRevision + 1,
        );
        _commit(workingState, events);
        return ActionResult.accepted(state: _state, events: events);

      case CardType.skip:
        final skipped = TurnManager.nextActivePlayer(
          players: workingState.players,
          direction: workingState.direction,
          fromPlayerId: player.id,
        )!;
        events.add(
          PlayerSkipped(
            playerId: skipped.id,
            reason: SkipReason.skipCard,
            causedByPlayerId: player.id,
          ),
        );
        final nextAfterSkip = TurnManager.nextActivePlayer(
          players: workingState.players,
          direction: workingState.direction,
          fromPlayerId: skipped.id,
        )!;
        final nextTurn = workingState.turnNumber + 1;
        events.add(
          TurnStarted(playerId: nextAfterSkip.id, turnNumber: nextTurn),
        );
        workingState = workingState.copyWith(
          currentPlayerId: nextAfterSkip.id,
          phase: GamePhase.awaitingPlayerAction,
          turnNumber: nextTurn,
          stateRevision: _state.stateRevision + 1,
        );
        _commit(workingState, events);
        return ActionResult.accepted(state: _state, events: events);

      case CardType.reverse:
        final newDirection = workingState.direction.reversed;
        events.add(
          DirectionReversed(
            newDirection: newDirection,
            causedByPlayerId: player.id,
          ),
        );
        if (workingState.players.length == 2) {
          // 2-player Classic: Reverse acts like Skip -> other player skipped, same player goes again.
          final other = TurnManager.nextActivePlayer(
            players: workingState.players,
            direction: newDirection,
            fromPlayerId: player.id,
          )!;
          events.add(
            PlayerSkipped(
              playerId: other.id,
              reason: SkipReason.twoPlayerReverse,
              causedByPlayerId: player.id,
            ),
          );
          final nextTurn = workingState.turnNumber + 1;
          events.add(TurnStarted(playerId: player.id, turnNumber: nextTurn));
          workingState = workingState.copyWith(
            direction: newDirection,
            currentPlayerId: player.id,
            phase: GamePhase.awaitingPlayerAction,
            turnNumber: nextTurn,
            stateRevision: _state.stateRevision + 1,
          );
        } else {
          final nextPlayer = TurnManager.nextActivePlayer(
            players: workingState.players,
            direction: newDirection,
            fromPlayerId: player.id,
          )!;
          final nextTurn = workingState.turnNumber + 1;
          events.add(TurnStarted(playerId: nextPlayer.id, turnNumber: nextTurn));
          workingState = workingState.copyWith(
            direction: newDirection,
            currentPlayerId: nextPlayer.id,
            phase: GamePhase.awaitingPlayerAction,
            turnNumber: nextTurn,
            stateRevision: _state.stateRevision + 1,
          );
        }
        _commit(workingState, events);
        return ActionResult.accepted(state: _state, events: events);

      case CardType.drawTwo:
        // Classic: no +2 stacking; target immediately draws 2 and is skipped.
        final victim = TurnManager.nextActivePlayer(
          players: workingState.players,
          direction: workingState.direction,
          fromPlayerId: player.id,
        )!;
        final drawResult = DrawPileManager.drawCards(
          state: workingState,
          count: 2,
          randomSource: _randomSource,
        );
        if (drawResult is DrawInsufficient) {
          return _unresolvedInsufficient(
            playerId: victim.id,
            requested: drawResult.requestedCount,
            available: drawResult.availableCount,
            context: 'Classic Draw Two penalty',
          );
        }
        final success = drawResult as DrawSuccess;
        final updatedVictim = victim.copyWith(
          hand: [...victim.hand, ...success.drawnCards],
          hasDeclaredUno: false,
        );
        players = _replacePlayer(workingState.players, updatedVictim);
        events.addAll(success.events);
        events.add(
          CardDrawn(
            playerId: victim.id,
            count: 2,
            visibleCard: victim.kind == PlayerKind.human
                ? success.drawnCards.last
                : null,
          ),
        );
        events.add(PlusTwoAccepted(playerId: victim.id, cardsDrawnCount: 2));
        events.add(
          PlayerSkipped(
            playerId: victim.id,
            reason: SkipReason.plusTwoPenalty,
            causedByPlayerId: player.id,
          ),
        );

        final nextAfterVictim = TurnManager.nextActivePlayer(
          players: players,
          direction: workingState.direction,
          fromPlayerId: victim.id,
        )!;
        final nextTurn = workingState.turnNumber + 1;
        events.add(
          TurnStarted(playerId: nextAfterVictim.id, turnNumber: nextTurn),
        );
        workingState = workingState.copyWith(
          players: players,
          drawPile: success.drawPile,
          discardPile: success.discardPile,
          currentPlayerId: nextAfterVictim.id,
          phase: GamePhase.awaitingPlayerAction,
          turnNumber: nextTurn,
          stateRevision: _state.stateRevision + 1,
        );
        _commit(workingState, events);
        return ActionResult.accepted(state: _state, events: events);

      case CardType.wild:
      case CardType.wildDrawFour:
        workingState = workingState.copyWith(
          phase: GamePhase.awaitingWildColour,
          pendingWildDrawFour: card.type == CardType.wildDrawFour,
          stateRevision: _state.stateRevision + 1,
        );
        _commit(workingState, events);
        return ActionResult.accepted(state: _state, events: events);
    }
  }

  ActionResult _finishRound({
    required GameState workingState,
    required String winnerId,
    required List<GameEvent> leadingEvents,
  }) {
    final pointsAwarded = ClassicScoring.roundPointsAwarded(
      players: workingState.players,
      roundWinnerId: winnerId,
    );
    _cumulativeScores[winnerId] =
        (_cumulativeScores[winnerId] ?? 0) + pointsAwarded;
    final targetReached = _cumulativeScores[winnerId]! >= _goalPoints;

    final remainingByPlayer = ClassicScoring.remainingHandPointsByPlayer(
      workingState.players,
    );
    final revealedHands = <String, List<UnoCard>>{
      for (final p in workingState.players) p.id: p.hand,
    };

    _lastRoundSummary = ClassicRoundSummary(
      roundNumber: _roundNumber,
      winnerId: winnerId,
      pointsAwarded: pointsAwarded,
      cumulativeScores: _cumulativeScores,
      remainingHandPoints: remainingByPlayer,
      revealedHands: revealedHands,
      isMatchComplete: targetReached,
      goalPoints: _goalPoints,
    );

    final events = <GameEvent>[
      ...leadingEvents,
      ClassicRoundFinished(
        roundNumber: _roundNumber,
        winnerId: winnerId,
        pointsAwarded: pointsAwarded,
        cumulativeScoresByPlayerId: Map<String, int>.unmodifiable(
          _cumulativeScores,
        ),
        targetScoreReached: targetReached,
      ),
    ];

    if (targetReached) {
      final rankedIds = ClassicScoring.rankedPlayerIds(
        players: workingState.players,
        cumulativeScores: _cumulativeScores,
        roundWinnerId: winnerId,
      );
      final rankById = <String, int>{
        for (var i = 0; i < rankedIds.length; i++) rankedIds[i]: i + 1,
      };
      final rankedPlayers = workingState.players
          .map((p) => p.copyWith(finishingPosition: rankById[p.id]))
          .toList();
      events.add(GameFinished(finishingOrder: rankedIds));

      final finalState = workingState.copyWith(
        players: rankedPlayers,
        clearCurrentPlayerId: true,
        phase: GamePhase.gameComplete,
        finishedOrder: rankedIds,
        clearUnoWindow: true,
        pendingWildDrawFour: false,
        stateRevision: _state.stateRevision + 1,
      );
      _commit(finalState, events);
    } else {
      final roundEndState = workingState.copyWith(
        clearCurrentPlayerId: true,
        phase: GamePhase.roundComplete,
        clearUnoWindow: true,
        pendingWildDrawFour: false,
        stateRevision: _state.stateRevision + 1,
      );
      _commit(roundEndState, events);
    }

    return ActionResult.accepted(state: _state, events: events);
  }

  ActionResult _unresolvedInsufficient({
    required String playerId,
    required int requested,
    required int available,
    required String context,
  }) {
    _insufficientCardsPolicy.handleInsufficientCards(
      playerId: playerId,
      requestedCount: requested,
      availableCount: available,
      context: context,
    );
    final event = InsufficientPenaltyCards(
      playerId: playerId,
      requestedCount: requested,
      availableCount: available,
      context: context,
    );
    _recordAndBroadcast([event]);
    return ActionResult.unresolvedInsufficientCards(
      state: _state,
      events: [event],
      message:
          'Insufficient cards for $context (requested $requested, available $available).',
    );
  }

  List<Player> _replacePlayer(List<Player> players, Player updated) {
    return players
        .map((p) => p.id == updated.id ? updated : p)
        .toList(growable: false);
  }

  void _commit(GameState nextState, List<GameEvent> events) {
    _state = nextState;
    _recordAndBroadcast(events);
  }

  void _recordAndBroadcast(List<GameEvent> events) {
    if (events.isEmpty) return;
    _eventHistory.addAll(events);
    if (!_eventController.isClosed) {
      for (final event in events) {
        _eventController.add(event);
      }
    }
  }

  @override
  Future<void> dispose() async {
    await _eventController.close();
  }
}

class _RoundSetupResult {
  const _RoundSetupResult({
    required this.state,
    required this.events,
    required this.awaitingOpeningWildChoice,
  });

  final GameState state;
  final List<GameEvent> events;
  final bool awaitingOpeningWildChoice;
}
