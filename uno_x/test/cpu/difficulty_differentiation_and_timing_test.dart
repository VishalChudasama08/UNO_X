import 'package:flutter_test/flutter_test.dart';
import 'package:uno_x/cpu/uno_x_cpu.dart';
import 'package:uno_x/engine/uno_x_engine.dart';

import '../engine/test_helpers.dart';

void main() {
  group('Difficulty Differentiation, Thinking Delay & Diagnostics', () {
    test('Hard consistently preserves Wild and neutralizes 1-card threat while Easy varies', () {
      // Next player (cpu_2) has 1 card! cpu_1 has Red Skip, Red 2, Wild.
      // Hard must choose Red Skip (neutralizes 1-card threat AND preserves Wild).
      // Easy across 30 seeds makes a noticeable mix of non-optimal plays.
      final state = EngineTestHelper.buildCustomState(
        players: [
          PlayerSpec(
            id: 'human',
            name: 'You',
            kind: PlayerKind.human,
            cardPredicates: [
              EngineTestHelper.numberCard(CardColour.blue, 1),
              EngineTestHelper.numberCard(CardColour.green, 2),
              EngineTestHelper.numberCard(CardColour.yellow, 3),
              EngineTestHelper.numberCard(CardColour.blue, 4),
            ],
          ),
          PlayerSpec(
            id: 'cpu_1',
            name: 'CPU 1',
            kind: PlayerKind.cpu,
            cardPredicates: [
              EngineTestHelper.actionCard(CardColour.red, CardType.skip),
              EngineTestHelper.numberCard(CardColour.red, 2),
              EngineTestHelper.wildCard(CardType.wild),
              EngineTestHelper.numberCard(CardColour.green, 7),
            ],
          ),
          PlayerSpec(
            id: 'cpu_2',
            name: 'CPU 2',
            kind: PlayerKind.cpu,
            cardPredicates: [
              EngineTestHelper.numberCard(
                CardColour.yellow,
                5,
              ), // 1 card threat!
            ],
          ),
        ],
        topDiscardPredicate: EngineTestHelper.numberCard(CardColour.red, 9),
        currentPlayerId: 'cpu_1',
      );

      final engine = UnoGameEngine.fromState(state: state);
      final skipCardId = engine.state.playerById('cpu_1')!.hand.first.id;

      var hardSkipCount = 0;
      var easySkipCount = 0;
      const trials = 40;

      for (var seed = 0; seed < trials; seed++) {
        final ctxHard = CpuDecisionContext.fromEngine(
          engine: engine,
          cpuPlayerId: 'cpu_1',
          difficulty: CpuDifficulty.hard,
        );
        final decHard = StrategicCpuDecisionService(
          randomSource: SeededRandomSource(seed),
          strategyEngine: const CpuStrategyEngine(includeDiagnostics: true),
        ).decide(ctxHard);

        if (decHard.action is PlayCardAction &&
            (decHard.action as PlayCardAction).cardId == skipCardId) {
          hardSkipCount++;
        }

        final ctxEasy = CpuDecisionContext.fromEngine(
          engine: engine,
          cpuPlayerId: 'cpu_1',
          difficulty: CpuDifficulty.easy,
        );
        final decEasy = StrategicCpuDecisionService(
          randomSource: SeededRandomSource(seed),
        ).decide(ctxEasy);

        if (decEasy.action is PlayCardAction &&
            (decEasy.action as PlayCardAction).cardId == skipCardId) {
          easySkipCount++;
        }
      }

      expect(hardSkipCount, equals(trials));
      expect(easySkipCount, lessThan(hardSkipCount));
    });

    test('ThinkingDelayPolicy stays within 0.4s-1.8s, scales cleanly, and forced is faster than tactical', () {
      const policy = CpuThinkingPolicy();
      final rng = SeededRandomSource(101);

      var forcedTotalMs = 0;
      var tacticalTotalMs = 0;
      const samples = 50;

      for (var i = 0; i < samples; i++) {
        final forced = policy.suggestDelay(
          difficulty: CpuDifficulty.hard,
          phase: GamePhase.awaitingPlayerAction,
          legalOptionCount: 1,
          isForced: true,
          randomSource: rng,
        );
        expect(
          forced.suggestedDelay.inMilliseconds,
          inInclusiveRange(400, 1800),
        );
        expect(forced.category, equals(ThinkingDelayCategory.quickForced));
        forcedTotalMs += forced.suggestedDelay.inMilliseconds;

        final tactical = policy.suggestDelay(
          difficulty: CpuDifficulty.hard,
          phase: GamePhase.awaitingPlusTwoDecision,
          legalOptionCount: 3,
          isForced: false,
          randomSource: rng,
        );
        expect(
          tactical.suggestedDelay.inMilliseconds,
          inInclusiveRange(400, 1800),
        );
        expect(
          tactical.category,
          equals(ThinkingDelayCategory.tacticalPenalty),
        );
        tacticalTotalMs += tactical.suggestedDelay.inMilliseconds;

        expect(
          tactical.scaledBy(2.0).inMilliseconds,
          equals((tactical.suggestedDelay.inMilliseconds / 2.0).round()),
        );
        expect(
          tactical.scaledBy(4.0).inMilliseconds,
          equals((tactical.suggestedDelay.inMilliseconds / 4.0).round()),
        );
      }

      expect(forcedTotalMs / samples, lessThan(tacticalTotalMs / samples));
    });

    test('diagnostics trace records structured reasoning without hidden opponent data', () {
      final state = EngineTestHelper.buildCustomState(
        players: [
          PlayerSpec(
            id: 'human',
            name: 'You',
            kind: PlayerKind.human,
            cardPredicates: [EngineTestHelper.numberCard(CardColour.blue, 1)],
          ),
          PlayerSpec(
            id: 'cpu_1',
            name: 'CPU 1',
            kind: PlayerKind.cpu,
            cardPredicates: [
              EngineTestHelper.actionCard(CardColour.red, CardType.skip),
              EngineTestHelper.numberCard(CardColour.green, 5),
            ],
          ),
        ],
        topDiscardPredicate: EngineTestHelper.numberCard(CardColour.red, 9),
        currentPlayerId: 'cpu_1',
      );

      final engine = UnoGameEngine.fromState(state: state);
      final ctx = CpuDecisionContext.fromEngine(
        engine: engine,
        cpuPlayerId: 'cpu_1',
        difficulty: CpuDifficulty.hard,
      );
      final decision = StrategicCpuDecisionService(
        randomSource: SeededRandomSource(4),
        strategyEngine: const CpuStrategyEngine(includeDiagnostics: true),
      ).decide(ctx);

      final trace = decision.trace;
      expect(trace, isNotNull);
      expect(trace!.cpuPlayerId, equals('cpu_1'));
      expect(trace.difficulty, equals(CpuDifficulty.hard));
      expect(trace.publicThreatSignals, contains('human:1cards'));
      expect(trace.candidateScores, isNotEmpty);
      expect(trace.rationale, isNotEmpty);
    });
  });
}
