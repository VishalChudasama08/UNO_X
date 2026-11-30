import 'package:flutter_test/flutter_test.dart';
import 'package:uno_x/cpu/uno_x_cpu.dart';
import 'package:uno_x/engine/uno_x_engine.dart';

void main() {
  group('Dual-Mode Engine Isolation (Classic vs UNO-X)', () {
    test('Classic full multi-round match completes to goalPoints with 108-card invariants', () {
      final config = GameConfig.standard(cpuCount: 3);
      final engine = ClassicGameEngine.start(
        config: config,
        goalPoints: 100,
        randomSource: SeededRandomSource(42),
      );
      final assignments = CpuDifficultyAssigner.assign(
        config: config,
        mode: ManualCpuAssignment(
          difficultiesByCpuId: const {
            'cpu_1': CpuDifficulty.hard,
            'cpu_2': CpuDifficulty.medium,
            'cpu_3': CpuDifficulty.hard,
          },
        ),
      );
      final controller = CpuMatchController(
        engine: engine,
        assignments: assignments,
        decisionService: StrategicCpuDecisionService(
          randomSource: SeededRandomSource(7),
        ),
      );
      final humanAi = StrategicCpuDecisionService(
        randomSource: SeededRandomSource(99),
      );

      var safetySteps = 0;
      while (!engine.isGameComplete && safetySteps < 2000) {
        safetySteps++;
        if (engine.isRoundComplete) {
          expect(engine.lastRoundSummary, isNotNull);
          expect(engine.lastRoundSummary!.isMatchComplete, isFalse);
          expect(engine.startNextRound().isAccepted, isTrue);
          continue;
        }

        expect(engine.state.players.expand((p) => p.hand).length +
            engine.state.drawPile.length +
            engine.state.discardPile.length, equals(108));
        expect(
          engine.state.discardPile.any((c) => c.type == CardType.skipEveryone),
          isFalse,
        );

        if (controller.isCpuTurnPending) {
          final step = controller.stepCpuOnce()!;
          expect(step.actionResult.isAccepted, isTrue);
        } else if (engine.currentPlayerId == 'human') {
          final ctx = CpuDecisionContext.fromEngine(
            engine: engine,
            cpuPlayerId: 'human',
            difficulty: CpuDifficulty.hard,
          );
          final decision = humanAi.decide(ctx);
          final res = engine.submitAction(decision.action);
          expect(res.isAccepted, isTrue);
          if (engine.state.unoWindow?.playerId == 'human') {
            engine.declareUno('human');
          }
        }
      }

      expect(engine.isGameComplete, isTrue);
      expect(engine.lastRoundSummary, isNotNull);
      final maxScore = engine.cumulativeScoresByPlayerId.values.reduce(
        (a, b) => a > b ? a : b,
      );
      expect(maxScore, greaterThanOrEqualTo(100));
      expect(engine.finishedPlayerIds, hasLength(4));
      engine.dispose();
    });

    test('UNO-X match remains completely unaffected (116 cards, skipEveryone, zero scoring)', () {
      final config = GameConfig.standard(cpuCount: 3);
      final engine = UnoGameEngine.start(
        config: config,
        randomSource: SeededRandomSource(12),
      );
      expect(engine.mode, equals(GameMode.unoX));
      expect(engine.supportsPointScoring, isFalse);
      expect(engine.classicGoalPoints, isNull);
      expect(engine.startNextRound().isRejected, isTrue);

      final allCards = [
        ...engine.state.players.expand((p) => p.hand),
        ...engine.state.drawPile,
        ...engine.state.discardPile,
      ];
      expect(allCards, hasLength(116));
      expect(
        allCards.where((c) => c.type == CardType.skipEveryone),
        hasLength(8),
      );
      engine.dispose();
    });
  });
}
