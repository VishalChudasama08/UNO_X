import 'cpu_difficulty.dart';

/// Validated percentage distribution over [CpuDifficulty] tiers.
///
/// Percentages must be finite, non-negative (`>= 0`), at most `100`, and sum
/// to `100.0` within [sumTolerance]. Percentages are never silently altered or
/// normalized.
class CpuProbabilityDistribution {
  CpuProbabilityDistribution({
    required this.easyPercent,
    required this.mediumPercent,
    required this.hardPercent,
  }) {
    for (final entry in {
      'easyPercent': easyPercent,
      'mediumPercent': mediumPercent,
      'hardPercent': hardPercent,
    }.entries) {
      final value = entry.value;
      if (!value.isFinite || value < 0.0 || value > 100.0) {
        throw ArgumentError.value(
          value,
          entry.key,
          'Difficulty percentage must be finite and between 0 and 100.',
        );
      }
    }

    final total = easyPercent + mediumPercent + hardPercent;
    if ((total - 100.0).abs() > sumTolerance) {
      throw ArgumentError(
        'Difficulty percentages must sum to 100.0 (tolerance ±$sumTolerance), '
        'received $total ($easyPercent + $mediumPercent + $hardPercent).',
      );
    }
  }

  /// Balanced ~33.33% / 33.33% / 33.34% preset.
  static final CpuProbabilityDistribution balanced = CpuProbabilityDistribution(
    easyPercent: 100.0 / 3.0,
    mediumPercent: 100.0 / 3.0,
    hardPercent: 100.0 - (200.0 / 3.0),
  );

  static const double sumTolerance = 1e-4;

  final double easyPercent;
  final double mediumPercent;
  final double hardPercent;
}

/// Strategy mode for assigning difficulties to CPU seats before a match starts.
sealed class CpuAssignmentMode {
  const CpuAssignmentMode();
}

/// Explicit per-CPU difficulty selection (e.g., CPU 1 = Easy, CPU 2 = Hard).
final class ManualCpuAssignment extends CpuAssignmentMode {
  ManualCpuAssignment({required Map<String, CpuDifficulty> difficultiesByCpuId})
    : difficultiesByCpuId = Map<String, CpuDifficulty>.unmodifiable(
        difficultiesByCpuId,
      ) {
    if (this.difficultiesByCpuId.isEmpty) {
      throw ArgumentError(
        'ManualCpuAssignment requires at least one CPU difficulty mapping.',
      );
    }
  }

  final Map<String, CpuDifficulty> difficultiesByCpuId;
}

/// Independent uniform 1/3 random assignment for each CPU seat.
///
/// Does not enforce a quota; e.g., all CPUs may legitimately receive the same
/// difficulty.
final class BalancedRandomCpuAssignment extends CpuAssignmentMode {
  const BalancedRandomCpuAssignment();
}

/// Independent weighted random assignment using a validated
/// [CpuProbabilityDistribution] for each CPU seat.
final class CustomDistributionCpuAssignment extends CpuAssignmentMode {
  const CustomDistributionCpuAssignment(this.distribution);

  final CpuProbabilityDistribution distribution;
}

/// Resolved, immutable difficulty assignment for a single match.
///
/// Assigned once before match start and kept fixed for the active match,
/// hidden from human-facing gameplay UI.
class CpuMatchAssignments {
  CpuMatchAssignments({
    required Map<String, CpuDifficulty> difficultiesByCpuId,
    required this.mode,
  }) : difficultiesByCpuId = Map<String, CpuDifficulty>.unmodifiable(
         difficultiesByCpuId,
       );

  final Map<String, CpuDifficulty> difficultiesByCpuId;
  final CpuAssignmentMode mode;

  /// Looks up the assigned [CpuDifficulty] for [cpuPlayerId], or returns `null`
  /// if [cpuPlayerId] is not configured as a CPU.
  CpuDifficulty? difficultyFor(String cpuPlayerId) =>
      difficultiesByCpuId[cpuPlayerId];
}
