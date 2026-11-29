import '../../engine/uno_x_engine.dart';
import '../models/cpu_context.dart';
import 'threat_evaluator.dart';

/// Evaluates all branches of UNO X's custom +2 stacking and Last-Chance Draw
/// rules using only legal actions and public threat context.
class PlusTwoEvaluator {
  const PlusTwoEvaluator._();

  /// Scores [PlayHeldPlusTwoAction], [AcceptPlusTwoPenaltyAction], and
  /// [LastChanceDrawAction] during [GamePhase.awaitingPlusTwoDecision].
  static Map<GameAction, double> scoreChallengeActions({
    required CpuDecisionContext context,
    required ThreatAssessment threats,
  }) {
    final profile = context.profile;
    final penalty = context.pendingPlusTwoPenalty;
    final hand = context.ownHand;
    final heldPlusTwos = hand
        .where((c) => c.type == CardType.drawTwo)
        .toList(growable: false);
    final nextThreat = threats.nextPlayerThreat;
    final scores = <GameAction, double>{};

    for (final action in context.legalActions) {
      switch (action) {
        case PlayHeldPlusTwoAction(:final cardId):
          final card = hand.firstWhere((c) => c.id == cardId);
          final remaining = hand.where((c) => c.id != cardId).toList();
          if (remaining.isEmpty) {
            scores[action] = 1000.0;
          } else {
            final matchingRemain = remaining
                .where((c) => c.colour == card.colour)
                .length;
            var s = (penalty * 5.0 + 12.0) * profile.plusTwoStackAggression;
            s += nextThreat * profile.threatResponseWeight * 2.5;
            s += matchingRemain * profile.colourConcentrationWeight * 0.7;
            if (remaining.length == 1) {
              s += 22.0;
            }
            scores[action] = s;
          }

        case AcceptPlusTwoPenaltyAction():
          var s = -(penalty * 4.5);
          // On a small +2 penalty with a large hand and no held +2, accepting
          // cleanly avoids the ~93% chance of adding an extra card on Last Chance.
          if (penalty == 2 && heldPlusTwos.isEmpty && hand.length >= 6) {
            s += 3.5;
          }
          scores[action] = s;

        case LastChanceDrawAction():
          if (heldPlusTwos.isNotEmpty) {
            // Holding a +2 already gives a guaranteed stack; Last Chance risks
            // drawing a non-+2 and eating 1 + penalty.
            scores[action] = -24.0 + profile.lastChanceDrawTendency * 8.0;
          } else {
            // Compare EV: ~6.9% chance of drawing +2 vs ~93.1% chance of
            // drawing (1 + penalty). Becomes attractive on large penalties or
            // high threat when desperate.
            final extraCardRisk = (4.0 - penalty * 0.75).clamp(-3.0, 4.0);
            var s = -(penalty * 4.5) - extraCardRisk;
            s += nextThreat * profile.threatResponseWeight * 1.4;
            s += profile.lastChanceDrawTendency * 4.0;
            scores[action] = s;
          }

        default:
          break;
      }
    }

    return scores;
  }

  /// Scores [PlayLastChancePlusTwoAction] vs
  /// [KeepLastChancePlusTwoAndAcceptAction] during
  /// [GamePhase.awaitingLastChancePlusTwoDecision].
  static Map<GameAction, double> scoreLastChanceDecision({
    required CpuDecisionContext context,
    required ThreatAssessment threats,
  }) {
    final profile = context.profile;
    final penalty = context.pendingPlusTwoPenalty;
    final hand = context.ownHand;
    final drawnCard = context.snapshot.pendingLastChanceCard;
    final heldPlusTwoCount = hand
        .where((c) => c.type == CardType.drawTwo)
        .length;
    final nextThreat = threats.nextPlayerThreat;

    final scores = <GameAction, double>{};

    for (final action in context.legalActions) {
      switch (action) {
        case PlayLastChancePlusTwoAction():
          var s = penalty * 5.5 + 18.0;
          s += nextThreat * profile.threatResponseWeight * 2.2;
          if (drawnCard?.colour != null) {
            final matching = hand
                .where((c) => c.colour == drawnCard!.colour)
                .length;
            s += matching * profile.colourConcentrationWeight * 0.5;
          }
          scores[action] = s;

        case KeepLastChancePlusTwoAndAcceptAction():
          // Keeping a drawn +2 only makes strategic sense when the current
          // penalty is very small (+2), the CPU has a large hand with 0 +2s,
          // and no opponent is close to winning.
          var keepUtility = 0.0;
          if (penalty == 2 &&
              heldPlusTwoCount == 0 &&
              hand.length >= 8 &&
              threats.minOpponentCardCount >= 5) {
            keepUtility += 10.0;
          }
          if (drawnCard?.colour != null &&
              hand.any((c) => c.colour == drawnCard!.colour)) {
            keepUtility += 2.0;
          }
          keepUtility += profile.keepDrawnPlusTwoBias * 4.5;
          scores[action] = -(penalty * 4.5) + keepUtility;

        default:
          break;
      }
    }

    return scores;
  }
}
