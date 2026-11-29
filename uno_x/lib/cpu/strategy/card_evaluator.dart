import '../../engine/uno_x_engine.dart';
import '../models/cpu_context.dart';
import 'colour_evaluator.dart';
import 'threat_evaluator.dart';

/// Evaluates normal turn plays, voluntary draws, and Case A drawn-card choices.
class CardEvaluator {
  const CardEvaluator._();

  /// Scores a [PlayCardAction] or [PlayDrawnCardAction] for [card].
  static double scoreCardPlay({
    required UnoCard card,
    required CpuDecisionContext context,
    required ThreatAssessment threats,
    required bool hasNonWildPlayable,
    required bool hasOrdinaryNonPlusTwoPlayable,
  }) {
    final profile = context.profile;
    final remainingHand = context.ownHand
        .where((c) => c.id != card.id)
        .toList(growable: false);

    // 1. Immediate win takes overwhelming priority across profiles.
    if (remainingHand.isEmpty) {
      return 1000.0;
    }

    var score = 18.0; // Base reward for shedding a card.

    // 2. Reaching UNO (1 card left) + quality of the final card.
    if (remainingHand.length == 1) {
      score += 24.0 + profile.handFlexibilityWeight * 1.2;
      final lastCard = remainingHand.single;
      if (lastCard.type.isWild) {
        score += 10.0 * (profile.handFlexibilityWeight / 4.8 + 0.3);
      } else if (card.colour != null && lastCard.colour == card.colour) {
        score += 9.0 * (profile.handFlexibilityWeight / 4.8 + 0.3);
      } else if (lastCard.type == card.type && card.type.isColouredAction) {
        score += 7.0 * (profile.handFlexibilityWeight / 4.8 + 0.3);
      }
    }

    // 3. Remaining colour concentration & follow-up links.
    final colourScores = ColourEvaluator.scoreColours(
      hand: remainingHand,
      context: context,
      threats: threats,
    );
    if (card.colour != null) {
      final suitCount = remainingHand
          .where((c) => c.colour == card.colour)
          .length;
      score += suitCount * profile.colourConcentrationWeight * 0.75;

      final followUps = remainingHand.where(
        (c) =>
            c.type.isWild ||
            c.colour == card.colour ||
            (card.number != null && c.number == card.number) ||
            (card.type.isColouredAction && c.type == card.type),
      );
      score += followUps.length * profile.handFlexibilityWeight * 0.55;

      // Slight bonus if switching away from a colour where CPU has few cards
      // into a richer suit.
      if (card.colour != context.activeColour) {
        final oldSuitCount = remainingHand
            .where((c) => c.colour == context.activeColour)
            .length;
        score +=
            (suitCount - oldSuitCount) *
            profile.colourConcentrationWeight *
            0.35;
      }
    } else {
      // Wild / Wild +4: reward having a strong best colour to pick next.
      final bestColourScore = colourScores.values.reduce(
        (a, b) => a > b ? a : b,
      );
      score += bestColourScore * 0.35;
    }

    // 4. Card-specific tactical evaluation.
    switch (card.type) {
      case CardType.number:
        // Prefer playing isolated numbers first and keeping cards that bridge
        // into another suit via shared number.
        final bridgeCount = remainingHand
            .where((c) => c.number == card.number && c.colour != card.colour)
            .length;
        score -= bridgeCount * profile.handFlexibilityWeight * 0.45;

      case CardType.wild:
        if (hasNonWildPlayable) {
          // Preserve Wilds in early/mid game, but relax preservation in the
          // late game (<= 3 cards) when closing out or switching suits matters.
          final lateScale = remainingHand.length <= 2 ? 0.45 : 1.0;
          score -= profile.wildPreservationPenalty * lateScale;
        }
        // If current active colour is absent from remaining hand, switching
        // with Wild gains moderate value.
        final currentColourInRemaining = remainingHand
            .where((c) => c.colour == context.activeColour)
            .length;
        if (currentColourInRemaining == 0) {
          score += 2.5 * (profile.handFlexibilityWeight / 4.8 + 0.2);
        }

      case CardType.wildDrawFour:
        final nextThreat = threats.nextPlayerThreat;
        if (nextThreat >= 0.30) {
          score += profile.threatResponseWeight * 3.8 * nextThreat;
        } else if (threats.activeCount == 2) {
          // In 2-player, +4 always grants tempo +4 cards to the opponent.
          score += 5.0 * (profile.threatResponseWeight / 9.5);
        } else if (hasNonWildPlayable && remainingHand.length > 2) {
          score -= profile.wildPreservationPenalty * 0.45;
        }

      case CardType.skip:
        final nextThreat = threats.nextPlayerThreat;
        if (threats.activeCount == 2) {
          // 2-player Skip always grants an immediate extra turn.
          score +=
              profile.threatResponseWeight * 2.4 * nextThreat +
              6.0 +
              _extraTurnComboBonus(
                remainingHand: remainingHand,
                newTop: card,
                newActiveColour: card.colour!,
                weight: profile.handFlexibilityWeight,
              );
        } else {
          if (nextThreat > 0) {
            score += profile.threatResponseWeight * 3.2 * nextThreat;
          } else if (hasOrdinaryNonPlusTwoPlayable) {
            score -= profile.actionTimingWeight * 0.55;
          }
        }

      case CardType.reverse:
        if (threats.activeCount == 2) {
          final nextThreat = threats.nextPlayerThreat;
          score +=
              profile.threatResponseWeight * 2.4 * nextThreat +
              6.0 +
              _extraTurnComboBonus(
                remainingHand: remainingHand,
                newTop: card,
                newActiveColour: card.colour!,
                weight: profile.handFlexibilityWeight,
              );
        } else {
          final nextT = threats.nextPlayerThreat;
          final prevT = threats.previousPlayerThreat;
          if (nextT > prevT) {
            score += profile.threatResponseWeight * 2.8 * (nextT - prevT);
          } else if (prevT > nextT) {
            score -= profile.threatResponseWeight * 3.5 * (prevT - nextT);
          } else if (hasOrdinaryNonPlusTwoPlayable) {
            score -= profile.actionTimingWeight * 0.45;
          }
        }

      case CardType.skipEveryone:
        final combo = _extraTurnComboBonus(
          remainingHand: remainingHand,
          newTop: card,
          newActiveColour: card.colour!,
          weight: profile.handFlexibilityWeight,
        );
        final threatDisruption = threats.activeOpponents.fold<double>(
          0.0,
          (sum, opp) => sum + ThreatAssessment.threatFor(opp),
        );
        score += threatDisruption * profile.threatResponseWeight * 1.5;
        if (combo > 0) {
          score += combo + profile.actionTimingWeight * 1.2;
        } else if (threatDisruption == 0 && hasOrdinaryNonPlusTwoPlayable) {
          // Avoid wasting Skip Everyone when no follow-up exists and no threat.
          score -= profile.actionTimingWeight * 1.6;
        }

      case CardType.drawTwo:
        final nextThreat = threats.nextPlayerThreat;
        if (nextThreat > 0) {
          score += profile.threatResponseWeight * 3.1 * nextThreat;
        } else if (threats.activeCount == 2) {
          score += 3.0 * (profile.threatResponseWeight / 9.5);
        } else if (hasOrdinaryNonPlusTwoPlayable) {
          score -= profile.plusTwoPreservationPenalty * 0.65;
        }
    }

    return score;
  }

