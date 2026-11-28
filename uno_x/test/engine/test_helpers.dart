import 'package:uno_x/engine/uno_x_engine.dart';

/// Helper utilities for constructing valid, 116-card-conserving [GameState]
/// test fixtures using real cards from [DeckBuilder.buildStandardDeck].
class EngineTestHelper {
  EngineTestHelper._();

  /// Pulls specific cards matching predicates from the standard 116-card deck
  /// and places all remaining cards into the draw pile so invariants hold.
  static GameState buildCustomState({
    required List<PlayerSpec> players,
    required bool Function(UnoCard) topDiscardPredicate,
    CardColour? activeColourOverride,
    TurnDirection direction = TurnDirection.clockwise,
    String? currentPlayerId,
    GamePhase phase = GamePhase.awaitingPlayerAction,
    int turnNumber = 1,
    int pendingPlusTwoPenalty = 0,
    bool pendingWildDrawFour = false,
    String? pendingNormalDrawnCardId,
    UnoCard? pendingLastChanceCard,
    UnoDeclarationWindow? unoWindow,
    List<String> finishedOrder = const [],
    List<bool Function(UnoCard)> extraDiscardBeneathTop = const [],
    List<bool Function(UnoCard)> topOfDrawPilePredicates = const [],
  }) {
    final pool = List<UnoCard>.from(DeckBuilder.buildStandardDeck());

    UnoCard takeFirst(bool Function(UnoCard) predicate, String description) {
      final idx = pool.indexWhere(predicate);
      if (idx == -1) {
        throw StateError('No card left in deck matching $description');
      }
      return pool.removeAt(idx);
    }

    final builtPlayers = <Player>[];
    for (final spec in players) {
      final hand = <UnoCard>[];
      for (final pred in spec.cardPredicates) {
        hand.add(takeFirst(pred, 'hand card for ${spec.id}'));
      }
      builtPlayers.add(
        Player(
          id: spec.id,
          name: spec.name,
          kind: spec.kind,
          hand: hand,
          finishingPosition: spec.finishingPosition,
          hasDeclaredUno: spec.hasDeclaredUno,
        ),
      );
    }

    final beneath = <UnoCard>[
      for (final pred in extraDiscardBeneathTop)
        takeFirst(pred, 'beneath discard'),
    ];
    final topDiscard = takeFirst(topDiscardPredicate, 'top discard');
    final discardPile = <UnoCard>[...beneath, topDiscard];

    // Cards ordered so the first predicate in topOfDrawPilePredicates will be
    // drawn first (`drawPile.removeLast()`).
    final forcedTopCards = <UnoCard>[
      for (final pred in topOfDrawPilePredicates)
        takeFirst(pred, 'forced draw pile top'),
    ];
    final drawPile = <UnoCard>[...pool, ...forcedTopCards.reversed];

    final effectiveColour =
        activeColourOverride ?? topDiscard.colour ?? CardColour.red;

    return GameState(
      players: builtPlayers,
      drawPile: drawPile,
      discardPile: discardPile,
      activeColour: effectiveColour,
      direction: direction,
      currentPlayerId: phase == GamePhase.gameComplete
          ? null
          : (currentPlayerId ?? builtPlayers.first.id),
      phase: phase,
      turnNumber: turnNumber,
      pendingPlusTwoPenalty: pendingPlusTwoPenalty,
      pendingWildDrawFour: pendingWildDrawFour,
      pendingNormalDrawnCardId: pendingNormalDrawnCardId,
      pendingLastChanceCard: pendingLastChanceCard,
      unoWindow: unoWindow,
      finishedOrder: finishedOrder,
    );
  }

  /// Predicate matching a coloured number card.
  static bool Function(UnoCard) numberCard(CardColour colour, int number) =>
      (c) =>
          c.type == CardType.number && c.colour == colour && c.number == number;

  /// Predicate matching a coloured action card.
  static bool Function(UnoCard) actionCard(CardColour colour, CardType type) =>
      (c) => c.type == type && c.colour == colour;

  /// Predicate matching a Wild or Wild +4 card.
  static bool Function(UnoCard) wildCard([CardType type = CardType.wild]) =>
      (c) => c.type == type;
}

class PlayerSpec {
  const PlayerSpec({
    required this.id,
    required this.name,
    required this.kind,
    required this.cardPredicates,
    this.finishingPosition,
    this.hasDeclaredUno = false,
  });

  final String id;
  final String name;
  final PlayerKind kind;
  final List<bool Function(UnoCard)> cardPredicates;
  final int? finishingPosition;
  final bool hasDeclaredUno;
}
