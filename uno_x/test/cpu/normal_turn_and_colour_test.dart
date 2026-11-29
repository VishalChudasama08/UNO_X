import 'package:flutter_test/flutter_test.dart';
import 'package:uno_x/cpu/uno_x_cpu.dart';
import 'package:uno_x/engine/uno_x_engine.dart';

import '../engine/test_helpers.dart';

void main() {
  group('CPU Normal Turn, Draw Cases & Wild Colour Choices', () {
    test('handles no playable card -> Case A draw -> playable or unplayable drawn card', () {
      // Drawn card is playable (Red 7)
      final playableDrawState = EngineTestHelper.buildCustomState(
        players: [
          PlayerSpec(
            id: 'human',
            name: 'You',
            kind: PlayerKind.human,
            cardPredicates: [
              EngineTestHelper.numberCard(CardColour.yellow, 1),
              EngineTestHelper.numberCard(CardColour.green, 2),
            ],
          ),
          PlayerSpec(
            id: 'cpu_1',
            name: 'CPU 1',
            kind: PlayerKind.cpu,
            cardPredicates: [
              EngineTestHelper.numberCard(CardColour.blue, 3),
              EngineTestHelper.numberCard(CardColour.green, 4),
            ],
          ),
        ],
        topDiscardPredicate: EngineTestHelper.numberCard(CardColour.red, 9),
        currentPlayerId: 'cpu_1',
        topOfDrawPilePredicates: [
          EngineTestHelper.numberCard(CardColour.red, 7),
        ],
      );

      for (final difficulty in CpuDifficulty.values) {
        final engine = UnoGameEngine.fromState(state: playableDrawState);
        final controller = CpuMatchController(
          engine: engine,
          assignments: CpuMatchAssignments(
            difficultiesByCpuId: {'cpu_1': difficulty},
            mode: ManualCpuAssignment(
              difficultiesByCpuId: {'cpu_1': difficulty},
            ),
          ),
          decisionService: StrategicCpuDecisionService(
            randomSource: SeededRandomSource(12),
          ),
        );

        // Step 1: CPU must DrawCardAction
        final step1 = controller.stepCpuOnce()!;
        expect(step1.decision.action, isA<DrawCardAction>());
        expect(step1.actionResult.isAccepted, isTrue);
        expect(
          engine.state.phase,
          equals(GamePhase.awaitingNormalDrawDecision),
        );

        // Step 2: CPU chooses PlayDrawnCardAction (only drawn card) or KeepDrawnCardAction
        final step2 = controller.stepCpuOnce()!;
        expect(
          step2.decision.action,
          anyOf(isA<PlayDrawnCardAction>(), isA<KeepDrawnCardAction>()),
        );
        expect(step2.actionResult.isAccepted, isTrue);
        expect(engine.currentPlayerId, equals('human'));
        expect(GameInvariants.check(engine.state).isValid, isTrue);
      }

      // Drawn card is unplayable (Yellow 1) -> turn ends automatically after step 1
      final unplayableDrawState = EngineTestHelper.buildCustomState(
        players: [
          PlayerSpec(
            id: 'human',
            name: 'You',
            kind: PlayerKind.human,
            cardPredicates: [
              EngineTestHelper.numberCard(CardColour.yellow, 2),
              EngineTestHelper.numberCard(CardColour.green, 3),
            ],
          ),
          PlayerSpec(
            id: 'cpu_1',
            name: 'CPU 1',
            kind: PlayerKind.cpu,
            cardPredicates: [
              EngineTestHelper.numberCard(CardColour.blue, 3),
              EngineTestHelper.numberCard(CardColour.green, 4),
            ],
          ),
        ],
        topDiscardPredicate: EngineTestHelper.numberCard(CardColour.red, 9),
        currentPlayerId: 'cpu_1',
        topOfDrawPilePredicates: [
          EngineTestHelper.numberCard(CardColour.yellow, 1),
        ],
      );

      final engine2 = UnoGameEngine.fromState(state: unplayableDrawState);
      final controller2 = CpuMatchController(
        engine: engine2,
        assignments: CpuMatchAssignments(
          difficultiesByCpuId: {'cpu_1': CpuDifficulty.hard},
          mode: ManualCpuAssignment(
            difficultiesByCpuId: {'cpu_1': CpuDifficulty.hard},
          ),
        ),
        decisionService: StrategicCpuDecisionService(
          randomSource: SeededRandomSource(5),
        ),
      );
      final res = controller2.stepCpuOnce()!;
      expect(res.decision.action, isA<DrawCardAction>());
      expect(engine2.currentPlayerId, equals('human'));
      expect(engine2.state.playerById('cpu_1')!.cardCount, equals(3));
    });

    test('Medium and Hard select dominant own-hand colour on Wild and +4, with deterministic tie-breaking', () {
      final state = EngineTestHelper.buildCustomState(
        players: [
          PlayerSpec(
            id: 'human',
            name: 'You',
            kind: PlayerKind.human,
            cardPredicates: [
              EngineTestHelper.numberCard(CardColour.red, 1),
              EngineTestHelper.numberCard(CardColour.red, 2),
              EngineTestHelper.numberCard(CardColour.red, 3),
              EngineTestHelper.numberCard(CardColour.red, 4),
            ],
          ),
          PlayerSpec(
            id: 'cpu_1',
            name: 'CPU 1',
            kind: PlayerKind.cpu,
            cardPredicates: [
              EngineTestHelper.numberCard(CardColour.blue, 1),
              EngineTestHelper.numberCard(CardColour.blue, 5),
              EngineTestHelper.actionCard(
                CardColour.blue,
                CardType.skipEveryone,
              ),
              EngineTestHelper.numberCard(CardColour.green, 7),
            ],
          ),
        ],
        topDiscardPredicate: EngineTestHelper.wildCard(CardType.wild),
        currentPlayerId: 'cpu_1',
        phase: GamePhase.awaitingWildColour,
      );

      for (final difficulty in [CpuDifficulty.medium, CpuDifficulty.hard]) {
        final engine = UnoGameEngine.fromState(state: state);
        final ctx = CpuDecisionContext.fromEngine(
          engine: engine,
          cpuPlayerId: 'cpu_1',
          difficulty: difficulty,
        );
        final svc = StrategicCpuDecisionService(
          randomSource: SeededRandomSource(77),
        );
        final decision = svc.decide(ctx);
        expect(decision.action, isA<ChooseWildColourAction>());
        expect(
          (decision.action as ChooseWildColourAction).colour,
          equals(CardColour.blue),
        );
      }

      // Tie-breaking test: 1 red and 1 green (same strength), same seed -> identical pick
      final tieState = EngineTestHelper.buildCustomState(
        players: [
          PlayerSpec(
            id: 'human',
            name: 'You',
            kind: PlayerKind.human,
            cardPredicates: [
              EngineTestHelper.numberCard(CardColour.yellow, 1),
              EngineTestHelper.numberCard(CardColour.yellow, 2),
              EngineTestHelper.numberCard(CardColour.yellow, 3),
              EngineTestHelper.numberCard(CardColour.yellow, 4),
            ],
          ),
          PlayerSpec(
            id: 'cpu_1',
            name: 'CPU 1',
            kind: PlayerKind.cpu,
            cardPredicates: [
              EngineTestHelper.numberCard(CardColour.red, 5),
              EngineTestHelper.numberCard(CardColour.green, 5),
            ],
          ),
        ],
        topDiscardPredicate: EngineTestHelper.wildCard(CardType.wild),
        currentPlayerId: 'cpu_1',
        phase: GamePhase.awaitingWildColour,
      );

      final engine1 = UnoGameEngine.fromState(state: tieState);
      final engine2 = UnoGameEngine.fromState(state: tieState);
      final d1 =
          StrategicCpuDecisionService(randomSource: SeededRandomSource(999))
              .decide(
                CpuDecisionContext.fromEngine(
                  engine: engine1,
                  cpuPlayerId: 'cpu_1',
                  difficulty: CpuDifficulty.hard,
                ),
              );
      final d2 =
          StrategicCpuDecisionService(randomSource: SeededRandomSource(999))
              .decide(
                CpuDecisionContext.fromEngine(
                  engine: engine2,
                  cpuPlayerId: 'cpu_1',
                  difficulty: CpuDifficulty.hard,
                ),
              );
      expect(d1.action, equals(d2.action));
    });
  });
}