  /// Scores a voluntary [DrawCardAction] during [GamePhase.awaitingPlayerAction]
  /// when playable cards exist (Case B).
  static double scoreVoluntaryDraw({
    required CpuDecisionContext context,
    required ThreatAssessment threats,
    required bool hasPlayableCard,
  }) {
    if (!hasPlayableCard) {
      return 100.0; // Only legal turn option.
    }

    final profile = context.profile;
    final handSize = context.ownHand.length;

    // Never draw voluntarily when at 1 or 2 cards.
    if (handSize <= 2) {
      return -500.0;
    }

    // Hard never sacrifices a turn voluntarily when a legal play exists.
    if (profile.voluntaryDrawChance <= 0.0) {
      return -80.0;
    }

    // Medium: only weakly considers drawing if holding >= 6 cards, no threat,
    // and only Wilds are playable (rarely triggered unless noise aligns).
    if (profile.difficulty.name == 'medium') {
      final onlyWildPlayable = context.legalActions
          .whereType<PlayCardAction>()
          .every((a) {
            final card = context.ownHand.firstWhere((c) => c.id == a.cardId);
            return card.type.isWild;
          });
      if (onlyWildPlayable &&
          handSize >= 6 &&
          threats.minOpponentCardCount >= 4) {
        return -4.0;
      }
      return -50.0;
    }

    // Easy: voluntaryDrawChance is handled directly as a probabilistic gate in
    // CpuStrategyEngine, with low baseline score here.
    return -12.0;
  }

  static double _extraTurnComboBonus({
    required List<UnoCard> remainingHand,
    required UnoCard newTop,
    required CardColour newActiveColour,
    required double weight,
  }) {
    final followUps = remainingHand.where(
      (c) => CardMatcher.isNormallyPlayable(
        candidate: c,
        topDiscard: newTop,
        activeColour: newActiveColour,
      ),
    );
    if (followUps.isEmpty) return 0.0;
    if (remainingHand.length == 1) {
      // Guaranteed 2-turn finish!
      return 90.0;
    }
    return 10.0 + followUps.length * (1.8 + weight * 0.6);
  }
}
