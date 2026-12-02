import 'dart:math';

import '../engine/models/card_model.dart';
import '../engine/models/player_state.dart';

/// CPU AI matching `tryAIMove`, `toggleColors`, `toggleTargetPlayers`, and `autoGiveCardToPlayer` in `game.js`.
class CpuAi {
  CpuAi({Random? random}) : _random = random ?? Random();

  final Random _random;

  /// Picks a uniformly random legal card (`tryAIMove`, `game.js:2416-2417`).
  CardModel pickCard(List<CardModel> playableCards) {
    final pool = List<CardModel>.from(playableCards)..shuffle(_random);
    return pool.first;
  }

  /// Picks a color from colored cards in CPU's hand, falling back to any color (`toggleColors`, `game.js:1635-1649`).
  CardColor pickColor(List<CardModel> hand) {
    final possibleColors = <CardColor>[
      for (final card in hand)
        if (card.color != null) card.color!,
    ];
    if (possibleColors.isNotEmpty) {
      possibleColors.shuffle(_random);
      return possibleColors.first;
    }
    return CardColor.values[_random.nextInt(CardColor.values.length)];
  }

  /// Targets the active opponent with the fewest cards (`toggleTargetPlayers`, `game.js:1939-1947`).
  int pickTargetOpponent({
    required int currentPlayer,
    required List<PlayerState> players,
  }) {
    final candidates = <PlayerState>[
      for (final p in players)
        if (p.index != currentPlayer && p.active) p,
    ];
    candidates.shuffle(_random);
    candidates.sort((a, b) => a.hand.length.compareTo(b.hand.length));
    return candidates.first.index;
  }

  /// Decides whether the CPU calls "UNO" before ending a 1-card turn so
  /// missed-UNO 2-card penalties apply to CPU as well as the human player.
  bool shouldCallUno({double callProbability = 0.8}) =>
      _random.nextDouble() < callProbability;

  /// Picks a random card from CPU's hand for `charity` (`autoGiveCardToPlayer`, `game.js:1813-1815`).
  CardModel pickCharityCard(List<CardModel> hand) {
    final pool = List<CardModel>.from(hand)..shuffle(_random);
    return pool.first;
  }
}
