import 'uno_card.dart';

/// Distinguishes human-controlled and CPU-controlled players.
///
/// CPU difficulty is intentionally omitted here and owned by Stage 2 so it
/// never leaks into human-facing gameplay state.
enum PlayerKind { human, cpu }

/// Immutable state of a participant in an UNO X match.
class Player {
  Player({
    required this.id,
    required this.name,
    required this.kind,
    List<UnoCard> hand = const [],
    this.finishingPosition,
    this.hasDeclaredUno = false,
  }) : hand = List<UnoCard>.unmodifiable(hand) {
    if (id.trim().isEmpty) {
      throw ArgumentError.value(id, 'id', 'Player id must not be empty.');
    }
    if (name.trim().isEmpty) {
      throw ArgumentError.value(name, 'name', 'Player name must not be empty.');
    }
    if (finishingPosition != null && finishingPosition! < 1) {
      throw ArgumentError.value(
        finishingPosition,
        'finishingPosition',
        'Finishing position must be >= 1.',
      );
    }
  }

  /// Stable identifier used across turns and events.
  final String id;

  /// Display name of the player.
  final String name;

  /// Whether this player is human or CPU.
  final PlayerKind kind;

  /// Unmodifiable list of cards currently held by this player.
  final List<UnoCard> hand;

  /// 1-based finishing rank once this player empties their hand; `null` while active.
  final int? finishingPosition;

  /// Whether UNO has been declared for the player's current 1-card state.
  final bool hasDeclaredUno;

  /// Whether this player is still active in the game.
  bool get isActive => finishingPosition == null;

  /// Whether this player has finished the game.
  bool get isFinished => finishingPosition != null;

  /// Number of cards currently in hand.
  int get cardCount => hand.length;

  /// Returns a copy of this player with selected fields updated.
  Player copyWith({
    List<UnoCard>? hand,
    int? finishingPosition,
    bool clearFinishingPosition = false,
    bool? hasDeclaredUno,
  }) {
    return Player(
      id: id,
      name: name,
      kind: kind,
      hand: hand ?? this.hand,
      finishingPosition: clearFinishingPosition
          ? null
          : (finishingPosition ?? this.finishingPosition),
      hasDeclaredUno: hasDeclaredUno ?? this.hasDeclaredUno,
    );
  }

  /// Creates a safe public summary that hides private hand contents.
  PlayerSummary toSummary() {
    return PlayerSummary(
      id: id,
      name: name,
      kind: kind,
      cardCount: hand.length,
      finishingPosition: finishingPosition,
      hasDeclaredUno: hasDeclaredUno,
    );
  }
}

/// Safe public view of a player that omits private [UnoCard] instances.
class PlayerSummary {
  const PlayerSummary({
    required this.id,
    required this.name,
    required this.kind,
    required this.cardCount,
    required this.finishingPosition,
    required this.hasDeclaredUno,
  });

  final String id;
  final String name;
  final PlayerKind kind;
  final int cardCount;
  final int? finishingPosition;
  final bool hasDeclaredUno;

  bool get isActive => finishingPosition == null;
  bool get isFinished => finishingPosition != null;
}
