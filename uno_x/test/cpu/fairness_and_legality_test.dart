import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:uno_x/cpu/uno_x_cpu.dart';
import 'package:uno_x/engine/uno_x_engine.dart';

import '../engine/test_helpers.dart';

void main() {
  group('Fair Information Boundaries & Decision Legality', () {
    test('lib/cpu has zero package:flutter imports', () {
      final cpuDir = Directory('lib/cpu');
      expect(cpuDir.existsSync(), isTrue);
      final flutterImport = RegExp(
        r'''^\s*(?:import|export)\s+['"]package:flutter''',
        multiLine: true,
      );
      for (final file
          in cpuDir
              .listSync(recursive: true)
              .whereType<File>()
              .where((f) => f.path.endsWith('.dart'))) {
        expect(
          flutterImport.hasMatch(file.readAsStringSync()),
          isFalse,
          reason: '${file.path} must not import package:flutter.',
        );
      }
    });

    test('changing hidden opponent hands and draw-pile order does not alter CPU decision', () {
      final stateA = EngineTestHelper.buildCustomState(
        players: [
          PlayerSpec(
            id: 'human',
            name: 'You',
            kind: PlayerKind.human,
            cardPredicates: [
              EngineTestHelper.numberCard(CardColour.blue, 1),
              EngineTestHelper.numberCard(CardColour.green, 2),
              EngineTestHelper.numberCard(CardColour.yellow, 3),
            ],
          ),
          PlayerSpec(
            id: 'cpu_1',
            name: 'CPU 1',
            kind: PlayerKind.cpu,
            cardPredicates: [
              EngineTestHelper.numberCard(CardColour.red, 4),
              EngineTestHelper.actionCard(CardColour.red, CardType.skip),
              EngineTestHelper.wildCard(CardType.wild),
            ],
          ),
          PlayerSpec(
            id: 'cpu_2',
            name: 'CPU 2',
            kind: PlayerKind.cpu,
            cardPredicates: [
              EngineTestHelper.numberCard(CardColour.yellow, 7),
              EngineTestHelper.numberCard(CardColour.green, 8),
            ],
          ),
        ],
        topDiscardPredicate: EngineTestHelper.numberCard(CardColour.red, 9),
        currentPlayerId: 'cpu_1',
        topOfDrawPilePredicates: [
          EngineTestHelper.numberCard(CardColour.blue, 5),
        ],
      );

      // Identical public info (same card counts, same top discard, same cpu_1 hand)
      // but completely different hidden opponent hands and draw pile order!
      final stateB = EngineTestHelper.buildCustomState(
        players: [
          PlayerSpec(
            id: 'human',
            name: 'You',
            kind: PlayerKind.human,
            cardPredicates: [
              EngineTestHelper.actionCard(CardColour.red, CardType.drawTwo),
              EngineTestHelper.wildCard(CardType.wildDrawFour),
              EngineTestHelper.actionCard(
                CardColour.red,
                CardType.skipEveryone,
              ),
            ],
          ),
          PlayerSpec(
            id: 'cpu_1',
            name: 'CPU 1',
            kind: PlayerKind.cpu,
            cardPredicates: [
              EngineTestHelper.numberCard(CardColour.red, 4),
              EngineTestHelper.actionCard(CardColour.red, CardType.skip),
              EngineTestHelper.wildCard(CardType.wild),
            ],
          ),
          PlayerSpec(
            id: 'cpu_2',
            name: 'CPU 2',
            kind: PlayerKind.cpu,
            cardPredicates: [
              EngineTestHelper.wildCard(CardType.wild),
              EngineTestHelper.actionCard(CardColour.blue, CardType.reverse),
            ],
          ),
        ],
        topDiscardPredicate: EngineTestHelper.numberCard(CardColour.red, 9),
        currentPlayerId: 'cpu_1',
        topOfDrawPilePredicates: [
          EngineTestHelper.actionCard(CardColour.red, CardType.drawTwo),
        ],
      );

      for (final difficulty in CpuDifficulty.values) {
        final engineA = UnoGameEngine.fromState(state: stateA);
        final engineB = UnoGameEngine.fromState(state: stateB);

        final ctxA = CpuDecisionContext.fromEngine(
          engine: engineA,
          cpuPlayerId: 'cpu_1',
          difficulty: difficulty,
        );
        final ctxB = CpuDecisionContext.fromEngine(
          engine: engineB,
          cpuPlayerId: 'cpu_1',
          difficulty: difficulty,
        );

        final svcA = StrategicCpuDecisionService(
          randomSource: SeededRandomSource(42),
        );
        final svcB = StrategicCpuDecisionService(
          randomSource: SeededRandomSource(42),
        );

        final decisionA = svcA.decide(ctxA);
        final decisionB = svcB.decide(ctxB);

        expect(
          decisionA.action,
          equals(decisionB.action),
          reason: '$difficulty decision must not depend on hidden cards.',
        );
      }
    });

    test(
      'sanitizePublicEvents never leaks human visibleCard into CPU context',
      () {
        final state = EngineTestHelper.buildCustomState(
          players: [
            PlayerSpec(
              id: 'human',
              name: 'You',
              kind: PlayerKind.human,
              cardPredicates: [
                EngineTestHelper.numberCard(CardColour.blue, 2),
                EngineTestHelper.numberCard(CardColour.green, 3),
              ],
            ),
            PlayerSpec(
              id: 'cpu_1',
              name: 'CPU 1',
              kind: PlayerKind.cpu,
              cardPredicates: [
                EngineTestHelper.numberCard(CardColour.red, 5),
                EngineTestHelper.numberCard(CardColour.yellow, 6),
              ],
            ),
          ],
          topDiscardPredicate: EngineTestHelper.numberCard(CardColour.red, 9),
          topOfDrawPilePredicates: [
            EngineTestHelper.numberCard(CardColour.yellow, 1),
          ],
        );

        final engine = UnoGameEngine.fromState(state: state);
        final drawRes = engine.submitAction(
          const DrawCardAction(playerId: 'human'),
        );
        expect(
          drawRes.events.whereType<CardDrawn>().single.visibleCard,
          isNotNull,
        );

        final ctx = CpuDecisionContext.fromEngine(
          engine: engine,
          cpuPlayerId: 'cpu_1',
          difficulty: CpuDifficulty.hard,
        );
        for (final record in ctx.recentPublicHistory) {
          expect(record.playedCard, isNull);
          expect(record.description, equals('drew 1'));
        }
      },
    );

    test('rejects finished player or non-current player context and always returns legal actions', () {
      final state = EngineTestHelper.buildCustomState(
        players: [
          PlayerSpec(
            id: 'human',
            name: 'You',
            kind: PlayerKind.human,
            cardPredicates: [
              EngineTestHelper.numberCard(CardColour.red, 1),
              EngineTestHelper.numberCard(CardColour.blue, 2),
            ],
          ),
          PlayerSpec(
            id: 'cpu_1',
            name: 'CPU 1',
            kind: PlayerKind.cpu,
            cardPredicates: [],
            finishingPosition: 1,
          ),
          PlayerSpec(
            id: 'cpu_2',
            name: 'CPU 2',
            kind: PlayerKind.cpu,
            cardPredicates: [
              EngineTestHelper.numberCard(CardColour.red, 4),
              EngineTestHelper.numberCard(CardColour.green, 5),
            ],
          ),
        ],
        topDiscardPredicate: EngineTestHelper.numberCard(CardColour.red, 9),
        currentPlayerId: 'cpu_2',
        finishedOrder: const ['cpu_1'],
      );

      final engine = UnoGameEngine.fromState(state: state);
      expect(
        () => CpuDecisionContext.fromEngine(
          engine: engine,
          cpuPlayerId: 'cpu_1',
          difficulty: CpuDifficulty.hard,
        ),
        throwsArgumentError,
      );

      for (final difficulty in CpuDifficulty.values) {
        final ctx = CpuDecisionContext.fromEngine(
          engine: engine,
          cpuPlayerId: 'cpu_2',
          difficulty: difficulty,
        );
        final svc = StrategicCpuDecisionService(
          randomSource: SeededRandomSource(9),
        );
        final decision = svc.decide(ctx);
        expect(
          engine.legalActionsForPlayer('cpu_2'),
          contains(decision.action),
        );
      }
    });
  });
}
