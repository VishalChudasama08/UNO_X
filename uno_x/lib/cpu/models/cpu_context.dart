import '../../engine/uno_x_engine.dart';
import 'cpu_difficulty.dart';
import 'cpu_profile.dart';

/// Publicly observable table action extracted from public [GameEvent]s.
///
/// Never includes hidden opponent hands or draw-pile order.
class PublicPlayRecord {
  const PublicPlayRecord({
    required this.playerId,
    required this.description,
    this.playedCard,
    this.activeColourAfter,
    this.drewWithoutPlaying = false,
  });

  final String playerId;
  final String description;
  final UnoCard? playedCard;
  final CardColour? activeColourAfter;
  final bool drewWithoutPlaying;
}

/// Restricted, immutable decision context passed to a CPU strategy.
///
/// Constructed exclusively from the acting CPU's [PlayerPerspectiveSnapshot],
/// engine-provided `legalActions`, and public event history. Guarantees that
/// no hidden opponent hands, future draw-pile cards, or engine seeds are
/// accessible to AI logic.
class CpuDecisionContext {
  CpuDecisionContext({
    required this.snapshot,
    required List<GameAction> legalActions,
    required this.profile,
    List<PublicPlayRecord> recentPublicHistory = const [],
  }) : legalActions = List<GameAction>.unmodifiable(legalActions),
       recentPublicHistory = List<PublicPlayRecord>.unmodifiable(
         recentPublicHistory,
       ) {
    if (snapshot.currentPlayerId != snapshot.viewerPlayerId) {
      throw ArgumentError(
        'CpuDecisionContext viewer (${snapshot.viewerPlayerId}) must match '
        'currentPlayerId (${snapshot.currentPlayerId}).',
      );
    }
  }

  /// Convenience builder from a live [UnoSessionEngine] for [cpuPlayerId].
  ///
  /// Extracts only [UnoSessionEngine.snapshotForPlayer],
  /// [UnoSessionEngine.legalActionsForPlayer], and sanitized public events.
  factory CpuDecisionContext.fromEngine({
    required UnoSessionEngine engine,
    required String cpuPlayerId,
    required CpuDifficulty difficulty,
    CpuStrategyProfile? profileOverride,
    int maxHistoryItems = 24,
  }) {
    final snapshot = engine.snapshotForPlayer(cpuPlayerId);
    final legalActions = engine.legalActionsForPlayer(cpuPlayerId);
    final publicHistory = sanitizePublicEvents(
      engine.eventHistory,
      maxItems: maxHistoryItems,
    );

    return CpuDecisionContext(
      snapshot: snapshot,
      legalActions: legalActions,
      profile: profileOverride ?? CpuStrategyProfile.forDifficulty(difficulty),
      recentPublicHistory: publicHistory,
    );
  }

  /// Projects only publicly visible table events into [PublicPlayRecord]s.
  ///
  /// Explicitly discards any `visibleCard` from draw events so human-drawn
  /// cards or private draw info never leak to CPU players.
  static List<PublicPlayRecord> sanitizePublicEvents(
    List<GameEvent> events, {
    int maxItems = 24,
  }) {
    final records = <PublicPlayRecord>[];
    for (final event in events) {
      switch (event) {
        case CardPlayed(:final playerId, :final card):
          records.add(
            PublicPlayRecord(
              playerId: playerId,
              description: 'played ${card.label}',
              playedCard: card,
              activeColourAfter: card.colour,
            ),
          );
        case ColourChanged(:final chosenByPlayerId, :final newColour):
          records.add(
            PublicPlayRecord(
              playerId: chosenByPlayerId,
              description: 'chose ${newColour.name}',
              activeColourAfter: newColour,
            ),
          );
        case CardDrawn(:final playerId, :final count):
          records.add(
            PublicPlayRecord(
              playerId: playerId,
              description: 'drew $count',
              drewWithoutPlaying: count == 1,
            ),
          );
        case PlusTwoAccepted(:final playerId, :final cardsDrawnCount):
          records.add(
            PublicPlayRecord(
              playerId: playerId,
              description: 'accepted +$cardsDrawnCount',
            ),
          );
        case PlusFourApplied(
          :final targetPlayerId,
          :final chosenColour,
          :final cardsDrawnCount,
        ):
          records.add(
            PublicPlayRecord(
              playerId: targetPlayerId,
              description: 'hit by +$cardsDrawnCount (${chosenColour.name})',
              activeColourAfter: chosenColour,
            ),
          );
        default:
          break;
      }
    }

    if (records.length > maxItems) {
      return List<PublicPlayRecord>.unmodifiable(
        records.sublist(records.length - maxItems),
      );
    }
    return List<PublicPlayRecord>.unmodifiable(records);
  }

  final PlayerPerspectiveSnapshot snapshot;
  final List<GameAction> legalActions;
  final CpuStrategyProfile profile;
  final List<PublicPlayRecord> recentPublicHistory;

  String get cpuPlayerId => snapshot.viewerPlayerId;
  List<UnoCard> get ownHand => snapshot.viewerHand;
  UnoCard get topDiscard => snapshot.topDiscard;
  CardColour get activeColour => snapshot.activeColour;
  TurnDirection get direction => snapshot.direction;
  GamePhase get phase => snapshot.phase;
  int get pendingPlusTwoPenalty => snapshot.pendingPlusTwoPenalty;
}
