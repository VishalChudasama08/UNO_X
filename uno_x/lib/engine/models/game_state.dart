import 'card_colour.dart';
import 'game_phase.dart';
import 'player.dart';
import 'turn_direction.dart';
import 'uno_card.dart';

/// Complete immutable snapshot of an UNO X match state.
///
/// All collections are unmodifiable. For UI or CPU consumption that must hide
/// opponents' private hands, use [PlayerPerspectiveSnapshot] via
/// `UnoGameEngine.snapshotForPlayer`.
class GameState {
  GameState({
    required List<Player> players,
    required List<UnoCard> drawPile,
    required List<UnoCard> discardPile,
    required this.activeColour,
    required this.direction,
    required this.currentPlayerId,
    required this.phase,
    required this.turnNumber,
    this.stateRevision = 0,
    this.pendingPlusTwoPenalty = 0,
    this.pendingWildDrawFour = false,
    this.pendingNormalDrawnCardId,
    this.pendingLastChanceCard,
    this.unoWindow,
    List<String> finishedOrder = const [],
  }) : players = List<Player>.unmodifiable(players),
       drawPile = List<UnoCard>.unmodifiable(drawPile),
       discardPile = List<UnoCard>.unmodifiable(discardPile),
       finishedOrder = List<String>.unmodifiable(finishedOrder);

  /// Ordered players around the table.
  final List<Player> players;

  /// Remaining face-down draw pile (`last` is top card to be drawn next).
  final List<UnoCard> drawPile;

  /// Face-up discard pile (`last` is the visible top card).
  final List<UnoCard> discardPile;

  /// Currently active suit colour.
  final CardColour activeColour;

  /// Current rotation direction.
  final TurnDirection direction;

  /// ID of the player who owns the current turn or pending decision, or `null`
  /// when [phase] is [GamePhase.gameComplete].
  final String? currentPlayerId;

  /// Current state-machine phase.
  final GamePhase phase;

  /// 1-based counter incremented each time a new turn begins.
  final int turnNumber;

  /// Monotonically incremented revision bumped on every committed engine state
  /// mutation, used to reject stale async actions safely.
  final int stateRevision;

  /// Accumulated +2 penalty waiting on [currentPlayerId] when
  /// [phase] is [GamePhase.awaitingPlusTwoDecision] or
  /// [GamePhase.awaitingLastChancePlusTwoDecision]; `0` otherwise.
  final int pendingPlusTwoPenalty;

  /// Whether the pending [GamePhase.awaitingWildColour] choice comes from a
  /// Wild +4 (`true`) or an ordinary Wild (`false`).
  final bool pendingWildDrawFour;

  /// Card ID of the newly drawn playable card during
  /// [GamePhase.awaitingNormalDrawDecision]; `null` otherwise.
  final String? pendingNormalDrawnCardId;

  /// Newly drawn +2 card held outside the player's hand while awaiting PLAY vs
  /// KEEP in [GamePhase.awaitingLastChancePlusTwoDecision]; `null` otherwise.
  final UnoCard? pendingLastChanceCard;

  /// Active UNO declaration window for the human player, if open.
  final UnoDeclarationWindow? unoWindow;

  /// Player IDs in the exact order they finished (`1st`, `2nd`, ...).
  final List<String> finishedOrder;

  /// Visible top card on the discard pile.
  UnoCard get topDiscard => discardPile.last;

  /// Currently active players (not yet finished).
  List<Player> get activePlayers =>
      players.where((p) => p.isActive).toList(growable: false);

  /// Players who have finished, ordered by [finishingPosition].
  List<Player> get finishedPlayers => finishedOrder
      .map((id) => playerById(id))
      .whereType<Player>()
      .toList(growable: false);

  /// Whether all players have finished and the match has concluded.
  bool get isGameComplete => phase == GamePhase.gameComplete;

  /// The human player in the match, if configured.
  Player? get humanPlayer {
    for (final p in players) {
      if (p.kind == PlayerKind.human) return p;
    }
    return null;
  }

