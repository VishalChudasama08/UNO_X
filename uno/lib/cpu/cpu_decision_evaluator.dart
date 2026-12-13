import '../engine/models/card_model.dart';
import '../engine/models/turn_state.dart';

/// Publicly visible opponent summary (no hidden opponent card identities).
class CpuOpponentSummary {
  const CpuOpponentSummary({
    required this.seatIndex,
    required this.cardCount,
    required this.active,
    this.isNextPlayer = false,
    this.isPreviousPlayer = false,
  });

  final int seatIndex;
  final int cardCount;
  final bool active;
  final bool isNextPlayer;
  final bool isPreviousPlayer;
}

/// Precomputed table & hand summary shared across all candidate plays in a single CPU turn.
class CpuTurnContext {
  CpuTurnContext._({
    required this.handLength,
    required this.minOpponentCards,
    required this.nextCards,
    required this.prevCards,
    required this.nextDanger,
    required this.globalDanger,
    required this.hasNonSpecialInHand,
    required this.colorCounts,
    required this.handIds,
  });

  factory CpuTurnContext.from({
    required List<CardModel> hand,
    required List<CpuOpponentSummary> opponents,
  }) {
    var minOpp = 7;
    var foundActive = false;
    int? nextCards;
    int? prevCards;

    for (final opp in opponents) {
      if (!opp.active) continue;
      if (!foundActive || opp.cardCount < minOpp) {
        minOpp = opp.cardCount;
        foundActive = true;
      }
      if (opp.isNextPlayer && nextCards == null) {
        nextCards = opp.cardCount;
      }
      if (opp.isPreviousPlayer && prevCards == null) {
        prevCards = opp.cardCount;
      }
    }

    final resolvedNext = nextCards ?? minOpp;
    final resolvedPrev = prevCards ?? minOpp;
    final colorCounts = List<int>.filled(CardColor.values.length, 0);
    final handIds = <int>{};
    var hasNonSpecial = false;

    for (final c in hand) {
      handIds.add(c.id);
      if (!c.type.isWildOrSpecial) {
        hasNonSpecial = true;
      }
      final color = c.color;
      if (color != null) {
        colorCounts[color.index]++;
      }
    }

    return CpuTurnContext._(
      handLength: hand.length,
      minOpponentCards: minOpp,
      nextCards: resolvedNext,
      prevCards: resolvedPrev,
      nextDanger: resolvedNext <= 2 ? (3 - resolvedNext) * 26.0 : 0.0,
      globalDanger: minOpp <= 2 ? (3 - minOpp) * 22.0 : 0.0,
      hasNonSpecialInHand: hasNonSpecial,
      colorCounts: colorCounts,
      handIds: handIds,
    );
  }

  final int handLength;
  final int minOpponentCards;
  final int nextCards;
  final int prevCards;
  final double nextDanger;
  final double globalDanger;
  final bool hasNonSpecialInHand;
  final List<int> colorCounts;
  final Set<int> handIds;
}

/// Evaluates legal UNO moves, wild color choices, targets, and charity gifts
/// using strictly visible table state and the CPU's own hand.
class CpuDecisionEvaluator {
  const CpuDecisionEvaluator._();

  /// Scores a legal candidate card from [playableCards] in CPU's [hand].
  static double scorePlayableCard({
    required CardModel card,
    required List<CardModel> hand,
    required MatchState match,
    required List<CpuOpponentSummary> opponents,
    required int activePlayerCount,
    required bool isFrozenColor,
  }) {
    final context = CpuTurnContext.from(hand: hand, opponents: opponents);
    return scorePlayableCardWithContext(
      card: card,
      hand: hand,
      context: context,
      activePlayerCount: activePlayerCount,
      isFrozenColor: isFrozenColor,
    );
  }

