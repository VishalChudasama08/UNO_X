import '../models/card_type.dart';
import '../models/player.dart';
import '../models/uno_card.dart';

/// Classic mode card point values and round scoring verified from Candidate A:
/// - Numbers `0`–`9`: face value (`0`–`9` pts)
/// - Coloured actions (`skip`, `reverse`, `drawTwo`): `20` pts
/// - Wilds (`wild`, `wildDrawFour`): `50` pts
class ClassicScoring {
  const ClassicScoring._();

  static int cardPoints(UnoCard card) {
    return switch (card.type) {
      CardType.number => card.number ?? 0,
      CardType.skip || CardType.reverse || CardType.drawTwo => 20,
      CardType.wild || CardType.wildDrawFour => 50,
      CardType.skipEveryone => 50,
    };
  }

  static int handPoints(List<UnoCard> hand) {
    var total = 0;
    for (final card in hand) {
      total += cardPoints(card);
    }
    return total;
  }

  static Map<String, int> remainingHandPointsByPlayer(List<Player> players) {
    return {for (final p in players) p.id: handPoints(p.hand)};
  }

  static int roundPointsAwarded({
    required List<Player> players,
    required String roundWinnerId,
  }) {
    var total = 0;
    for (final p in players) {
      if (p.id != roundWinnerId) {
        total += handPoints(p.hand);
      }
    }
    return total;
  }

  /// Sorts player IDs descending by cumulative score for match rankings.
  /// Tie-breaks by placing [roundWinnerId] first, then seat order.
  static List<String> rankedPlayerIds({
    required List<Player> players,
    required Map<String, int> cumulativeScores,
    String? roundWinnerId,
  }) {
    final seatOrder = <String, int>{
      for (var i = 0; i < players.length; i++) players[i].id: i,
    };
    final ids = players.map((p) => p.id).toList();
    ids.sort((a, b) {
      final scoreDiff = (cumulativeScores[b] ?? 0) - (cumulativeScores[a] ?? 0);
      if (scoreDiff != 0) return scoreDiff;
      if (a == roundWinnerId && b != roundWinnerId) return -1;
      if (b == roundWinnerId && a != roundWinnerId) return 1;
      return (seatOrder[a] ?? 0) - (seatOrder[b] ?? 0);
    });
    return List<String>.unmodifiable(ids);
  }
}