  /// Whether the human player has already finished.
  bool get isHumanFinished => humanPlayer?.isFinished ?? false;

  /// Whether spectator WATCH/LEAVE choice is relevant: human has finished
  /// while the match is still ongoing with remaining active CPUs.
  bool get isSpectatorEligible => isHumanFinished && !isGameComplete;

  /// Current player object, or `null` when the game is complete.
  Player? get currentPlayer =>
      currentPlayerId == null ? null : playerById(currentPlayerId!);

  /// Finds a player by [id], or returns `null` if not found.
  Player? playerById(String id) {
    for (final player in players) {
      if (player.id == id) return player;
    }
    return null;
  }

  /// Derives the structured [PendingDecision] for the current phase, if any.
  PendingDecision? get pendingDecision {
    final pid = currentPlayerId;
    if (pid == null) return null;
    switch (phase) {
      case GamePhase.awaitingPlayerAction:
      case GamePhase.roundComplete:
      case GamePhase.gameComplete:
        return null;
      case GamePhase.awaitingWildColour:
        return WildColourDecision(
          playerId: pid,
          isWildDrawFour: pendingWildDrawFour,
        );
      case GamePhase.awaitingNormalDrawDecision:
        final cardId = pendingNormalDrawnCardId;
        final player = playerById(pid);
        if (cardId == null || player == null) return null;
        final card = player.hand.firstWhere((c) => c.id == cardId);
        return NormalDrawDecision(playerId: pid, drawnCard: card);
      case GamePhase.awaitingPlusTwoDecision:
        final player = playerById(pid);
        final hasPlusTwo =
            player?.hand.any((c) => c.type.name == 'drawTwo') ?? false;
        return PlusTwoChallengeDecision(
          playerId: pid,
          accumulatedPenalty: pendingPlusTwoPenalty,
          hasHeldPlusTwo: hasPlusTwo,
        );
      case GamePhase.awaitingLastChancePlusTwoDecision:
        final card = pendingLastChanceCard;
        if (card == null) return null;
        return LastChancePlusTwoDecision(
          playerId: pid,
          drawnPlusTwoCard: card,
          accumulatedPenalty: pendingPlusTwoPenalty,
        );
    }
  }

  /// Creates a safe perspective snapshot exposing only [viewerPlayerId]'s
  /// private hand and public summaries for everyone else.
  PlayerPerspectiveSnapshot toPerspectiveSnapshot(String viewerPlayerId) {
    final viewer = playerById(viewerPlayerId);
    if (viewer == null) {
      throw ArgumentError.value(
        viewerPlayerId,
        'viewerPlayerId',
        'Unknown player ID.',
      );
    }

    final isViewerTurn = currentPlayerId == viewerPlayerId;

    return PlayerPerspectiveSnapshot(
      viewerPlayerId: viewerPlayerId,
      viewerHand: viewer.hand,
      players: players.map((p) => p.toSummary()).toList(growable: false),
      drawPileCount: drawPile.length,
      discardPileCount: discardPile.length,
      topDiscard: topDiscard,
      previousDiscard: discardPile.length >= 2
          ? discardPile[discardPile.length - 2]
          : null,
      activeColour: activeColour,
      direction: direction,
      currentPlayerId: currentPlayerId,
      phase: phase,
      turnNumber: turnNumber,
      stateRevision: stateRevision,
      pendingPlusTwoPenalty: pendingPlusTwoPenalty,
      pendingWildDrawFour: pendingWildDrawFour,
      pendingNormalDrawnCardId: isViewerTurn ? pendingNormalDrawnCardId : null,
      pendingLastChanceCard: isViewerTurn ? pendingLastChanceCard : null,
      isUnoWindowOpenForViewer:
          unoWindow != null && unoWindow!.playerId == viewerPlayerId,
      finishedOrder: finishedOrder,
      isGameComplete: isGameComplete,
      isSpectatorEligible: isSpectatorEligible,
    );
  }

