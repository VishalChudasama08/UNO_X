import 'package:flutter_test/flutter_test.dart';
import 'package:uno_x/engine/uno_x_engine.dart';

import 'test_helpers.dart';

void main() {
  group('Finishing Order, Continuation & Spectator Eligibility', () {
    test('tracks 1st, 2nd, 3rd positions, removes finishers, enables spectator, and ends game', () {
      final state = EngineTestHelper.buildCustomState(
        players: [
          PlayerSpec(
            id: 'human',
            name: 'You',
            kind: PlayerKind.human,
            cardPredicates: [EngineTestHelper.numberCard(CardColour.red, 1)],
          ),
          PlayerSpec(
            id: 'cpu_1',
            name: 'CPU 1',
            kind: PlayerKind.cpu,
            cardPredicates: [EngineTestHelper.numberCard(CardColour.red, 2)],
          ),
          PlayerSpec(
            id: 'cpu_2',
            name: 'CPU 2',
            kind: PlayerKind.cpu,
            cardPredicates: [
              EngineTestHelper.numberCard(CardColour.red, 3),
              EngineTestHelper.numberCard(CardColour.blue, 3),
            ],
          ),
        ],
        topDiscardPredicate: EngineTestHelper.numberCard(CardColour.red, 9),
      );

      final engine = UnoGameEngine.fromState(state: state);

      // Human finishes 1st while 2 CPUs remain -> SpectatorEligible!
      final r1 = engine.submitAction(
        PlayCardAction(
          playerId: 'human',
          cardId: engine.state.playerById('human')!.hand.single.id,
        ),
      );
      expect(r1.isAccepted, isTrue);
      expect(engine.finishedPlayerIds, equals(['human']));
      expect(engine.state.playerById('human')!.finishingPosition, equals(1));
      expect(engine.isHumanFinished, isTrue);
      expect(engine.isSpectatorEligible, isTrue);
      expect(engine.isGameComplete, isFalse);
      expect(r1.events.whereType<SpectatorEligible>().length, equals(1));

      // Finished human cannot act anymore
      final badHuman = engine.submitAction(
        const DrawCardAction(playerId: 'human'),
      );
      expect(badHuman.isRejected, isTrue);
      expect(badHuman.errorCode, equals(ActionErrorCode.playerAlreadyFinished));

      // CPU 1 finishes 2nd -> only CPU 2 remains -> CPU 2 auto-finishes 3rd and game ends!
      final r2 = engine.submitAction(
        PlayCardAction(
          playerId: 'cpu_1',
          cardId: engine.state.playerById('cpu_1')!.hand.single.id,
        ),
      );
      expect(r2.isAccepted, isTrue);
      expect(engine.isGameComplete, isTrue);
      expect(engine.isSpectatorEligible, isFalse);
      expect(engine.finishedPlayerIds, equals(['human', 'cpu_1', 'cpu_2']));
      expect(engine.state.playerById('cpu_1')!.finishingPosition, equals(2));
      expect(engine.state.playerById('cpu_2')!.finishingPosition, equals(3));
      expect(engine.currentPlayerId, isNull);
      expect(
        r2.events.whereType<GameFinished>().single.finishingOrder,
        equals(['human', 'cpu_1', 'cpu_2']),
      );
      expect(GameInvariants.check(engine.state).isValid, isTrue);
    });

    test('PlayerPerspectiveSnapshot hides opponents private hands while preserving card counts', () {
      final engine = UnoGameEngine.start(
        config: GameConfig.standard(cpuCount: 2),
        randomSource: SeededRandomSource(77),
        clock: FakeGameClock(),
      );

      final humanSnap = engine.humanSnapshot()!;
      expect(humanSnap.viewerPlayerId, equals('human'));
      expect(humanSnap.viewerHand.length, equals(7));
      expect(humanSnap.players.length, equals(3));
      expect(
        humanSnap.previousDiscard,
        equals(
          engine.state.discardPile.length >= 2
              ? engine.state.discardPile[engine.state.discardPile.length - 2]
              : null,
        ),
      );
      for (final summary in humanSnap.players) {
        expect(summary.cardCount, equals(7));
      }

      // Events must not expose CPU drawn cards
      final cpuState = EngineTestHelper.buildCustomState(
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
            cardPredicates: [
              EngineTestHelper.numberCard(CardColour.green, 3),
              EngineTestHelper.numberCard(CardColour.yellow, 4),
            ],
          ),
        ],
        topDiscardPredicate: EngineTestHelper.numberCard(CardColour.red, 9),
        currentPlayerId: 'cpu_1',
      );
      final cpuEngine = UnoGameEngine.fromState(state: cpuState);
      final drawRes = cpuEngine.submitAction(
        const DrawCardAction(playerId: 'cpu_1'),
      );
      final drawnEvent = drawRes.events.whereType<CardDrawn>().single;
      expect(drawnEvent.playerId, equals('cpu_1'));
      expect(drawnEvent.count, equals(1));
      expect(drawnEvent.visibleCard, isNull);
    });
  });
}
