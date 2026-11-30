import '../models/player_state.dart';

/// Resolves player turn order identically to `findNextPlayer` (`game.js:2852-2861`).
class TurnOrderResolver {
  const TurnOrderResolver._();

  static int findNextPlayer({
    required int currentPlayer,
    required int playerCount,
    required bool isReversed,
  }) {
    var next = isReversed ? currentPlayer - 1 : currentPlayer + 1;
    if (next >= playerCount) {
      next = 0;
    } else if (next < 0) {
      next = playerCount - 1;
    }
    return next;
  }

  static int findNextActivePlayer({
    required int currentPlayer,
    required List<PlayerState> players,
    required bool isReversed,
  }) {
    var candidate = currentPlayer;
    for (var i = 0; i < players.length; i++) {
      candidate = findNextPlayer(
        currentPlayer: candidate,
        playerCount: players.length,
        isReversed: isReversed,
      );
      if (players[candidate].active) {
        return candidate;
      }
    }
    return currentPlayer;
  }
}
