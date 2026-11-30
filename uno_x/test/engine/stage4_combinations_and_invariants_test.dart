import 'package:flutter_test/flutter_test.dart';
import 'package:uno_x/engine/uno_x_engine.dart';

import 'test_helpers.dart';

void main() {
  group(
    'Stage 4 Engine Hardening — Revisions, Invariants & Property Checks',
    () {
      test(
        'stateRevision increments monotonically and rejects stale submissions',
        () {
          final config = GameConfig.standard(cpuCount: 2);
          final engine = UnoGameEngine.start(
            config: config,
            randomSource: SeededRandomSource(4001),
          );

          expect(engine.stateRevision, equals(0));
          final staleRev = engine.stateRevision;

          final firstAction = engine.legalActionsForCurrentPlayer().first;
          final res1 = engine.submitAction(
            firstAction,
            expectedRevision: staleRev,
          );
          expect(res1.isAccepted, isTrue);
          expect(engine.stateRevision, equals(1));
          expect(engine.humanSnapshot()!.stateRevision, equals(1));

          // Reusing staleRev must be rejected cleanly without mutating state.
          final nextLegal = engine.legalActionsForCurrentPlayer().first;
          final staleRes = engine.submitAction(
            nextLegal,
            expectedRevision: staleRev,
          );
          expect(staleRes.isRejected, isTrue);
          expect(staleRes.errorCode, equals(ActionErrorCode.staleGameRevision));
          expect(engine.stateRevision, equals(1));
        },
      );

      test('GameInvariants enforces sequential finishing positions and non-negative revision', () {
        final brokenState = EngineTestHelper.buildCustomState(
          players: [
            PlayerSpec(
              id: 'human',
              name: 'You',
              kind: PlayerKind.human,
              cardPredicates: [],
              finishingPosition: 2, // Wrong order vs finishedOrder[0]
            ),
            PlayerSpec(
              id: 'cpu_1',
              name: 'CPU 1',
              kind: PlayerKind.cpu,
              cardPredicates: [EngineTestHelper.numberCard(CardColour.red, 3)],
            ),
          ],
          topDiscardPredicate: EngineTestHelper.numberCard(CardColour.red, 5),
          currentPlayerId: 'cpu_1',
          finishedOrder: const ['human'],
        );

        final check = GameInvariants.check(brokenState);
        expect(check.isValid, isFalse);
        expect(
          check.violations.any((v) => v.contains('expected position 1')),
          isTrue,
        );
      });

      test('100 seeded games satisfy 116-card deck, zone, and terminal immutability invariants on every transition', () {
        for (var seed = 4100; seed < 4200; seed++) {
          final playerCount = 2 + (seed % 3); // 2, 3, 4
          final rng = SeededRandomSource(seed);
          final clock = FakeGameClock(DateTime(2026, 1, 1));
          final engine = UnoGameEngine.start(
            config: GameConfig.standard(cpuCount: playerCount - 1),
            randomSource: rng,
            clock: clock,
          );

          var actions = 0;
          const maxActions = 1500;
          var lastRevision = engine.stateRevision;

          while (!engine.isGameComplete && actions < maxActions) {
            clock.advance(const Duration(milliseconds: 250));
            engine.checkUnoTimeout();
            expect(GameInvariants.check(engine.state).isValid, isTrue);

            final legal = engine.legalActionsForCurrentPlayer();
            expect(legal, isNotEmpty);

            final playMoves = legal
                .where(
                  (a) =>
                      a is PlayCardAction ||
                      a is PlayHeldPlusTwoAction ||
                      a is PlayDrawnCardAction ||
                      a is ChooseWildColourAction ||
                      a is PlayLastChancePlusTwoAction,
                )
                .toList();
            final chosen = playMoves.isNotEmpty
                ? playMoves[rng.nextInt(playMoves.length)]
                : legal[rng.nextInt(legal.length)];

            final res = engine.submitAction(
              chosen,
              expectedRevision: engine.stateRevision,
            );
            if (res.isUnresolvedCondition) {
              break;
            }
            expect(res.isAccepted, isTrue);
            expect(engine.stateRevision, greaterThan(lastRevision));
            lastRevision = engine.stateRevision;
            expect(GameInvariants.check(engine.state).isValid, isTrue);
            actions++;
          }

          expect(
            actions,
            lessThan(maxActions),
            reason: 'Game stalled at seed $seed',
          );
          if (engine.isGameComplete) {
            // Terminal state rejects any further action.
            final afterEnd = engine.submitAction(
              const DrawCardAction(playerId: 'human'),
            );
            expect(afterEnd.isRejected, isTrue);
            expect(
              afterEnd.errorCode,
              equals(ActionErrorCode.gameAlreadyComplete),
            );
            expect(engine.finishedPlayerIds.length, equals(playerCount));
          }

          // Fresh game retains zero previous state.
          final fresh = UnoGameEngine.start(
            config: GameConfig.standard(cpuCount: playerCount - 1),
            randomSource: SeededRandomSource(seed + 10000),
          );
          expect(fresh.stateRevision, equals(0));
          expect(fresh.finishedPlayerIds, isEmpty);
          expect(fresh.state.pendingPlusTwoPenalty, equals(0));
        }
      });
    },
  );

  group('Stage 4 Rule-Combination Regression Matrix', () {
    test('Wild immediately before +2 passes chosen colour and starts +2 stack cleanly', () {
      final state2 = EngineTestHelper.buildCustomState(
        players: [
          PlayerSpec(
            id: 'human',
            name: 'You',
            kind: PlayerKind.human,
            cardPredicates: [
              EngineTestHelper.wildCard(CardType.wild),
              EngineTestHelper.numberCard(CardColour.blue, 4),
            ],
          ),
          PlayerSpec(
            id: 'cpu_1',
            name: 'CPU 1',
            kind: PlayerKind.cpu,
            cardPredicates: [
              EngineTestHelper.actionCard(CardColour.green, CardType.drawTwo),
              EngineTestHelper.numberCard(CardColour.blue, 7),
            ],
          ),
          PlayerSpec(
            id: 'cpu_2',
            name: 'CPU 2',
            kind: PlayerKind.cpu,
            cardPredicates: [
              EngineTestHelper.actionCard(CardColour.red, CardType.drawTwo),
              EngineTestHelper.numberCard(CardColour.yellow, 2),
            ],
          ),
        ],
        topDiscardPredicate: EngineTestHelper.numberCard(CardColour.red, 1),
        currentPlayerId: 'human',
      );
      final engine2 = UnoGameEngine.fromState(
        state: state2,
        randomSource: SeededRandomSource(2),
      );
      final wild2 = engine2.humanSnapshot()!.viewerHand.first;
      engine2.submitAction(PlayCardAction(playerId: 'human', cardId: wild2.id));
      engine2.chooseWildColour('human', CardColour.green);
      final greenPlus2 = engine2.state.playerById('cpu_1')!.hand.first;
      final res = engine2.submitAction(
        PlayCardAction(playerId: 'cpu_1', cardId: greenPlus2.id),
      );
      expect(res.isAccepted, isTrue);
      expect(engine2.state.phase, equals(GamePhase.awaitingPlusTwoDecision));
      expect(engine2.state.pendingPlusTwoPenalty, equals(2));
      expect(engine2.currentPlayerId, equals('cpu_2'));
      expect(GameInvariants.check(engine2.state).isValid, isTrue);
    });

    test('+2 stack passes across all players and recycles draw pile mid-challenge without corrupting stack', () {
      final state = EngineTestHelper.buildCustomState(
        players: [
          PlayerSpec(
            id: 'human',
            name: 'You',
            kind: PlayerKind.human,
            cardPredicates: [
              EngineTestHelper.actionCard(CardColour.red, CardType.drawTwo),
              EngineTestHelper.numberCard(CardColour.red, 5),
            ],
          ),
          PlayerSpec(
            id: 'cpu_1',
            name: 'CPU 1',
            kind: PlayerKind.cpu,
            cardPredicates: [
              EngineTestHelper.actionCard(CardColour.blue, CardType.drawTwo),
              EngineTestHelper.numberCard(CardColour.blue, 5),
            ],
          ),
          PlayerSpec(
            id: 'cpu_2',
            name: 'CPU 2',
            kind: PlayerKind.cpu,
            cardPredicates: [
              EngineTestHelper.actionCard(CardColour.green, CardType.drawTwo),
              EngineTestHelper.numberCard(CardColour.green, 5),
            ],
          ),
        ],
        topDiscardPredicate: EngineTestHelper.numberCard(CardColour.red, 3),
        extraDiscardBeneathTop: [
          EngineTestHelper.numberCard(CardColour.yellow, 1),
          EngineTestHelper.numberCard(CardColour.yellow, 2),
          EngineTestHelper.numberCard(CardColour.yellow, 4),
          EngineTestHelper.numberCard(CardColour.yellow, 6),
          EngineTestHelper.numberCard(CardColour.yellow, 7),
        ],
        currentPlayerId: 'human',
      );
      // Empty drawPile except 2 cards so accepting +6 forces discard recycling mid-challenge.
      final shrunkState = state.copyWith(
        drawPile: state.drawPile.take(2).toList(),
        discardPile: [...state.drawPile.skip(2), ...state.discardPile],
      );
      expect(GameInvariants.check(shrunkState).isValid, isTrue);

      final engine = UnoGameEngine.fromState(
        state: shrunkState,
        randomSource: SeededRandomSource(9),
      );
      final hPlus2 = engine.state.playerById('human')!.hand.first;
      final c1Plus2 = engine.state.playerById('cpu_1')!.hand.first;
      final c2Plus2 = engine.state.playerById('cpu_2')!.hand.first;

      engine.submitAction(PlayCardAction(playerId: 'human', cardId: hPlus2.id));
      engine.declareUno('human');
      engine.submitAction(
        PlayHeldPlusTwoAction(playerId: 'cpu_1', cardId: c1Plus2.id),
      );
      engine.submitAction(
        PlayHeldPlusTwoAction(playerId: 'cpu_2', cardId: c2Plus2.id),
      );
      expect(engine.currentPlayerId, equals('human'));
      expect(engine.state.pendingPlusTwoPenalty, equals(6));

      final acceptRes = engine.submitAction(
        const AcceptPlusTwoPenaltyAction(playerId: 'human'),
      );
      expect(acceptRes.isAccepted, isTrue);
      expect(acceptRes.events.whereType<DrawPileRecycled>(), hasLength(1));
      expect(engine.state.playerById('human')!.cardCount, equals(7)); // 1 + 6
      expect(engine.state.pendingPlusTwoPenalty, equals(0));
      expect(engine.currentPlayerId, equals('cpu_1'));
      expect(GameInvariants.check(engine.state).isValid, isTrue);
    });

    test('Skip Everyone and Reverse exclude finished players cleanly', () {
      final state = EngineTestHelper.buildCustomState(
        players: [
          PlayerSpec(
            id: 'human',
            name: 'You',
            kind: PlayerKind.human,
            cardPredicates: [
              EngineTestHelper.actionCard(
                CardColour.red,
                CardType.skipEveryone,
              ),
              EngineTestHelper.numberCard(CardColour.red, 2),
            ],
          ),
          PlayerSpec(
            id: 'cpu_1',
            name: 'CPU 1',
            kind: PlayerKind.cpu,
            cardPredicates: const [],
            finishingPosition: 1,
          ),
          PlayerSpec(
            id: 'cpu_2',
            name: 'CPU 2',
            kind: PlayerKind.cpu,
            cardPredicates: [
              EngineTestHelper.actionCard(CardColour.red, CardType.reverse),
              EngineTestHelper.numberCard(CardColour.green, 3),
            ],
          ),
          PlayerSpec(
            id: 'cpu_3',
            name: 'CPU 3',
            kind: PlayerKind.cpu,
            cardPredicates: [EngineTestHelper.numberCard(CardColour.red, 8)],
          ),
        ],
        topDiscardPredicate: EngineTestHelper.numberCard(CardColour.red, 4),
        currentPlayerId: 'human',
        finishedOrder: const ['cpu_1'],
      );
      final engine = UnoGameEngine.fromState(state: state);
      final skipAll = engine.humanSnapshot()!.viewerHand.first;

      final res = engine.submitAction(
        PlayCardAction(playerId: 'human', cardId: skipAll.id),
      );
      expect(res.isAccepted, isTrue);
      final skipEvt = res.events.whereType<SkipEveryoneApplied>().single;
      // Finished cpu_1 must NOT appear in skippedPlayerIds.
      expect(skipEvt.skippedPlayerIds, equals(['cpu_2', 'cpu_3']));
      expect(engine.currentPlayerId, equals('human'));

      // Human declares UNO and plays Blue 2 (finishing 2nd), leaving cpu_2 & cpu_3 active.
      engine.declareUno('human');
      final blue2 = engine.humanSnapshot()!.viewerHand.first;
      engine.submitAction(PlayCardAction(playerId: 'human', cardId: blue2.id));
      expect(engine.finishedPlayerIds, equals(['cpu_1', 'human']));
      expect(engine.currentPlayerId, equals('cpu_2'));

      // Only 2 active players remain (cpu_2, cpu_3), so Reverse acts as Skip -> cpu_2 again.
      final rev = engine.state.playerById('cpu_2')!.hand.first;
      final revRes = engine.submitAction(
        PlayCardAction(playerId: 'cpu_2', cardId: rev.id),
      );
      expect(revRes.isAccepted, isTrue);
      expect(engine.currentPlayerId, equals('cpu_2'));
      expect(GameInvariants.check(engine.state).isValid, isTrue);
    });

    test('CPU finishing on final +2 resolves pending stack & single survivor cleanly', () {
      final state = EngineTestHelper.buildCustomState(
        players: [
          PlayerSpec(
            id: 'human',
            name: 'You',
            kind: PlayerKind.human,
            cardPredicates: const [],
            finishingPosition: 1,
          ),
          PlayerSpec(
            id: 'cpu_1',
            name: 'CPU 1',
            kind: PlayerKind.cpu,
            cardPredicates: [
              EngineTestHelper.actionCard(CardColour.blue, CardType.drawTwo),
            ],
            hasDeclaredUno: true,
          ),
          PlayerSpec(
            id: 'cpu_2',
            name: 'CPU 2',
            kind: PlayerKind.cpu,
            cardPredicates: [
              EngineTestHelper.numberCard(CardColour.green, 7),
              EngineTestHelper.numberCard(CardColour.yellow, 9),
            ],
          ),
        ],
        topDiscardPredicate: EngineTestHelper.actionCard(
          CardColour.red,
          CardType.drawTwo,
        ),
        currentPlayerId: 'cpu_1',
        phase: GamePhase.awaitingPlusTwoDecision,
        pendingPlusTwoPenalty: 2,
        finishedOrder: const ['human'],
      );
      final engine = UnoGameEngine.fromState(state: state);
      final finalPlusTwo = engine.state.playerById('cpu_1')!.hand.single;

      final res = engine.submitAction(
        PlayHeldPlusTwoAction(playerId: 'cpu_1', cardId: finalPlusTwo.id),
      );
      expect(res.isAccepted, isTrue);
      // Single survivor rule: cpu_2 faces +4 penalty then finishes automatically 3rd.
      expect(engine.isGameComplete, isTrue);
      expect(engine.finishedPlayerIds, equals(['human', 'cpu_1', 'cpu_2']));
      expect(res.events.whereType<PlusTwoAccepted>(), hasLength(1));
      expect(GameInvariants.check(engine.state).isValid, isTrue);
    });

    test('UNO timer expiration applies penalty when next player already holds turn', () {
      final clock = FakeGameClock(DateTime(2026, 2, 1, 10, 0));
      final state = EngineTestHelper.buildCustomState(
        players: [
          PlayerSpec(
            id: 'human',
            name: 'You',
            kind: PlayerKind.human,
            cardPredicates: [
              EngineTestHelper.numberCard(CardColour.red, 4),
              EngineTestHelper.numberCard(CardColour.blue, 9),
            ],
          ),
          PlayerSpec(
            id: 'cpu_1',
            name: 'CPU 1',
            kind: PlayerKind.cpu,
            cardPredicates: [
              EngineTestHelper.numberCard(CardColour.red, 7),
              EngineTestHelper.numberCard(CardColour.green, 3),
            ],
          ),
        ],
        topDiscardPredicate: EngineTestHelper.numberCard(CardColour.red, 1),
        currentPlayerId: 'human',
      );
      final engine = UnoGameEngine.fromState(
        state: state,
        clock: clock,
        randomSource: SeededRandomSource(7),
      );

      final red4 = engine.humanSnapshot()!.viewerHand.first;
      engine.submitAction(PlayCardAction(playerId: 'human', cardId: red4.id));
      expect(engine.state.unoWindow, isNotNull);
      expect(engine.currentPlayerId, equals('cpu_1'));

      // Advance past UNO window while CPU 1 turn is active.
      clock.advance(const Duration(milliseconds: 2600));
      final cpuRed7 = engine.state.playerById('cpu_1')!.hand.first;
      final cpuRes = engine.submitAction(
        PlayCardAction(playerId: 'cpu_1', cardId: cpuRed7.id),
      );
      expect(cpuRes.isAccepted, isTrue);
      expect(cpuRes.events.whereType<UnoMissed>(), hasLength(1));
      expect(engine.humanSnapshot()!.viewerHand.length, equals(3));
      expect(GameInvariants.check(engine.state).isValid, isTrue);
    });
  });
}
