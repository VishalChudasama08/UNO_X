import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:uno_x/cpu/uno_x_cpu.dart';
import 'package:uno_x/engine/uno_x_engine.dart';

import '../engine/test_helpers.dart';

class _SimulationSummary {
  int completed = 0;
  int unresolved = 0;
  int stalled = 0;
  int invalidDecisions = 0;
  int totalTurns = 0;
  final Map<String, int> firstPlaceWinsById = {};
}

_SimulationSummary _runBatch({
  required int gamesPerPlayerCount,
  required List<int> playerCounts,
  required Map<int, Map<String, CpuDifficulty>> difficultiesByCount,
  required int seedBase,
}) {
  const maxStepsGuard = 2500;
  final summary = _SimulationSummary();

  for (final count in playerCounts) {
    final diffMap = difficultiesByCount[count]!;
    for (var i = 0; i < gamesPerPlayerCount; i++) {
      final seed = seedBase + count * 100 + i;
      final config = GameConfig.allCpuSimulation(cpuCount: count);
      final controller = CpuMatchController.startMatch(
        config: config,
        assignmentMode: ManualCpuAssignment(difficultiesByCpuId: diffMap),
        engineRandomSource: SeededRandomSource(seed),
        cpuDecisionRandomSource: SeededRandomSource(seed + 10000),
        firstPlayerPolicy: const RandomFirstPlayerPolicy(),
      );

      var steps = 0;
      var hitUnresolved = false;

      while (!controller.engine.isGameComplete && steps < maxStepsGuard) {
        steps++;
        final step = controller.stepCpuOnce();
        expect(step, isNotNull);

        if (step!.actionResult.isRejected) {
          summary.invalidDecisions++;
          fail(
            'CPU proposed illegal action in seed=$seed: ${step.decision.action}',
          );
        }

        if (step.actionResult.isUnresolvedCondition) {
          hitUnresolved = true;
          summary.unresolved++;
          break;
        }

        expect(
          GameInvariants.check(controller.engine.state).violations,
          isEmpty,
          reason: 'Invariant violated in seed=$seed step=$steps',
        );
      }

      if (!hitUnresolved) {
        if (!controller.engine.isGameComplete) {
          summary.stalled++;
          fail(
            'Simulation seed=$seed stalled at maxStepsGuard=$maxStepsGuard.',
          );
        }
        summary.completed++;
        summary.totalTurns += controller.engine.state.turnNumber;
        final winnerId = controller.engine.finishedPlayerIds.first;
        summary.firstPlaceWinsById[winnerId] =
            (summary.firstPlaceWinsById[winnerId] ?? 0) + 1;
      }
    }
  }

  return summary;
}

