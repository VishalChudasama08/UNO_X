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
      recycleDiscardIntoDraw();
      if (drawPile.isNotEmpty) {
        onReshuffled?.call();
      }
    }
    if (drawPile.isEmpty) {
      return null;
    }
    return drawPile.removeAt(0);
  }

  /// Moves all discard cards except the top 2 back to `drawPile` and shuffles.
  void recycleDiscardIntoDraw() {
    if (discardPile.length <= 2) {
      return;
    }
    final recycleCount = discardPile.length - 2;
    for (var i = 0; i < recycleCount; i++) {
      drawPile.add(discardPile.removeAt(0));
    }
    drawPile.shuffle(_random);
  }
}
