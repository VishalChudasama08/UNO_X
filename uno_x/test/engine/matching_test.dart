import 'package:flutter_test/flutter_test.dart';
import 'package:uno_x/engine/uno_x_engine.dart';

import 'test_helpers.dart';

void main() {
  group('Card Matching & One-Card-Per-Turn Rules', () {
    test(
      'allows matching colour, matching number, matching action, and wilds',
      () {
        final topRed5 = EngineTestHelper.numberCard(CardColour.red, 5);
        final state = EngineTestHelper.buildCustomState(
          players: [
            PlayerSpec(
              id: 'human',
              name: 'You',
              kind: PlayerKind.human,
              cardPredicates: [
                EngineTestHelper.numberCard(CardColour.red, 8),
                EngineTestHelper.numberCard(CardColour.green, 5),
                EngineTestHelper.numberCard(CardColour.green, 8),
                EngineTestHelper.wildCard(CardType.wild),
                EngineTestHelper.wildCard(CardType.wildDrawFour),
              ],
            ),
            PlayerSpec(
              id: 'cpu_1',
              name: 'CPU 1',
              kind: PlayerKind.cpu,
              cardPredicates: [
                EngineTestHelper.numberCard(CardColour.blue, 1),
                EngineTestHelper.numberCard(CardColour.yellow, 2),
              ],
            ),
          ],
          topDiscardPredicate: topRed5,
        );

        final engine = UnoGameEngine.fromState(state: state);
        final hand = engine.state.playerById('human')!.hand;
        final legalPlayIds = engine
            .legalActionsForCurrentPlayer()
            .whereType<PlayCardAction>()
            .map((a) => a.cardId)
            .toSet();

        expect(legalPlayIds, contains(hand[0].id)); // Red 8
        expect(legalPlayIds, contains(hand[1].id)); // Green 5
        expect(legalPlayIds, isNot(contains(hand[2].id))); // Green 8 invalid
        expect(legalPlayIds, contains(hand[3].id)); // Wild
        expect(legalPlayIds, contains(hand[4].id)); // Wild +4

        final rejected = engine.submitAction(
          PlayCardAction(playerId: 'human', cardId: hand[2].id),
        );
        expect(rejected.isRejected, isTrue);
        expect(rejected.errorCode, equals(ActionErrorCode.cardNotPlayable));
        expect(engine.currentPlayerId, equals('human'));
      },
    );

    test(
      'allows matching coloured action symbols across different colours',
      () {
        final state = EngineTestHelper.buildCustomState(
          players: [
            PlayerSpec(
              id: 'human',
              name: 'You',
              kind: PlayerKind.human,
              cardPredicates: [
                EngineTestHelper.actionCard(CardColour.green, CardType.skip),
                EngineTestHelper.actionCard(
                  CardColour.yellow,
                  CardType.reverse,
                ),
                EngineTestHelper.numberCard(CardColour.blue, 7),
              ],
            ),
            PlayerSpec(
              id: 'cpu_1',
              name: 'CPU 1',
              kind: PlayerKind.cpu,
              cardPredicates: [
                EngineTestHelper.numberCard(CardColour.blue, 1),
                EngineTestHelper.numberCard(CardColour.yellow, 2),
              ],
            ),
          ],
          topDiscardPredicate: EngineTestHelper.actionCard(
            CardColour.red,
            CardType.skip,
          ),
        );

        final engine = UnoGameEngine.fromState(state: state);
        final hand = engine.state.playerById('human')!.hand;

        // Yellow Reverse does not match Red Skip
        final bad = engine.submitAction(
          PlayCardAction(playerId: 'human', cardId: hand[1].id),
        );
        expect(bad.isRejected, isTrue);
        expect(bad.errorCode, equals(ActionErrorCode.cardNotPlayable));

        // Green Skip matches Red Skip
        final good = engine.submitAction(
          PlayCardAction(playerId: 'human', cardId: hand[0].id),
        );
        expect(good.isAccepted, isTrue);
        expect(engine.state.activeColour, equals(CardColour.green));
      },
    );

    test(
      'rejects wrong player turn, unknown card, and double-play in one turn',
      () {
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
              ],
            ),
            PlayerSpec(
              id: 'cpu_1',
              name: 'CPU 1',
              kind: PlayerKind.cpu,
              cardPredicates: [
                EngineTestHelper.numberCard(CardColour.red, 4),
                EngineTestHelper.numberCard(CardColour.blue, 4),
              ],
            ),
          ],
          topDiscardPredicate: EngineTestHelper.numberCard(CardColour.red, 0),
        );

        final engine = UnoGameEngine.fromState(state: state);
        final humanHand = engine.state.playerById('human')!.hand;

        // Wrong player
        final wrongTurn = engine.submitAction(
          PlayCardAction(
            playerId: 'cpu_1',
            cardId: engine.state.playerById('cpu_1')!.hand.first.id,
          ),
        );
        expect(wrongTurn.isRejected, isTrue);
        expect(wrongTurn.errorCode, equals(ActionErrorCode.notPlayersTurn));

        // Unknown card
        final unknownCard = engine.submitAction(
          const PlayCardAction(playerId: 'human', cardId: 'nonexistent'),
        );
        expect(unknownCard.isRejected, isTrue);
        expect(unknownCard.errorCode, equals(ActionErrorCode.cardNotInHand));

        // Play 1st card -> turn passes immediately to cpu_1
        final firstPlay = engine.submitAction(
          PlayCardAction(playerId: 'human', cardId: humanHand[0].id),
        );
        expect(firstPlay.isAccepted, isTrue);
        expect(engine.currentPlayerId, equals('cpu_1'));

        // Human cannot play a second card in the same turn
        final secondPlay = engine.submitAction(
          PlayCardAction(playerId: 'human', cardId: humanHand[1].id),
        );
        expect(secondPlay.isRejected, isTrue);
        expect(secondPlay.errorCode, equals(ActionErrorCode.notPlayersTurn));
      },
    );
  });
}
