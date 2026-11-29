import '../../engine/uno_x_engine.dart';
import '../models/cpu_context.dart';
import 'threat_evaluator.dart';

/// Evaluates suit colour strength from the acting CPU's own hand and public
/// table context.
class ColourEvaluator {
  const ColourEvaluator._();

  /// Returns a utility score for each [CardColour] given [hand] and [context].
  static Map<CardColour, double> scoreColours({
    required List<UnoCard> hand,
    required CpuDecisionContext context,
    required ThreatAssessment threats,
  }) {
    final profile = context.profile;
    final scores = <CardColour, double>{};

    final nextThreatPlayer = threats.nextPlayer;
    final nextMisses = nextThreatPlayer != null
        ? ThreatEvaluator.publicColourMissesFor(
            playerId: nextThreatPlayer.id,
            history: context.recentPublicHistory,
          )
        : const <CardColour, int>{};

    // Last public colour played by an imminent-threat opponent.
    CardColour? threatPreferredColour;
    if (nextThreatPlayer != null && threats.nextPlayerThreat >= 0.65) {
      for (final record in context.recentPublicHistory.reversed) {
        if (record.playerId == nextThreatPlayer.id &&
            record.playedCard?.colour != null) {
          threatPreferredColour = record.playedCard!.colour;
          break;
        }
      }
    }

    for (final colour in CardColour.values) {
      final matchingCards = hand
          .where((c) => c.colour == colour)
          .toList(growable: false);
      var score = matchingCards.length * profile.colourConcentrationWeight;

      // Value action follow-ups and diverse types/numbers within the suit.
      var hasAction = false;
      final distinctNumbers = <int>{};
      for (final card in matchingCards) {
        if (card.type == CardType.drawTwo ||
            card.type == CardType.skipEveryone) {
          score += 1.6 * (profile.handFlexibilityWeight / 4.8);
          hasAction = true;
        } else if (card.type == CardType.skip ||
            card.type == CardType.reverse) {
          score += 1.0 * (profile.handFlexibilityWeight / 4.8);
          hasAction = true;
        } else if (card.number != null) {
          distinctNumbers.add(card.number!);
        }
      }

      if (hasAction && matchingCards.length >= 2) {
        score += 0.8 * (profile.handFlexibilityWeight / 4.8);
      }
      score +=
          distinctNumbers.length * 0.35 * (profile.handFlexibilityWeight / 4.8);

      // Hard/Medium public pressure signals (never reading hidden hands).
      if (profile.threatResponseWeight >= 4.0) {
        final missCount = nextMisses[colour] ?? 0;
        if (missCount > 0) {
          score += missCount * 1.4 * (profile.threatResponseWeight / 9.5);
        }
        if (threatPreferredColour == colour && matchingCards.isNotEmpty) {
          score -= 1.0 * (profile.threatResponseWeight / 9.5);
        }
      }

      scores[colour] = score;
    }

    return scores;
  }
}