  /// Scores a candidate card reusing precomputed [context] across all legal plays.
  static double scorePlayableCardWithContext({
    required CardModel card,
    required List<CardModel> hand,
    required CpuTurnContext context,
    required int activePlayerCount,
    required bool isFrozenColor,
  }) {
    final remainingCount = context.handLength - 1;

    // Immediate winning card outranks everything.
    if (remainingCount == 0) {
      return 1000.0;
    }

    var score = 0.0;
    final minOpponentCards = context.minOpponentCards;
    final nextCards = context.nextCards;
    final prevCards = context.prevCards;
    final nextDanger = context.nextDanger;
    final globalDanger = context.globalDanger;

    // 1. Tactical action / special card timing.
    switch (card.type) {
      case CardType.number:
        // Shedding higher-point number cards early reduces opponent scoring risk.
        score += 12.0 + card.points * 1.6;
      case CardType.draw2:
        if (nextCards <= 2) {
          score += 60.0 + nextDanger;
        } else if (nextCards <= 4) {
          score += 24.0;
        } else {
          // Mildly conserve +2 vs high numbers unless dominant color.
          score += 10.0;
        }
      case CardType.skip:
        if (nextCards <= 2) {
          score += 54.0 + nextDanger;
        } else if (nextCards <= 4) {
          score += 20.0;
        } else {
          score += 8.0;
        }
      case CardType.reverse:
        if (activePlayerCount == 2) {
          // Acts like Skip in 2-player mode, giving CPU an immediate extra turn.
          score += nextCards <= 2 ? (58.0 + nextDanger) : 34.0;
        } else {
          if (nextCards <= 2 && prevCards > nextCards) {
            score += 46.0 + nextDanger;
          } else if (prevCards <= 2 && nextCards > prevCards) {
            score -= 26.0; // Avoid handing turn back to a 1-2 card opponent.
          } else {
            score += 12.0;
          }
        }
      case CardType.wild:
        if (minOpponentCards <= 2 && remainingCount <= 2) {
          score += 26.0;
        } else if (context.hasNonSpecialInHand) {
          // Conserve versatile Wilds when colored options exist.
          score -= 20.0;
        } else {
          score += 5.0;
        }
      case CardType.wilddraw4:
        if (nextCards <= 2) {
          score += 68.0 + nextDanger;
        } else if (minOpponentCards <= 2 && activePlayerCount == 2) {
          score += 68.0 + nextDanger;
        } else {
          // Strongly conserve +4 when no opponent threatens UNO.
          score -= 32.0;
        }
      case CardType.targeteddraw2:
      case CardType.eliminatedplayer:
        score += minOpponentCards <= 2 ? (60.0 + globalDanger) : 6.0;
      case CardType.devildeal:
      case CardType.frozencolor:
        score += minOpponentCards <= 2 ? (46.0 + globalDanger) : 14.0;
      case CardType.charity:
        // Nets -1 extra card (total -2 + 1 played) when shedding weak cards.
        score += context.handLength >= 3 ? 28.0 : 8.0;
      case CardType.truesight:
        score += minOpponentCards <= 3 ? 16.0 : -4.0;
      case CardType.oneforme:
        // Drawing 1 increases hand size; avoid unless no stronger option exists.
        score -= 36.0;
    }

    // 2. Hand color alignment (steer table toward CPU's strongest color).
    if (card.color != null && !isFrozenColor) {
      final totalColor = context.colorCounts[card.color!.index];
      final sameColorInRemaining =
          context.handIds.contains(card.id) ? totalColor - 1 : totalColor;
      score += sameColorInRemaining * 7.5;
    }

    // 3. Two-card lookahead: set up a strong final UNO card.
    if (remainingCount == 1) {
      for (final finalCard in hand) {
        if (finalCard.id == card.id) continue;
        if (finalCard.type.isWildOrSpecial) {
          score += 48.0;
        } else if (card.color != null && finalCard.color == card.color) {
          score += 42.0;
        } else if (card.numberValue != null &&
            finalCard.numberValue == card.numberValue) {
          score += 38.0;
        } else if (card.type.isColoredAction && finalCard.type == card.type) {
          score += 38.0;
        }
        break;
      }
    }

    return score;
  }

  /// Scores candidate [CardColor] based purely on remaining cards in CPU [hand].
  static double scoreColorChoice({
    required CardColor color,
    required List<CardModel> hand,
  }) {
    var count = 0;
    var points = 0;
    for (final card in hand) {
      if (card.color == color) {
        count++;
        points += card.points;
      }
    }
    return count * 25.0 + points * 0.4;
  }

  /// Scores an active opponent for Special-card targeting.
  static double scoreTargetOpponent({
    required CpuOpponentSummary opponent,
    bool prioritizeNextTurn = false,
  }) {
    if (!opponent.active) return -1000.0;
    var score = (20 - opponent.cardCount).clamp(0, 20) * 14.0;
    if (opponent.cardCount == 1) score += 25.0;
    // Break equal ties randomly unless an opponent is actually close to winning.
    if (prioritizeNextTurn &&
        opponent.isNextPlayer &&
        opponent.cardCount <= 3) {
      score += 12.0;
    }
    return score;
  }

  /// Scores a card from CPU's own hand to give away during `charity`.
  /// Higher score = better to give away (keeps Wilds and dominant-color cards).
  static double scoreCharityGiveaway({
    required CardModel card,
    required List<CardModel> hand,
  }) {
    if (card.type.isWildOrSpecial) {
      return -45.0; // Keep flexible wild/special cards to finish faster.
    }
    var score = card.points * 0.8;
    if (card.type.isColoredAction) {
      score -= 28.0; // Prefer keeping defensive skips/reverses/+2.
    }
    if (card.color != null) {
      var suitMatches = 0;
      for (final c in hand) {
        if (c.id != card.id && c.color == card.color) {
          suitMatches++;
        }
      }
      score -= suitMatches * 8.0; // Give away orphan off-color cards first.
    }
    return score;
  }
}
