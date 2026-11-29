import '../../engine/uno_x_engine.dart';
import '../models/cpu_assignment.dart';
import '../models/cpu_difficulty.dart';

/// Resolves [CpuMatchAssignments] for all CPU players in a [GameConfig]
/// according to a [CpuAssignmentMode].
///
/// Random assignment modes evaluate each CPU independently using the injected
/// [RandomSource], never enforcing quotas or group balancing.
class CpuDifficultyAssigner {
  const CpuDifficultyAssigner._();

  /// Assigns a [CpuDifficulty] to every `PlayerKind.cpu` player in [config].
  static CpuMatchAssignments assign({
    required GameConfig config,
    required CpuAssignmentMode mode,
    RandomSource? randomSource,
  }) {
    final rng = randomSource ?? SystemRandomSource();
    final cpuPlayers = config.players
        .where((p) => p.kind == PlayerKind.cpu)
        .toList(growable: false);

    if (cpuPlayers.isEmpty) {
      throw ArgumentError('GameConfig must contain at least one CPU player.');
    }

    final resolved = <String, CpuDifficulty>{};

    switch (mode) {
      case ManualCpuAssignment(:final difficultiesByCpuId):
        for (final cpu in cpuPlayers) {
          final difficulty = difficultiesByCpuId[cpu.id];
          if (difficulty == null) {
            throw ArgumentError(
              'ManualCpuAssignment is missing difficulty for CPU "${cpu.id}".',
            );
          }
          resolved[cpu.id] = difficulty;
        }

      case BalancedRandomCpuAssignment():
        for (final cpu in cpuPlayers) {
          resolved[cpu.id] =
              CpuDifficulty.values[rng.nextInt(CpuDifficulty.values.length)];
        }

      case CustomDistributionCpuAssignment(:final distribution):
        for (final cpu in cpuPlayers) {
          resolved[cpu.id] = sampleFromDistribution(
            distribution: distribution,
            randomSource: rng,
          );
        }
    }

    return CpuMatchAssignments(difficultiesByCpuId: resolved, mode: mode);
  }

  /// Independently samples one [CpuDifficulty] from [distribution] using [randomSource].
  static CpuDifficulty sampleFromDistribution({
    required CpuProbabilityDistribution distribution,
    required RandomSource randomSource,
  }) {
    // High-resolution integer roll in [0.0, 100.0) for deterministic boundary
    // behaviour with SeededRandomSource.
    const scale = 1000000;
    final roll = (randomSource.nextInt(scale) / scale) * 100.0;

    if (distribution.easyPercent > 0 && roll < distribution.easyPercent) {
      return CpuDifficulty.easy;
    }
    final mediumCutoff = distribution.easyPercent + distribution.mediumPercent;
    if (distribution.mediumPercent > 0 && roll < mediumCutoff) {
      return CpuDifficulty.medium;
    }
    if (distribution.hardPercent > 0) {
      return CpuDifficulty.hard;
    }
    // Floating-point edge guard when hardPercent == 0.
    if (distribution.mediumPercent > 0) {
      return CpuDifficulty.medium;
    }
    return CpuDifficulty.easy;
  }
}
