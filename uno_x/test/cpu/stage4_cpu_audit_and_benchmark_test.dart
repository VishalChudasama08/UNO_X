import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:uno_x/cpu/uno_x_cpu.dart';
import 'package:uno_x/engine/uno_x_engine.dart';

import '../engine/test_helpers.dart';

void main() {
  group('Stage 4 CPU Hardening — Stale Revision & Guarded Simulations', () {
    test('CpuMatchController binds decisions to stateRevision and rejects stale replays', () {
      final state = EngineTestHelper.buildCustomState(
        players: [
          PlayerSpec(
            id: 'human',
            name: 'You',
            kind: PlayerKind.human,
            cardPredicates: [
              EngineTestHelper.numberCard(CardColour.blue, 2),
              EngineTestHelper.numberCard(CardColour.green, 5),
            ],
          ),
          PlayerSpec(
            id: 'cpu_1',
            name: 'CPU 1',
            kind: PlayerKind.cpu,
            cardPredicates: [
              EngineTestHelper.numberCard(CardColour.red, 3),
              EngineTestHelper.numberCard(CardColour.red, 7),
            ],
          ),
        ],
        topDiscardPredicate: EngineTestHelper.numberCard(CardColour.red, 1),
        currentPlayerId: 'cpu_1',
      );
      final engine = UnoGameEngine.fromState(state: state);
      final controller = CpuMatchController(
        engine: engine,
        assignments: CpuMatchAssignments(
          difficultiesByCpuId: {'cpu_1': CpuDifficulty.hard},
          mode: ManualCpuAssignment(
            difficultiesByCpuId: {'cpu_1': CpuDifficulty.hard},
          ),
        ),
      );

      final decision = controller.decideNextCpuStep()!;
      expect(decision.stateRevision, equals(0));

      final res1 = controller.applyCpuDecision(decision);
      expect(res1.isAccepted, isTrue);
      expect(engine.stateRevision, equals(1));

      // Replaying the same decision must be rejected as stale, never duplicated.
      final replayRes = controller.applyCpuDecision(decision);
      expect(replayRes.isRejected, isTrue);
      expect(replayRes.errorCode, equals(ActionErrorCode.staleGameRevision));
    });

    test('120 guarded CPU-vs-CPU matches across 2p/3p/4p mixed difficulties complete with zero stalls or illegal actions', () {
      const maxActionsPerGame = 2500;
      const gamesPerConfig = 40;
      final sw = Stopwatch()..start();

      var totalGames = 0;
      var completed = 0;
      var unresolved = 0;
      var stalled = 0;
      var invalidDecisions = 0;
      var totalTurns = 0;
      var totalActions = 0;
      final winsByRankBucket = <String, int>{};

      for (final count in [2, 3, 4]) {
        final mode = switch (count) {
          2 => ManualCpuAssignment(
            difficultiesByCpuId: {
              'cpu_1': CpuDifficulty.hard,
              'cpu_2': CpuDifficulty.easy,
            },
          ),
          3 => ManualCpuAssignment(
            difficultiesByCpuId: {
              'cpu_1': CpuDifficulty.hard,
              'cpu_2': CpuDifficulty.medium,
              'cpu_3': CpuDifficulty.easy,
            },
          ),
          _ => ManualCpuAssignment(
            difficultiesByCpuId: {
              'cpu_1': CpuDifficulty.hard,
              'cpu_2': CpuDifficulty.medium,
              'cpu_3': CpuDifficulty.easy,
              'cpu_4': CpuDifficulty.medium,
            },
          ),
        };

        for (var i = 0; i < gamesPerConfig; i++) {
          totalGames++;
          final seed = 6000 + count * 100 + i;
          final controller = CpuMatchController.startMatch(
            config: GameConfig.allCpuSimulation(cpuCount: count),
            assignmentMode: mode,
            engineRandomSource: SeededRandomSource(seed),
            cpuDecisionRandomSource: SeededRandomSource(seed + 10000),
            firstPlayerPolicy: const RandomFirstPlayerPolicy(),
          );

          var steps = 0;
          var hitUnresolved = false;
          while (!controller.engine.isGameComplete &&
              steps < maxActionsPerGame) {
            steps++;
            final step = controller.stepCpuOnce();
            expect(step, isNotNull);
            if (step!.actionResult.isRejected) {
              invalidDecisions++;
              fail(
                'Illegal CPU decision in seed=$seed: ${step.decision.action}',
              );
            }
            if (step.actionResult.isUnresolvedCondition) {
              hitUnresolved = true;
              unresolved++;
              break;
            }
            expect(
              GameInvariants.check(controller.engine.state).isValid,
              isTrue,
            );
          }

          totalActions += steps;
          if (!hitUnresolved) {
            if (!controller.engine.isGameComplete) {
              stalled++;
              fail('Stalled game at seed=$seed after $maxActionsPerGame steps');
            }
            completed++;
            totalTurns += controller.engine.state.turnNumber;
            final winner = controller.engine.finishedPlayerIds.first;
            final bucket = '${count}p:$winner';
            winsByRankBucket[bucket] = (winsByRankBucket[bucket] ?? 0) + 1;
          }
        }
      }

      sw.stop();
      stdout.writeln(
        '[STAGE4_CPU_BENCH] totalGames=$totalGames completed=$completed '
        'unresolved=$unresolved stalled=$stalled invalidDecisions=$invalidDecisions '
        'totalActions=$totalActions avgActions=${(totalActions / totalGames).toStringAsFixed(1)} '
        'avgTurns=${(completed == 0 ? 0 : totalTurns / completed).toStringAsFixed(1)} '
        'elapsedMs=${sw.elapsedMilliseconds} wins=$winsByRankBucket',
      );

      expect(stalled, equals(0));
      expect(invalidDecisions, equals(0));
      expect(completed, equals(totalGames - unresolved));
    });
  });
}
