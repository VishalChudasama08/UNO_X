import 'package:flutter_test/flutter_test.dart';
import 'package:uno_x/engine/uno_x_engine.dart';

import 'test_helpers.dart';

void main() {
  group('Ordinary Wild & Strict Wild Draw Four (+4)', () {
    test('ordinary Wild requires colour choice, changes activeColour, and does not skip', () {
      final state = EngineTestHelper.buildCustomState(
        players: [
          PlayerSpec(
            id: 'human',
            name: 'You',
            kind: PlayerKind.human,
            cardPredicates: [
              EngineTestHelper.wildCard(CardType.wild),
              EngineTestHelper.numberCard(CardColour.blue, 1),
              EngineTestHelper.numberCard(CardColour.blue, 2),
            ],
          ),
          PlayerSpec(
            id: 'cpu_1',
            name: 'CPU 1',
            kind: PlayerKind.cpu,
            cardPredicates: [
              EngineTestHelper.wildCard(CardType.wild),
              EngineTestHelper.numberCard(CardColour.yellow, 4),
            ],
          ),
          PlayerSpec(
            id: 'cpu_2',
            name: 'CPU 2',
            kind: PlayerKind.cpu,
            cardPredicates: [
              EngineTestHelper.numberCard(CardColour.green, 5),
              EngineTestHelper.numberCard(CardColour.red, 6),
            ],
          ),
        ],
        topDiscardPredicate: EngineTestHelper.numberCard(CardColour.red, 9),
      );

      final engine = UnoGameEngine.fromState(state: state);
      final wild = engine.state.playerById('human')!.hand.first;

      final playRes = engine.submitAction(
        PlayCardAction(playerId: 'human', cardId: wild.id),
      );
      expect(playRes.isAccepted, isTrue);
      expect(engine.state.phase, equals(GamePhase.awaitingWildColour));
      expect(engine.currentPlayerId, equals('human'));

      // Cannot draw or play before choosing colour
      final badDraw = engine.submitAction(
        const DrawCardAction(playerId: 'human'),
      );
      expect(badDraw.isRejected, isTrue);

      final colourRes = engine.chooseWildColour('human', CardColour.yellow);
      expect(colourRes.isAccepted, isTrue);
      expect(engine.state.activeColour, equals(CardColour.yellow));
      expect(engine.state.phase, equals(GamePhase.awaitingPlayerAction));
      expect(engine.currentPlayerId, equals('cpu_1')); // Not skipped!
      expect(engine.state.playerById('cpu_1')!.cardCount, equals(2));

      // Next player can play another Wild on Wild-selected colour
      final cpuWild = engine.state.playerById('cpu_1')!.hand.first;
      final cpuPlay = engine.submitAction(
        PlayCardAction(playerId: 'cpu_1', cardId: cpuWild.id),
      );
      expect(cpuPlay.isAccepted, isTrue);
    });

    test('Wild +4 chooses colour, forces next active player to draw 4 and skip with no escape', () {
      final state = EngineTestHelper.buildCustomState(
        players: [
          PlayerSpec(
            id: 'human',
            name: 'You',
            kind: PlayerKind.human,
            cardPredicates: [
              EngineTestHelper.wildCard(CardType.wildDrawFour),
              EngineTestHelper.numberCard(CardColour.red, 2),
              EngineTestHelper.numberCard(CardColour.red, 3),
            ],
          ),
          PlayerSpec(
            id: 'cpu_1',
            name: 'CPU 1',
            kind: PlayerKind.cpu,
            // Holds matching colour, +2, Wild, and Wild +4: none can escape +4!
            cardPredicates: [
              EngineTestHelper.numberCard(CardColour.green, 5),
              EngineTestHelper.actionCard(CardColour.green, CardType.drawTwo),
              EngineTestHelper.wildCard(CardType.wild),
              EngineTestHelper.wildCard(CardType.wildDrawFour),
            ],
          ),
          PlayerSpec(
            id: 'cpu_2',
            name: 'CPU 2',
            kind: PlayerKind.cpu,
            cardPredicates: [
              EngineTestHelper.numberCard(CardColour.green, 8),
              EngineTestHelper.numberCard(CardColour.blue, 9),
            ],
          ),
        ],
        topDiscardPredicate: EngineTestHelper.numberCard(CardColour.red, 1),
      );

      final engine = UnoGameEngine.fromState(state: state);
      final plus4 = engine.state.playerById('human')!.hand.first;

      engine.submitAction(PlayCardAction(playerId: 'human', cardId: plus4.id));
      expect(engine.state.phase, equals(GamePhase.awaitingWildColour));
      expect(engine.state.pendingWildDrawFour, isTrue);

      final res = engine.chooseWildColour('human', CardColour.green);
      expect(res.isAccepted, isTrue);
      expect(engine.state.activeColour, equals(CardColour.green));
      expect(engine.state.playerById('cpu_1')!.cardCount, equals(8)); // 4 + 4
      expect(engine.currentPlayerId, equals('cpu_2')); // cpu_1 skipped!
      expect(
        res.events.whereType<PlusFourApplied>().single.cardsDrawnCount,
        equals(4),
      );
      expect(
        res.events.whereType<PlayerSkipped>().single.reason,
        equals(SkipReason.wildDrawFour),
      );
      expect(GameInvariants.check(engine.state).isValid, isTrue);
    });

    test('final Wild +4 awards finishing position immediately and still applies +4 to next active player', () {
      final state = EngineTestHelper.buildCustomState(
        players: [
          PlayerSpec(
            id: 'human',
            name: 'You',
            kind: PlayerKind.human,
            cardPredicates: [
              EngineTestHelper.wildCard(CardType.wildDrawFour), // final card!
            ],
          ),
          PlayerSpec(
            id: 'cpu_1',
            name: 'CPU 1',
            kind: PlayerKind.cpu,
            cardPredicates: [
              EngineTestHelper.numberCard(CardColour.blue, 1),
              EngineTestHelper.numberCard(CardColour.blue, 2),
            ],
          ),
          PlayerSpec(
            id: 'cpu_2',
            name: 'CPU 2',
            kind: PlayerKind.cpu,
            cardPredicates: [
              EngineTestHelper.numberCard(CardColour.green, 3),
              EngineTestHelper.numberCard(CardColour.yellow, 4),
            ],
          ),
        ],
        topDiscardPredicate: EngineTestHelper.numberCard(CardColour.red, 1),
      );

      final engine = UnoGameEngine.fromState(state: state);
      final finalPlus4 = engine.state.playerById('human')!.hand.single;

      final playRes = engine.submitAction(
        PlayCardAction(playerId: 'human', cardId: finalPlus4.id),
      );
      expect(playRes.isAccepted, isTrue);
      expect(engine.state.playerById('human')!.finishingPosition, equals(1));
      expect(engine.finishedPlayerIds, equals(['human']));
      expect(
        playRes.events.whereType<PlayerFinished>().single.playerId,
        equals('human'),
      );
      expect(engine.state.phase, equals(GamePhase.awaitingWildColour));

      final colourRes = engine.chooseWildColour('human', CardColour.blue);
      expect(colourRes.isAccepted, isTrue);
      expect(engine.state.playerById('cpu_1')!.cardCount, equals(6)); // 2 + 4
      expect(engine.currentPlayerId, equals('cpu_2')); // cpu_1 skipped!
      expect(engine.isSpectatorEligible, isTrue);
      expect(colourRes.events.whereType<SpectatorEligible>().length, equals(1));
      expect(GameInvariants.check(engine.state).isValid, isTrue);
    });
  });
}
