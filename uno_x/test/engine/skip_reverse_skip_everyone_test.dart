import 'package:flutter_test/flutter_test.dart';
import 'package:uno_x/engine/uno_x_engine.dart';

import 'test_helpers.dart';

void main() {
  group('Skip, Reverse & Skip Everyone', () {
    test('Skip skips next active player in normal 4p rotation and skips finished players', () {
      final state = EngineTestHelper.buildCustomState(
        players: [
          PlayerSpec(
            id: 'human',
            name: 'You',
            kind: PlayerKind.human,
            cardPredicates: [
              EngineTestHelper.actionCard(CardColour.red, CardType.skip),
              EngineTestHelper.numberCard(CardColour.red, 1),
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
              EngineTestHelper.numberCard(CardColour.blue, 2),
              EngineTestHelper.numberCard(CardColour.green, 3),
            ],
          ),
          PlayerSpec(
            id: 'cpu_3',
            name: 'CPU 3',
            kind: PlayerKind.cpu,
            cardPredicates: [
              EngineTestHelper.numberCard(CardColour.yellow, 4),
              EngineTestHelper.numberCard(CardColour.red, 5),
            ],
          ),
        ],
        topDiscardPredicate: EngineTestHelper.numberCard(CardColour.red, 9),
        finishedOrder: const ['cpu_1'],
      );

      final engine = UnoGameEngine.fromState(state: state);
      final skipCard = engine.state.playerById('human')!.hand.first;
      final res = engine.submitAction(
        PlayCardAction(playerId: 'human', cardId: skipCard.id),
      );
      expect(res.isAccepted, isTrue);
      // cpu_1 is already finished, so cpu_2 is skipped and cpu_3 plays next!
      expect(
        res.events.whereType<PlayerSkipped>().single.playerId,
        equals('cpu_2'),
      );
      expect(engine.currentPlayerId, equals('cpu_3'));
    });

    test('Skip and Reverse with 2 active players grant same player a separate new turn', () {
      final state = EngineTestHelper.buildCustomState(
        players: [
          PlayerSpec(
            id: 'human',
            name: 'You',
            kind: PlayerKind.human,
            cardPredicates: [
              EngineTestHelper.actionCard(CardColour.red, CardType.skip),
              EngineTestHelper.actionCard(CardColour.red, CardType.reverse),
              EngineTestHelper.numberCard(CardColour.red, 7),
            ],
          ),
          PlayerSpec(
            id: 'cpu_1',
            name: 'CPU 1',
            kind: PlayerKind.cpu,
            cardPredicates: [],
            finishingPosition: 1, // already finished, leaving 2 active players
          ),
          PlayerSpec(
            id: 'cpu_2',
            name: 'CPU 2',
            kind: PlayerKind.cpu,
            cardPredicates: [
              EngineTestHelper.numberCard(CardColour.blue, 2),
              EngineTestHelper.numberCard(CardColour.green, 3),
            ],
          ),
        ],
        topDiscardPredicate: EngineTestHelper.numberCard(CardColour.red, 9),
        finishedOrder: const ['cpu_1'],
      );

      final engine = UnoGameEngine.fromState(state: state);
      final hand = engine.state.playerById('human')!.hand;

      // Play Skip -> turnNumber increments, human plays again
      final r1 = engine.submitAction(
        PlayCardAction(playerId: 'human', cardId: hand[0].id),
      );
      expect(r1.isAccepted, isTrue);
      expect(engine.currentPlayerId, equals('human'));
      expect(engine.state.turnNumber, equals(2));

      // Play Reverse in 2-active-player state -> behaves like Skip, turn 3 for human
      final r2 = engine.submitAction(
        PlayCardAction(playerId: 'human', cardId: hand[1].id),
      );
      expect(r2.isAccepted, isTrue);
      expect(engine.currentPlayerId, equals('human'));
      expect(engine.state.turnNumber, equals(3));
      expect(engine.state.direction, equals(TurnDirection.counterClockwise));
      expect(
        r2.events.whereType<PlayerSkipped>().single.reason,
        equals(SkipReason.twoPlayerReverse),
      );
    });

    test(
      'Reverse flips 4-player rotation P1->P2->P3->P4 to P1->P4->P3->P2',
      () {
        final state = EngineTestHelper.buildCustomState(
          players: [
            PlayerSpec(
              id: 'p1',
              name: 'P1',
              kind: PlayerKind.human,
              cardPredicates: [
                EngineTestHelper.actionCard(CardColour.red, CardType.reverse),
                EngineTestHelper.numberCard(CardColour.red, 1),
              ],
            ),
            PlayerSpec(
              id: 'p2',
              name: 'P2',
              kind: PlayerKind.cpu,
              cardPredicates: [
                EngineTestHelper.numberCard(CardColour.red, 2),
                EngineTestHelper.numberCard(CardColour.blue, 2),
              ],
            ),
            PlayerSpec(
              id: 'p3',
              name: 'P3',
              kind: PlayerKind.cpu,
              cardPredicates: [
                EngineTestHelper.numberCard(CardColour.red, 3),
                EngineTestHelper.numberCard(CardColour.blue, 3),
              ],
            ),
            PlayerSpec(
              id: 'p4',
              name: 'P4',
              kind: PlayerKind.cpu,
              cardPredicates: [
                EngineTestHelper.numberCard(CardColour.red, 4),
                EngineTestHelper.numberCard(CardColour.blue, 4),
              ],
            ),
          ],
          topDiscardPredicate: EngineTestHelper.numberCard(CardColour.red, 9),
        );

        final engine = UnoGameEngine.fromState(state: state);
        engine.submitAction(
          PlayCardAction(
            playerId: 'p1',
            cardId: engine.state.playerById('p1')!.hand.first.id,
          ),
        );
        expect(engine.state.direction, equals(TurnDirection.counterClockwise));
        expect(engine.currentPlayerId, equals('p4'));

        engine.submitAction(
          PlayCardAction(
            playerId: 'p4',
            cardId: engine.state.playerById('p4')!.hand.first.id,
          ),
        );
        expect(engine.currentPlayerId, equals('p3'));

        engine.submitAction(
          PlayCardAction(
            playerId: 'p3',
            cardId: engine.state.playerById('p3')!.hand.first.id,
          ),
        );
        expect(engine.currentPlayerId, equals('p2'));
      },
    );

    test('Skip Everyone skips all other active players regardless of direction and grants new turn', () {
      for (final direction in TurnDirection.values) {
        final state = EngineTestHelper.buildCustomState(
          players: [
            PlayerSpec(
              id: 'human',
              name: 'You',
              kind: PlayerKind.human,
              cardPredicates: [
                EngineTestHelper.actionCard(
                  CardColour.blue,
                  CardType.skipEveryone,
                ),
                EngineTestHelper.numberCard(CardColour.blue, 1),
              ],
            ),
            PlayerSpec(
              id: 'cpu_1',
              name: 'CPU 1',
              kind: PlayerKind.cpu,
              cardPredicates: [],
              finishingPosition:
                  1, // finished -> must NOT be in skippedPlayerIds
            ),
            PlayerSpec(
              id: 'cpu_2',
              name: 'CPU 2',
              kind: PlayerKind.cpu,
              cardPredicates: [
                EngineTestHelper.numberCard(CardColour.red, 2),
                EngineTestHelper.numberCard(CardColour.green, 3),
              ],
            ),
            PlayerSpec(
              id: 'cpu_3',
              name: 'CPU 3',
              kind: PlayerKind.cpu,
              cardPredicates: [
                EngineTestHelper.numberCard(CardColour.yellow, 4),
                EngineTestHelper.numberCard(CardColour.red, 5),
              ],
            ),
          ],
          topDiscardPredicate: EngineTestHelper.numberCard(CardColour.blue, 9),
          direction: direction,
          finishedOrder: const ['cpu_1'],
        );

        final engine = UnoGameEngine.fromState(state: state);
        final skipAll = engine.state.playerById('human')!.hand.first;
        final res = engine.submitAction(
          PlayCardAction(playerId: 'human', cardId: skipAll.id),
        );
        expect(res.isAccepted, isTrue);
        expect(engine.currentPlayerId, equals('human'));
        expect(engine.state.turnNumber, equals(2));
        expect(engine.state.direction, equals(direction));

        final applied = res.events.whereType<SkipEveryoneApplied>().single;
        expect(applied.extraTurnGranted, isTrue);
        expect(applied.skippedPlayerIds.toSet(), equals({'cpu_2', 'cpu_3'}));
        expect(applied.skippedPlayerIds, isNot(contains('cpu_1')));
      }
    });
  });
}
