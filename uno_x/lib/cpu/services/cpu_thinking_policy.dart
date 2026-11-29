import '../../engine/uno_x_engine.dart';
import '../models/cpu_difficulty.dart';
import '../models/thinking_delay.dart';

/// Pure policy computing presentation-facing thinking-delay suggestions for CPU
/// actions (`0.4s` – `1.8s` inclusive) without sleeping or depending on Flutter.
class CpuThinkingPolicy {
  const CpuThinkingPolicy();

  /// Produces a [ThinkingDelayRequest] tailored to [difficulty], [phase], and
  /// whether the choice is forced/single-option.
  ThinkingDelayRequest suggestDelay({
    required CpuDifficulty difficulty,
    required GamePhase phase,
    required int legalOptionCount,
    required bool isForced,
    required RandomSource randomSource,
  }) {
    final ThinkingDelayCategory category;
    final int minMs;
    final int maxMs;

    if (isForced || legalOptionCount <= 1) {
      category = ThinkingDelayCategory.quickForced;
      minMs = 400;
      maxMs = 750;
    } else if (phase == GamePhase.awaitingWildColour) {
      category = ThinkingDelayCategory.colourChoice;
      switch (difficulty) {
        case CpuDifficulty.easy:
          minMs = 550;
          maxMs = 1150;
        case CpuDifficulty.medium:
          minMs = 500;
          maxMs = 1050;
        case CpuDifficulty.hard:
          minMs = 480;
          maxMs = 1000;
      }
    } else if (phase == GamePhase.awaitingPlusTwoDecision ||
        phase == GamePhase.awaitingLastChancePlusTwoDecision) {
      category = ThinkingDelayCategory.tacticalPenalty;
      switch (difficulty) {
        case CpuDifficulty.easy:
          minMs = 700;
          maxMs = 1650;
        case CpuDifficulty.medium:
          minMs = 750;
          maxMs = 1750;
        case CpuDifficulty.hard:
          minMs = 700;
          maxMs = 1800;
      }
    } else {
      category = ThinkingDelayCategory.standardTurn;
      switch (difficulty) {
        case CpuDifficulty.easy:
          minMs = 550;
          maxMs = 1350;
        case CpuDifficulty.medium:
          minMs = 520;
          maxMs = 1250;
        case CpuDifficulty.hard:
          minMs = 480;
          maxMs = 1200;
      }
    }

    final span = maxMs - minMs;
    final sampledMs = minMs + (span > 0 ? randomSource.nextInt(span + 1) : 0);

    return ThinkingDelayRequest(
      category: category,
      minDelay: Duration(milliseconds: minMs),
      maxDelay: Duration(milliseconds: maxMs),
      suggestedDelay: Duration(milliseconds: sampledMs),
    );
  }
}
