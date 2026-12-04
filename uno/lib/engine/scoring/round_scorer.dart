import '../models/player_state.dart';

/// Calculates round points and checks match completion (`toggleRoundScore`, `game.js:3067-3203`).
class RoundScorer {
  const RoundScorer._();

  /// Sums remaining hand points across all players (including eliminated opponents, matching `game.js:3078-3103`).
  static int calculateRoundPoints(List<PlayerState> players) {
    var total = 0;
    for (final player in players) {
      total += player.handPoints;
    }
    return total;
  }

  /// Applies round points to [winnerIndex] and returns whether [goalPoints] was reached.
  static RoundScoreResult applyRoundWin({
    required List<PlayerState> players,
    required int winnerIndex,
    required int goalPoints,
  }) {
    final pointsEarned = calculateRoundPoints(players);
    players[winnerIndex].score += pointsEarned;
    final matchEnded = players[winnerIndex].score >= goalPoints;
    return RoundScoreResult(
      winnerIndex: winnerIndex,
      pointsEarned: pointsEarned,
      newWinnerTotal: players[winnerIndex].score,
      matchEnded: matchEnded,
    );
  }
}

class RoundScoreResult {
  const RoundScoreResult({
    required this.winnerIndex,
    required this.pointsEarned,
    required this.newWinnerTotal,
    required this.matchEnded,
  });

  final int winnerIndex;
  final int pointsEarned;
  final int newWinnerTotal;
  final bool matchEnded;

  Map<String, dynamic> toJson() => {
        'winnerIndex': winnerIndex,
        'pointsEarned': pointsEarned,
        'newWinnerTotal': newWinnerTotal,
        'matchEnded': matchEnded,
      };

  static RoundScoreResult fromJson(Map<String, dynamic> json) =>
      RoundScoreResult(
        winnerIndex: (json['winnerIndex'] as num).toInt(),
        pointsEarned: (json['pointsEarned'] as num).toInt(),
        newWinnerTotal: (json['newWinnerTotal'] as num).toInt(),
        matchEnded: json['matchEnded'] as bool,
      );
}
