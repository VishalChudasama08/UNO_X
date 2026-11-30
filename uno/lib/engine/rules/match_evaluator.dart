import '../models/card_model.dart';
import '../models/turn_state.dart';

/// Evaluates card legality identically to `checkMatchCard` / `checkPossibleCard` in `game.js:2565-2596`.
class MatchEvaluator {
  const MatchEvaluator._();

  static bool isCardPlayable(CardModel card, MatchState match) {
    if (card.type.isSpecialWild) return true;
    if (card.type.isClassicWild) return true;
    if (card.type.isColoredAction &&
        (card.color == match.color || card.type == match.type)) {
      return true;
    }
    if (card.color != null && card.color == match.color) {
      return true;
    }
    if (card.type == CardType.number &&
        match.type == CardType.number &&
        match.numberValue != null &&
        card.numberValue == match.numberValue) {
      return true;
    }
    return false;
  }

  static List<CardModel> playableCards(
    List<CardModel> hand,
    MatchState match,
  ) {
    return [
      for (final card in hand)
        if (isCardPlayable(card, match)) card,
    ];
  }
}
