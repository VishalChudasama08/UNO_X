import 'package:flutter_test/flutter_test.dart';
import 'package:uno_x/engine/uno_x_engine.dart';

import 'test_helpers.dart';

void main() {
  group('UNO Declaration & Fake-Clock Timeout Rules', () {
    test('human dropping from 2 cards to 1 opens window; declaring inside window succeeds', () {
      final clock = FakeGameClock(DateTime.utc(2026, 1, 1, 12, 0, 0));
      final state = EngineTestHelper.buildCustomState(
        players: [
          PlayerSpec(
            id: 'human',
            name: 'You',
            kind: PlayerKind.human,
            cardPredicates: [
              EngineTestHelper.numberCard(CardColour.red, 3),
              EngineTestHelper.numberCard(CardColour.blue, 4),
            ],
          ),
          PlayerSpec(
            id: 'cpu_1',
            name: 'CPU 1',
            kind: PlayerKind.cpu,
            cardPredicates: [
              EngineTestHelper.numberCard(CardColour.red, 5),
              EngineTestHelper.numberCard(CardColour.green, 6),
            ],
          ),
        ],
        topDiscardPredicate: EngineTestHelper.numberCard(CardColour.red, 9),
      );

      final engine = UnoGameEngine.fromState(
        state: state,
        clock: clock,
        unoWindowDuration: const Duration(milliseconds: 2500),
      );

      final card = engine.state.playerById('human')!.hand.first;
      final playRes = engine.submitAction(
        PlayCardAction(playerId: 'human', cardId: card.id),
      );
      expect(playRes.isAccepted, isTrue);
      expect(engine.state.unoWindow, isNotNull);
      expect(
        playRes.events.whereType<UnoDeclarationOpened>().length,
        equals(1),
      );

      // Even though turn is now cpu_1, human can still declare UNO within 2.5s!
      expect(engine.currentPlayerId, equals('cpu_1'));
      expect(
        engine.legalActionsForPlayer('human'),
        contains(const DeclareUnoAction(playerId: 'human')),
      );

      clock.advance(const Duration(milliseconds: 1500));
      final unoRes = engine.declareUno('human');
      expect(unoRes.isAccepted, isTrue);
      expect(engine.state.playerById('human')!.hasDeclaredUno, isTrue);
      expect(engine.state.unoWindow, isNull);
      expect(
        unoRes.events.whereType<UnoDeclared>().single.isAutomatic,
        isFalse,
      );

      // Advancing further and checking timeout does not penalize
      clock.advance(const Duration(seconds: 5));
      expect(engine.checkUnoTimeout(), isEmpty);
      expect(engine.state.playerById('human')!.cardCount, equals(1));
    });

    test('missing UNO window timeout adds 2 penalty cards, cannot execute twice, and rejects late declaration', () {
      final clock = FakeGameClock(DateTime.utc(2026, 1, 1, 12, 0, 0));
      final state = EngineTestHelper.buildCustomState(
        players: [
          PlayerSpec(
            id: 'human',
            name: 'You',
            kind: PlayerKind.human,
            cardPredicates: [
              EngineTestHelper.numberCard(CardColour.red, 3),
              EngineTestHelper.numberCard(CardColour.blue, 4),
            ],
          ),
          PlayerSpec(
            id: 'cpu_1',
            name: 'CPU 1',
            kind: PlayerKind.cpu,
            cardPredicates: [
              EngineTestHelper.numberCard(CardColour.red, 5),
              EngineTestHelper.numberCard(CardColour.green, 6),
            ],
          ),
        ],
        topDiscardPredicate: EngineTestHelper.numberCard(CardColour.red, 9),
      );

      final engine = UnoGameEngine.fromState(
        state: state,
        clock: clock,
        unoWindowDuration: const Duration(milliseconds: 2500),
      );

      final card = engine.state.playerById('human')!.hand.first;
      engine.submitAction(PlayCardAction(playerId: 'human', cardId: card.id));

      // Before expiry: checkUnoTimeout is a no-op
      clock.advance(const Duration(milliseconds: 2499));
      expect(engine.checkUnoTimeout(), isEmpty);

      // At expiry: adds 2 cards and emits UnoMissed
      clock.advance(const Duration(milliseconds: 1));
      final timeoutEvents = engine.checkUnoTimeout();
      expect(
        timeoutEvents.whereType<UnoMissed>().single.penaltyCardsDrawn,
        equals(2),
      );
      expect(engine.state.playerById('human')!.cardCount, equals(3));
      expect(engine.state.unoWindow, isNull);

      // Calling timeout again does NOT execute twice
      expect(engine.checkUnoTimeout(), isEmpty);
      expect(engine.state.playerById('human')!.cardCount, equals(3));

      // Late UNO declaration is rejected
      final lateUno = engine.declareUno('human');
      expect(lateUno.isRejected, isTrue);
      expect(lateUno.errorCode, equals(ActionErrorCode.noActiveUnoWindow));
    });

    test('declaring after clock expires but before checkUnoTimeout is rejected with unoWindowExpired', () {
      final clock = FakeGameClock();
      final state = EngineTestHelper.buildCustomState(
        players: [
          PlayerSpec(
            id: 'human',
            name: 'You',
            kind: PlayerKind.human,
            cardPredicates: [
              EngineTestHelper.numberCard(CardColour.red, 3),
              EngineTestHelper.numberCard(CardColour.blue, 4),
            ],
          ),
          PlayerSpec(
            id: 'cpu_1',
            name: 'CPU 1',
            kind: PlayerKind.cpu,
            cardPredicates: [
              EngineTestHelper.numberCard(CardColour.red, 5),
              EngineTestHelper.numberCard(CardColour.green, 6),
            ],
          ),
        ],
        topDiscardPredicate: EngineTestHelper.numberCard(CardColour.red, 9),
      );

      final engine = UnoGameEngine.fromState(
        state: state,
        clock: clock,
        unoWindowDuration: const Duration(milliseconds: 2500),
      );
      final card = engine.state.playerById('human')!.hand.first;
      engine.submitAction(PlayCardAction(playerId: 'human', cardId: card.id));

      clock.advance(const Duration(seconds: 3));
      final late = engine.declareUno('human');
      expect(late.isRejected, isTrue);
      expect(late.errorCode, equals(ActionErrorCode.unoWindowExpired));
    });

    test('CPU automatically declares UNO when reaching 1 card', () {
      final state = EngineTestHelper.buildCustomState(
        players: [
          PlayerSpec(
            id: 'human',
            name: 'You',
            kind: PlayerKind.human,
            cardPredicates: [
              EngineTestHelper.numberCard(CardColour.blue, 1),
              EngineTestHelper.numberCard(CardColour.green, 2),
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
        currentPlayerId: 'cpu_1',
      );

      final engine = UnoGameEngine.fromState(state: state);
      final res = engine.submitAction(
        PlayCardAction(
          playerId: 'cpu_1',
          cardId: engine.state.playerById('cpu_1')!.hand.first.id,
        ),
      );
      expect(res.isAccepted, isTrue);
      expect(engine.state.playerById('cpu_1')!.hasDeclaredUno, isTrue);
      expect(engine.state.unoWindow, isNull);
      final unoEvent = res.events.whereType<UnoDeclared>().single;
      expect(unoEvent.playerId, equals('cpu_1'));
      expect(unoEvent.isAutomatic, isTrue);
    });

    test('human playing final card while UNO window was open finishes immediately without missed-UNO delay', () {
      final clock = FakeGameClock();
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
              EngineTestHelper.numberCard(CardColour.red, 4),
            ],
          ),
          PlayerSpec(
            id: 'cpu_1',
            name: 'CPU 1',
            kind: PlayerKind.cpu,
            cardPredicates: [
              EngineTestHelper.numberCard(CardColour.blue, 1),
              EngineTestHelper.numberCard(CardColour.green, 2),
            ],
          ),
          PlayerSpec(
            id: 'cpu_2',
            name: 'CPU 2',
            kind: PlayerKind.cpu,
            cardPredicates: [
              EngineTestHelper.numberCard(CardColour.yellow, 3),
              EngineTestHelper.numberCard(CardColour.blue, 4),
            ],
          ),
        ],
        topDiscardPredicate: EngineTestHelper.numberCard(CardColour.red, 9),
      );

      final engine = UnoGameEngine.fromState(state: state, clock: clock);
      final hand = engine.state.playerById('human')!.hand;

      // Play Skip Everyone -> down to 1 card, UNO window opens, gets another turn
      engine.submitAction(
        PlayCardAction(playerId: 'human', cardId: hand[0].id),
      );
      expect(engine.state.unoWindow, isNotNull);

      // Immediately play final Red 4 at +500ms without pressing UNO
      clock.advance(const Duration(milliseconds: 500));
      final finishRes = engine.submitAction(
        PlayCardAction(playerId: 'human', cardId: hand[1].id),
      );
      expect(finishRes.isAccepted, isTrue);
      expect(engine.state.playerById('human')!.finishingPosition, equals(1));
      expect(engine.state.unoWindow, isNull);

      // Advancing past 3s does not penalize an already finished player
      clock.advance(const Duration(seconds: 5));
      expect(engine.checkUnoTimeout(), isEmpty);
      expect(engine.state.playerById('human')!.cardCount, equals(0));
    });
  });
}