void main() {
  group('CPU Full-Game Simulations & Stress Benchmarks', () {
    test('Easy-only, Medium-only, Hard-only, and Mixed-difficulty simulations across 2, 3, and 4 players', () {
      // 1. Easy-only (10 games each for 2p, 3p, 4p = 30 games)
      final easySummary = _runBatch(
        gamesPerPlayerCount: 10,
        playerCounts: [2, 3, 4],
        difficultiesByCount: {
          2: {'cpu_1': CpuDifficulty.easy, 'cpu_2': CpuDifficulty.easy},
          3: {
            'cpu_1': CpuDifficulty.easy,
            'cpu_2': CpuDifficulty.easy,
            'cpu_3': CpuDifficulty.easy,
          },
          4: {
            'cpu_1': CpuDifficulty.easy,
            'cpu_2': CpuDifficulty.easy,
            'cpu_3': CpuDifficulty.easy,
            'cpu_4': CpuDifficulty.easy,
          },
        },
        seedBase: 1000,
      );

      // 2. Medium-only (10 games each for 2p, 3p, 4p = 30 games)
      final mediumSummary = _runBatch(
        gamesPerPlayerCount: 10,
        playerCounts: [2, 3, 4],
        difficultiesByCount: {
          2: {'cpu_1': CpuDifficulty.medium, 'cpu_2': CpuDifficulty.medium},
          3: {
            'cpu_1': CpuDifficulty.medium,
            'cpu_2': CpuDifficulty.medium,
            'cpu_3': CpuDifficulty.medium,
          },
          4: {
            'cpu_1': CpuDifficulty.medium,
            'cpu_2': CpuDifficulty.medium,
            'cpu_3': CpuDifficulty.medium,
            'cpu_4': CpuDifficulty.medium,
          },
        },
        seedBase: 2000,
      );

      // 3. Hard-only (10 games each for 2p, 3p, 4p = 30 games)
      final hardSummary = _runBatch(
        gamesPerPlayerCount: 10,
        playerCounts: [2, 3, 4],
        difficultiesByCount: {
          2: {'cpu_1': CpuDifficulty.hard, 'cpu_2': CpuDifficulty.hard},
          3: {
            'cpu_1': CpuDifficulty.hard,
            'cpu_2': CpuDifficulty.hard,
            'cpu_3': CpuDifficulty.hard,
          },
          4: {
            'cpu_1': CpuDifficulty.hard,
            'cpu_2': CpuDifficulty.hard,
            'cpu_3': CpuDifficulty.hard,
            'cpu_4': CpuDifficulty.hard,
          },
        },
        seedBase: 3000,
      );

      // 4. Mixed-difficulty (30 games of 3p: cpu_1=Hard, cpu_2=Medium, cpu_3=Easy;
      //    and 30 games of 4p: cpu_1=Hard, cpu_2=Medium, cpu_3=Easy, cpu_4=Medium)
      final mixedSummary = _runBatch(
        gamesPerPlayerCount: 30,
        playerCounts: [3, 4],
        difficultiesByCount: {
          3: {
            'cpu_1': CpuDifficulty.hard,
            'cpu_2': CpuDifficulty.medium,
            'cpu_3': CpuDifficulty.easy,
          },
          4: {
            'cpu_1': CpuDifficulty.hard,
            'cpu_2': CpuDifficulty.medium,
            'cpu_3': CpuDifficulty.easy,
            'cpu_4': CpuDifficulty.medium,
          },
        },
        seedBase: 4000,
      );

      for (final s in [easySummary, mediumSummary, hardSummary, mixedSummary]) {
        expect(s.stalled, equals(0));
        expect(s.invalidDecisions, equals(0));
        expect(s.completed, greaterThan(0));
      }

      // Emit exact measured counts to test stdout for transparent reporting.
      stdout.writeln(
        'SIM_RESULTS | '
        'Easy(30): completed=${easySummary.completed}, unresolved=${easySummary.unresolved}, avgTurns=${(easySummary.totalTurns / easySummary.completed).toStringAsFixed(1)} | '
        'Medium(30): completed=${mediumSummary.completed}, unresolved=${mediumSummary.unresolved}, avgTurns=${(mediumSummary.totalTurns / mediumSummary.completed).toStringAsFixed(1)} | '
        'Hard(30): completed=${hardSummary.completed}, unresolved=${hardSummary.unresolved}, avgTurns=${(hardSummary.totalTurns / hardSummary.completed).toStringAsFixed(1)} | '
        'Mixed(60): completed=${mixedSummary.completed}, unresolved=${mixedSummary.unresolved}, avgTurns=${(mixedSummary.totalTurns / mixedSummary.completed).toStringAsFixed(1)}, wins=${mixedSummary.firstPlaceWinsById}',
      );

      // 5. Matched-deal head-to-head 2-player skill verification (100 games each,
      //    identical deck deals and alternating starting seat to remove deal/seat bias).
      var hardVsEasyHardWins = 0;
      var medVsEasyMedWins = 0;
      var hardVsMedHardWins = 0;
      const h2hGames = 100;

      for (var i = 0; i < h2hGames; i++) {
        final swap = i.isOdd;
        final cfg = GameConfig.allCpuSimulation(cpuCount: 2);

        String runH2H(CpuDifficulty p1Diff, CpuDifficulty p2Diff) {
          final ctrl = CpuMatchController.startMatch(
            config: cfg,
            assignmentMode: ManualCpuAssignment(
              difficultiesByCpuId: {'cpu_1': p1Diff, 'cpu_2': p2Diff},
            ),
            engineRandomSource: SeededRandomSource(5000 + i),
            cpuDecisionRandomSource: SeededRandomSource(15000 + i),
            firstPlayerPolicy: const ProvisionalFirstPlayerPolicy(),
          );
          var steps = 0;
          while (!ctrl.engine.isGameComplete && steps < 2500) {
            steps++;
            ctrl.stepCpuOnce();
          }
          expect(ctrl.engine.isGameComplete, isTrue);
          return ctrl.engine.finishedPlayerIds.first;
        }

        final hveWinner = runH2H(
          swap ? CpuDifficulty.easy : CpuDifficulty.hard,
          swap ? CpuDifficulty.hard : CpuDifficulty.easy,
        );
        if (hveWinner == (swap ? 'cpu_2' : 'cpu_1')) hardVsEasyHardWins++;

        final mveWinner = runH2H(
          swap ? CpuDifficulty.easy : CpuDifficulty.medium,
          swap ? CpuDifficulty.medium : CpuDifficulty.easy,
        );
        if (mveWinner == (swap ? 'cpu_2' : 'cpu_1')) medVsEasyMedWins++;

        final hvmWinner = runH2H(
          swap ? CpuDifficulty.medium : CpuDifficulty.hard,
          swap ? CpuDifficulty.hard : CpuDifficulty.medium,
        );
        if (hvmWinner == (swap ? 'cpu_2' : 'cpu_1')) hardVsMedHardWins++;
      }

      stdout.writeln(
        'HEAD_TO_HEAD($h2hGames matched deals) | '
        'Hard_vs_Easy=$hardVsEasyHardWins/$h2hGames | '
        'Medium_vs_Easy=$medVsEasyMedWins/$h2hGames | '
        'Hard_vs_Medium=$hardVsMedHardWins/$h2hGames',
      );
      expect(hardVsEasyHardWins, greaterThan(55));
      expect(medVsEasyMedWins, greaterThan(55));

      // Over 60 mixed-difficulty games, Hard (cpu_1) should finish 1st more
      // frequently than Easy (cpu_3).
      expect(
        mixedSummary.firstPlaceWinsById['cpu_1'] ?? 0,
        greaterThan(mixedSummary.firstPlaceWinsById['cpu_3'] ?? 0),
      );
    });

    test('stress fixture: repeated +2 stacks and Skip Everyone chains complete cleanly', () {
      final state = EngineTestHelper.buildCustomState(
        players: [
          PlayerSpec(
            id: 'cpu_1',
            name: 'CPU 1',
            kind: PlayerKind.cpu,
            cardPredicates: [
              EngineTestHelper.actionCard(CardColour.red, CardType.drawTwo),
              EngineTestHelper.actionCard(
                CardColour.red,
                CardType.skipEveryone,
              ),
              EngineTestHelper.numberCard(CardColour.red, 1),
            ],
          ),
          PlayerSpec(
            id: 'cpu_2',
            name: 'CPU 2',
            kind: PlayerKind.cpu,
            cardPredicates: [
              EngineTestHelper.actionCard(CardColour.blue, CardType.drawTwo),
              EngineTestHelper.actionCard(
                CardColour.blue,
                CardType.skipEveryone,
              ),
              EngineTestHelper.numberCard(CardColour.blue, 2),
            ],
          ),
          PlayerSpec(
            id: 'cpu_3',
            name: 'CPU 3',
            kind: PlayerKind.cpu,
            cardPredicates: [
              EngineTestHelper.actionCard(CardColour.green, CardType.drawTwo),
              EngineTestHelper.numberCard(CardColour.green, 3),
              EngineTestHelper.numberCard(CardColour.yellow, 4),
            ],
          ),
        ],
        topDiscardPredicate: EngineTestHelper.numberCard(CardColour.red, 9),
        currentPlayerId: 'cpu_1',
      );

      final engine = UnoGameEngine.fromState(
        state: state,
        randomSource: SeededRandomSource(55),
      );
      final controller = CpuMatchController(
        engine: engine,
        assignments: CpuMatchAssignments(
          difficultiesByCpuId: {
            'cpu_1': CpuDifficulty.hard,
            'cpu_2': CpuDifficulty.hard,
            'cpu_3': CpuDifficulty.medium,
          },
          mode: ManualCpuAssignment(
            difficultiesByCpuId: {
              'cpu_1': CpuDifficulty.hard,
              'cpu_2': CpuDifficulty.hard,
              'cpu_3': CpuDifficulty.medium,
            },
          ),
        ),
        decisionService: StrategicCpuDecisionService(
          randomSource: SeededRandomSource(56),
        ),
      );

      var steps = 0;
      while (!engine.isGameComplete && steps < 500) {
        steps++;
        final res = controller.stepCpuOnce()!;
        expect(res.actionResult.isRejected, isFalse);
        expect(GameInvariants.check(engine.state).violations, isEmpty);
      }
      expect(engine.isGameComplete, isTrue);
    });
  });
}
