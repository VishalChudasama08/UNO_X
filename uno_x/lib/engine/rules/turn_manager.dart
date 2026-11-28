import '../models/player.dart';
import '../models/turn_direction.dart';

/// Centralized turn-order and active-player rotation helper.
///
/// Uses stable player IDs rather than mutable list indices so finished players
/// are cleanly skipped without corrupting rotation in either direction.
class TurnManager {
  const TurnManager._();

  /// Returns the next active player after [fromPlayerId] following [direction].
  ///
  /// Finished players are skipped. Works safely even if [fromPlayerId] has just
  /// finished and is no longer active. Returns `null` if no active players
  /// remain.
  static Player? nextActivePlayer({
    required List<Player> players,
    required TurnDirection direction,
    required String fromPlayerId,
  }) {
    if (players.isEmpty) return null;

    final startIndex = players.indexWhere((p) => p.id == fromPlayerId);
    if (startIndex == -1) {
      throw ArgumentError.value(
        fromPlayerId,
        'fromPlayerId',
        'Player ID not found in players list.',
      );
    }

    final step = direction == TurnDirection.clockwise ? 1 : -1;
    final count = players.length;

    for (var offset = 1; offset <= count; offset++) {
      final idx = (startIndex + step * offset) % count;
      final normalizedIdx = idx < 0 ? idx + count : idx;
      final candidate = players[normalizedIdx];
      if (candidate.isActive) {
        return candidate;
      }
    }

    return null;
  }

  /// Returns all active players other than [fromPlayerId] in [direction]
  /// starting immediately after [fromPlayerId].
  ///
  /// Used for [CardType.skipEveryone] so finished players are excluded and the
  /// remaining active opponents are ordered consistently for presentation.
  static List<Player> otherActivePlayersInOrder({
    required List<Player> players,
    required TurnDirection direction,
    required String fromPlayerId,
  }) {
    if (players.isEmpty) return const [];

    final startIndex = players.indexWhere((p) => p.id == fromPlayerId);
    if (startIndex == -1) {
      throw ArgumentError.value(
        fromPlayerId,
        'fromPlayerId',
        'Player ID not found in players list.',
      );
    }

    final step = direction == TurnDirection.clockwise ? 1 : -1;
    final count = players.length;
    final result = <Player>[];

    for (var offset = 1; offset < count; offset++) {
      final idx = (startIndex + step * offset) % count;
      final normalizedIdx = idx < 0 ? idx + count : idx;
      final candidate = players[normalizedIdx];
      if (candidate.isActive && candidate.id != fromPlayerId) {
        result.add(candidate);
      }
    }

    return List<Player>.unmodifiable(result);
  }
}
