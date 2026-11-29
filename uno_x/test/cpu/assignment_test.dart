import 'package:flutter_test/flutter_test.dart';
import 'package:uno_x/cpu/uno_x_cpu.dart';
import 'package:uno_x/engine/uno_x_engine.dart';

void main() {
  group('CPU Difficulty Assignment & Probability Distributions', () {
    test('manual assignment resolves exact per-CPU difficulties and rejects missing CPUs', () {
      final config = GameConfig.standard(cpuCount: 3);
      final mode = ManualCpuAssignment(
        difficultiesByCpuId: {
          'cpu_1': CpuDifficulty.easy,
          'cpu_2': CpuDifficulty.hard,
          'cpu_3': CpuDifficulty.medium,
        },
      );

      final assigned = CpuDifficultyAssigner.assign(config: config, mode: mode);
      expect(assigned.difficultyFor('cpu_1'), equals(CpuDifficulty.easy));
      expect(assigned.difficultyFor('cpu_2'), equals(CpuDifficulty.hard));
      expect(assigned.difficultyFor('cpu_3'), equals(CpuDifficulty.medium));
      expect(assigned.difficultyFor('human'), isNull);

      expect(
        () => CpuDifficultyAssigner.assign(
          config: config,
          mode: ManualCpuAssignment(
            difficultiesByCpuId: {'cpu_1': CpuDifficulty.easy},
          ),
        ),
        throwsArgumentError,
      );
    });

    test(
      'validates custom probability distributions without silently normalizing',
      () {
        expect(
          () => CpuProbabilityDistribution(
            easyPercent: -1,
            mediumPercent: 51,
            hardPercent: 50,
          ),
          throwsArgumentError,
        );
        expect(
          () => CpuProbabilityDistribution(
            easyPercent: 101,
            mediumPercent: 0,
            hardPercent: 0,
          ),
          throwsArgumentError,
        );
        expect(
          () => CpuProbabilityDistribution(
            easyPercent: 30,
            mediumPercent: 30,
            hardPercent: 30,
          ),
          throwsArgumentError,
        );
        expect(
          () => CpuProbabilityDistribution(
            easyPercent: 40,
            mediumPercent: 40,
            hardPercent: 40,
          ),
          throwsArgumentError,
        );
        expect(
          () => CpuProbabilityDistribution(
            easyPercent: double.nan,
            mediumPercent: 50,
            hardPercent: 50,
          ),
          throwsArgumentError,
        );

        // Valid boundary distributions
        final allEasy = CpuProbabilityDistribution(
          easyPercent: 100,
          mediumPercent: 0,
          hardPercent: 0,
        );
        final allMedium = CpuProbabilityDistribution(
          easyPercent: 0,
          mediumPercent: 100,
          hardPercent: 0,
        );
        final allHard = CpuProbabilityDistribution(
          easyPercent: 0,
          mediumPercent: 0,
          hardPercent: 100,
        );
        final rng = SeededRandomSource(5);
        for (var i = 0; i < 30; i++) {
          expect(
            CpuDifficultyAssigner.sampleFromDistribution(
              distribution: allEasy,
              randomSource: rng,
            ),
            equals(CpuDifficulty.easy),
          );
          expect(
            CpuDifficultyAssigner.sampleFromDistribution(
              distribution: allMedium,
              randomSource: rng,
            ),
            equals(CpuDifficulty.medium),
          );
          expect(
            CpuDifficultyAssigner.sampleFromDistribution(
              distribution: allHard,
              randomSource: rng,
            ),
            equals(CpuDifficulty.hard),
          );
        }
      },
    );

    test('balanced random and custom distribution (25/15/60) match empirical proportions and allow identical CPUs', () {
      final config = GameConfig.standard(cpuCount: 3);
      final balancedCounts = <CpuDifficulty, int>{
        for (final d in CpuDifficulty.values) d: 0,
      };
      var sawAllSame = false;

      final rngBalanced = SeededRandomSource(2026);
      const matches = 1200; // 3600 independent CPU assignments
      for (var i = 0; i < matches; i++) {
        final assigned = CpuDifficultyAssigner.assign(
          config: config,
          mode: const BalancedRandomCpuAssignment(),
          randomSource: rngBalanced,
        );
        final values = assigned.difficultiesByCpuId.values.toList();
        if (values.toSet().length == 1) {
          sawAllSame = true;
        }
        for (final d in values) {
          balancedCounts[d] = balancedCounts[d]! + 1;
        }
      }

      expect(sawAllSame, isTrue);
      for (final d in CpuDifficulty.values) {
        final proportion = balancedCounts[d]! / (matches * 3);
        expect(proportion, inInclusiveRange(0.28, 0.39));
      }

      // Custom 25% / 15% / 60% distribution
      final customDist = CpuProbabilityDistribution(
        easyPercent: 25,
        mediumPercent: 15,
        hardPercent: 60,
      );
      final customCounts = <CpuDifficulty, int>{
        for (final d in CpuDifficulty.values) d: 0,
      };
      final rngCustom = SeededRandomSource(909);
      for (var i = 0; i < matches; i++) {
        final assigned = CpuDifficultyAssigner.assign(
          config: config,
          mode: CustomDistributionCpuAssignment(customDist),
          randomSource: rngCustom,
        );
        for (final d in assigned.difficultiesByCpuId.values) {
          customCounts[d] = customCounts[d]! + 1;
        }
      }

      final totalSamples = matches * 3;
      expect(
        customCounts[CpuDifficulty.easy]! / totalSamples,
        inInclusiveRange(0.21, 0.29),
      );
      expect(
        customCounts[CpuDifficulty.medium]! / totalSamples,
        inInclusiveRange(0.11, 0.19),
      );
      expect(
        customCounts[CpuDifficulty.hard]! / totalSamples,
        inInclusiveRange(0.56, 0.64),
      );
    });

    test(
      'seeded reproducibility and fixed assignment during an active match',
      () {
        final config = GameConfig.standard(cpuCount: 3);
        final a1 = CpuDifficultyAssigner.assign(
          config: config,
          mode: const BalancedRandomCpuAssignment(),
          randomSource: SeededRandomSource(777),
        );
        final a2 = CpuDifficultyAssigner.assign(
          config: config,
          mode: const BalancedRandomCpuAssignment(),
          randomSource: SeededRandomSource(777),
        );
        expect(a1.difficultiesByCpuId, equals(a2.difficultiesByCpuId));

        // Active match does not rerandomize mid-game
        final controller = CpuMatchController.startMatch(
          config: config,
          assignmentMode: const BalancedRandomCpuAssignment(),
          engineRandomSource: SeededRandomSource(10),
          assignmentRandomSource: SeededRandomSource(777),
          cpuDecisionRandomSource: SeededRandomSource(11),
        );
        final initialMap = Map<String, CpuDifficulty>.from(
          controller.debugAssignments.difficultiesByCpuId,
        );
        for (var i = 0; i < 6 && controller.isCpuTurnPending; i++) {
          controller.stepCpuOnce();
        }
        expect(
          controller.debugAssignments.difficultiesByCpuId,
          equals(initialMap),
        );
      },
    );
  });
}
