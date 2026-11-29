import 'cpu_difficulty.dart';

/// Explicit, inspectable parameter profile governing how a [CpuDifficulty]
/// evaluates legal options.
class CpuStrategyProfile {
  const CpuStrategyProfile({
    required this.difficulty,
    required this.scoreNoiseMagnitude,
    required this.randomLegalPlayChance,
    required this.voluntaryDrawChance,
    required this.colourConcentrationWeight,
    required this.wildPreservationPenalty,
    required this.plusTwoPreservationPenalty,
    required this.threatResponseWeight,
    required this.actionTimingWeight,
    required this.handFlexibilityWeight,
    required this.plusTwoStackAggression,
    required this.lastChanceDrawTendency,
    required this.drawnPlayablePlayRate,
    required this.keepDrawnPlusTwoBias,
  });

  /// Returns the default tuned [CpuStrategyProfile] for [difficulty].
  factory CpuStrategyProfile.forDifficulty(CpuDifficulty difficulty) {
    return switch (difficulty) {
      CpuDifficulty.easy => easy,
      CpuDifficulty.medium => medium,
      CpuDifficulty.hard => hard,
    };
  }

  /// Casual opponent: frequent random legal picks, high score noise,
  /// imperfect colour/action choices, occasional voluntary draws and keeps.
  static const CpuStrategyProfile easy = CpuStrategyProfile(
    difficulty: CpuDifficulty.easy,
    scoreNoiseMagnitude: 16.0,
    randomLegalPlayChance: 0.45,
    voluntaryDrawChance: 0.12,
    colourConcentrationWeight: 1.0,
    wildPreservationPenalty: 0.5,
    plusTwoPreservationPenalty: 0.0,
    threatResponseWeight: 1.0,
    actionTimingWeight: 0.0,
    handFlexibilityWeight: 0.2,
    plusTwoStackAggression: 0.45,
    lastChanceDrawTendency: 0.40,
    drawnPlayablePlayRate: 0.72,
    keepDrawnPlusTwoBias: 4.5,
  );

  /// Balanced default opponent: sound colour concentration, moderate threat
  /// response, preserves Wilds/actions when sensible, minor human-like noise.
  static const CpuStrategyProfile medium = CpuStrategyProfile(
    difficulty: CpuDifficulty.medium,
    scoreNoiseMagnitude: 3.2,
    randomLegalPlayChance: 0.0,
    voluntaryDrawChance: 0.03,
    colourConcentrationWeight: 3.5,
    wildPreservationPenalty: 5.0,
    plusTwoPreservationPenalty: 2.5,
    threatResponseWeight: 4.5,
    actionTimingWeight: 2.8,
    handFlexibilityWeight: 2.4,
    plusTwoStackAggression: 0.80,
    lastChanceDrawTendency: 0.35,
    drawnPlayablePlayRate: 0.94,
    keepDrawnPlusTwoBias: 1.5,
  );

  /// Tactical opponent: strong hand flexibility, threat disruption, endgame
  /// combo awareness, disciplined Wild/+2 preservation, deterministic core.
  static const CpuStrategyProfile hard = CpuStrategyProfile(
    difficulty: CpuDifficulty.hard,
    scoreNoiseMagnitude: 0.35,
    randomLegalPlayChance: 0.0,
    voluntaryDrawChance: 0.0,
    colourConcentrationWeight: 6.5,
    wildPreservationPenalty: 6.5,
    plusTwoPreservationPenalty: 3.8,
    threatResponseWeight: 10.0,
    actionTimingWeight: 5.5,
    handFlexibilityWeight: 5.2,
    plusTwoStackAggression: 0.98,
    lastChanceDrawTendency: 0.22,
    drawnPlayablePlayRate: 1.0,
    keepDrawnPlusTwoBias: 0.0,
  );

  final CpuDifficulty difficulty;

  /// Maximum symmetric random perturbation (`[-mag, +mag]`) added to candidate
  /// utility scores.
  final double scoreNoiseMagnitude;

  /// Probability that an Easy CPU picks uniformly among legal play cards rather
  /// than maximizing strategic utility (never bypasses winning plays at 1 card).
  final double randomLegalPlayChance;

  /// Baseline probability/tendency to draw voluntarily when holding playable
  /// cards (further gated by hand-size and threat heuristics).
  final double voluntaryDrawChance;

  /// Weight on matching/preserving the CPU's most concentrated suit colour.
  final double colourConcentrationWeight;

  /// Score penalty applied when spending a Wild / Wild +4 early despite holding
  /// playable coloured cards.
  final double wildPreservationPenalty;

  /// Score penalty applied when spending a +2 without immediate threat while
  /// ordinary coloured plays exist.
  final double plusTwoPreservationPenalty;

  /// Multiplier for tactical responses against opponents holding 1–2 cards.
  final double threatResponseWeight;

  /// Weight on timing Reverse and Skip Everyone effectively rather than wasting
  /// them on low-impact states.
  final double actionTimingWeight;

  /// Weight on keeping diverse playable follow-up links in remaining hand.
  final double handFlexibilityWeight;

  /// Willingness factor (`0.0`–`1.0`) for stacking held +2 cards.
  final double plusTwoStackAggression;

  /// Baseline inclination toward Last-Chance Draw when facing a +2 challenge.
  final double lastChanceDrawTendency;

  /// Probability/preference to play a playable card drawn in Case A.
  final double drawnPlayablePlayRate;

  /// Extra bias toward keeping a Last-Chance-drawn +2 on low penalties (`+2`)
  /// when hand size is large and no other +2 is held.
  final double keepDrawnPlusTwoBias;
}
