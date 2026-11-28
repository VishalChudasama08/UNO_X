import '../models/player.dart';
import 'random_source.dart';

/// Strategy interface for choosing which player takes the first turn.
///
/// UNRESOLVED RULE: The exact first-player selection policy has not been
/// finalized by the user. This interface isolates that decision so it can be
/// replaced in a single place once finalized.
abstract interface class FirstPlayerPolicy {
  /// Returns the ID of the player who should take turn 1.
  String selectFirstPlayerId({
    required List<Player> players,
    required RandomSource randomSource,
  });
}

/// PROVISIONAL default policy: selects the first seat (`players.first.id`).
///
/// Marked provisional because the user has not finalized first-player
/// selection rules.
final class ProvisionalFirstPlayerPolicy implements FirstPlayerPolicy {
  const ProvisionalFirstPlayerPolicy();

  @override
  String selectFirstPlayerId({
    required List<Player> players,
    required RandomSource randomSource,
  }) {
    if (players.isEmpty) {
      throw ArgumentError('Cannot select first player from an empty list.');
    }
    return players.first.id;
  }
}

/// Alternative policy selecting a uniformly random player using [RandomSource].
final class RandomFirstPlayerPolicy implements FirstPlayerPolicy {
  const RandomFirstPlayerPolicy();

  @override
  String selectFirstPlayerId({
    required List<Player> players,
    required RandomSource randomSource,
  }) {
    if (players.isEmpty) {
      throw ArgumentError('Cannot select first player from an empty list.');
    }
    return players[randomSource.nextInt(players.length)].id;
  }
}

/// Fixed-seat policy useful in deterministic unit tests.
final class FixedFirstPlayerPolicy implements FirstPlayerPolicy {
  const FixedFirstPlayerPolicy(this.playerId);

  final String playerId;

  @override
  String selectFirstPlayerId({
    required List<Player> players,
    required RandomSource randomSource,
  }) {
    final exists = players.any((p) => p.id == playerId);
    if (!exists) {
      throw ArgumentError.value(
        playerId,
        'playerId',
        'Configured first player does not exist in match players.',
      );
    }
    return playerId;
  }
}