  /// Returns an updated copy of [GameState].
  GameState copyWith({
    List<Player>? players,
    List<UnoCard>? drawPile,
    List<UnoCard>? discardPile,
    CardColour? activeColour,
    TurnDirection? direction,
    String? currentPlayerId,
    bool clearCurrentPlayerId = false,
    GamePhase? phase,
    int? turnNumber,
    int? stateRevision,
    int? pendingPlusTwoPenalty,
    bool? pendingWildDrawFour,
    String? pendingNormalDrawnCardId,
    bool clearPendingNormalDrawnCardId = false,
    UnoCard? pendingLastChanceCard,
    bool clearPendingLastChanceCard = false,
    UnoDeclarationWindow? unoWindow,
    bool clearUnoWindow = false,
    List<String>? finishedOrder,
  }) {
    return GameState(
      players: players ?? this.players,
      drawPile: drawPile ?? this.drawPile,
      discardPile: discardPile ?? this.discardPile,
      activeColour: activeColour ?? this.activeColour,
      direction: direction ?? this.direction,
      currentPlayerId: clearCurrentPlayerId
          ? null
          : (currentPlayerId ?? this.currentPlayerId),
      phase: phase ?? this.phase,
      turnNumber: turnNumber ?? this.turnNumber,
      stateRevision: stateRevision ?? this.stateRevision,
      pendingPlusTwoPenalty:
          pendingPlusTwoPenalty ?? this.pendingPlusTwoPenalty,
      pendingWildDrawFour: pendingWildDrawFour ?? this.pendingWildDrawFour,
      pendingNormalDrawnCardId: clearPendingNormalDrawnCardId
          ? null
          : (pendingNormalDrawnCardId ?? this.pendingNormalDrawnCardId),
      pendingLastChanceCard: clearPendingLastChanceCard
          ? null
          : (pendingLastChanceCard ?? this.pendingLastChanceCard),
      unoWindow: clearUnoWindow ? null : (unoWindow ?? this.unoWindow),
      finishedOrder: finishedOrder ?? this.finishedOrder,
    );
  }
}

/// Safe game-state snapshot scoped to a single viewer (human UI or one CPU).
///
/// Prevents opponents' private cards from leaking into Stage 2 CPU decisions
/// or Stage 3 presentation layers.
class PlayerPerspectiveSnapshot {
  PlayerPerspectiveSnapshot({
    required this.viewerPlayerId,
    required List<UnoCard> viewerHand,
    required List<PlayerSummary> players,
    required this.drawPileCount,
    required this.discardPileCount,
    required this.topDiscard,
    this.previousDiscard,
    required this.activeColour,
    required this.direction,
    required this.currentPlayerId,
    required this.phase,
    required this.turnNumber,
    this.stateRevision = 0,
    required this.pendingPlusTwoPenalty,
    required this.pendingWildDrawFour,
    required this.pendingNormalDrawnCardId,
    required this.pendingLastChanceCard,
    required this.isUnoWindowOpenForViewer,
    required List<String> finishedOrder,
    required this.isGameComplete,
    required this.isSpectatorEligible,
  }) : viewerHand = List<UnoCard>.unmodifiable(viewerHand),
       players = List<PlayerSummary>.unmodifiable(players),
       finishedOrder = List<String>.unmodifiable(finishedOrder);

  final String viewerPlayerId;
  final List<UnoCard> viewerHand;
  final List<PlayerSummary> players;
  final int drawPileCount;
  final int discardPileCount;
  final UnoCard topDiscard;
  final UnoCard? previousDiscard;
  final CardColour activeColour;
  final TurnDirection direction;
  final String? currentPlayerId;
  final GamePhase phase;
  final int turnNumber;
  final int stateRevision;
  final int pendingPlusTwoPenalty;
  final bool pendingWildDrawFour;
  final String? pendingNormalDrawnCardId;
  final UnoCard? pendingLastChanceCard;
  final bool isUnoWindowOpenForViewer;
  final List<String> finishedOrder;
  final bool isGameComplete;
  final bool isSpectatorEligible;

  PlayerSummary? playerSummaryById(String id) {
    for (final p in players) {
      if (p.id == id) return p;
    }
    return null;
  }
}
