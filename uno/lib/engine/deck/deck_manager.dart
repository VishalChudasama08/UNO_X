import 'dart:math';

import '../../core/configuration/game_config.dart';
import '../models/card_model.dart';

/// Manages draw and discard piles, including `uno_vertical` reshuffle logic.
class DeckManager {
  DeckManager({Random? random}) : _random = random ?? Random();

  final Random _random;
  final List<CardModel> drawPile = <CardModel>[];
  final List<CardModel> discardPile = <CardModel>[];

  CardModel? get topDrawCard => drawPile.isEmpty ? null : drawPile.first;
  CardModel? get topDiscardCard =>
      discardPile.isEmpty ? null : discardPile.last;

  /// Builds and shuffles a fresh round deck (`108` Classic or `115` Special).
  List<CardModel> buildShuffledDeck(GameMode mode) {
    final cards = CardModel.buildStandardDeck(mode);
    cards.shuffle(_random);
    return cards;
  }

  /// Draws the next card from `drawPile`, recycling `discardPile` if `drawPile.length <= 1`
  /// to match `showDrawCard()` (`game.js:2099-2140`).
  CardModel? takeNextDrawCard({void Function()? onReshuffled}) {
    if (drawPile.length <= 1) {
      final beforeCount = drawPile.length;
      recycleDiscardIntoDraw();
      if (drawPile.length > beforeCount) {
        onReshuffled?.call();
      }
    }
    if (drawPile.isEmpty) {
      return null;
    }
    return drawPile.removeAt(0);
  }

  /// Inserts [card] back into a random position inside `drawPile` (e.g., when
  /// an excluded starter card like Wild Draw 4 is drawn as opening discard).
  void returnCardToDrawPile(CardModel card) {
    final insertIdx = drawPile.isEmpty ? 0 : _random.nextInt(drawPile.length + 1);
    drawPile.insert(insertIdx, card);
  }

  /// Moves discard cards back to `drawPile` and shuffles.
  /// Preserves the top 2 discard cards when available (matching `uno_vertical`),
  /// and falls back to preserving only the top 1 active card when `drawPile`
  /// hits 0 so no final drawable card remains trapped.
  void recycleDiscardIntoDraw() {
    final keepTop = drawPile.isEmpty ? 1 : 2;
    if (discardPile.length <= keepTop) {
      return;
    }
    final recycleCount = discardPile.length - keepTop;
    for (var i = 0; i < recycleCount; i++) {
      drawPile.add(discardPile.removeAt(0));
    }
    drawPile.shuffle(_random);
  }
}
