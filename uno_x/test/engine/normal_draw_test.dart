import 'package:flutter_test/flutter_test.dart';
import 'package:uno_x/engine/uno_x_engine.dart';

import 'test_helpers.dart';

void main() {
  group('Normal Draw Rules (Case A and Case B)', () {
    test('Case A: no playable card -> draw playable card -> can play ONLY drawn card', () {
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
              EngineTestHelper.numberCard(CardColour.yellow, 4),
              EngineTestHelper.numberCard(CardColour.blue, 4),
            ],
          ),
        ],
        topDiscardPredicate: EngineTestHelper.numberCard(CardColour.red, 9),
        topOfDrawPilePredicates: [
          EngineTestHelper.numberCard(CardColour.red, 7),
        ],
      );

      final engine = UnoGameEngine.fromState(state: state);
      final initialBlue2 = engine.state.playerById('human')!.hand.first;

      final drawRes = engine.submitAction(
        const DrawCardAction(playerId: 'human'),
      );
      expect(drawRes.isAccepted, isTrue);
      expect(engine.state.phase, equals(GamePhase.awaitingNormalDrawDecision));
      expect(engine.currentPlayerId, equals('human'));

      final drawnId = engine.state.pendingNormalDrawnCardId!;
      final legal = engine.legalActionsForCurrentPlayer();
      expect(legal.whereType<PlayCardAction>(), isEmpty);
      expect(legal.whereType<PlayDrawnCardAction>().length, equals(1));
      expect(legal.whereType<KeepDrawnCardAction>().length, equals(1));

      // Trying to play previously held card or PlayCardAction is rejected
      final badPlay = engine.submitAction(
        PlayDrawnCardAction(playerId: 'human', cardId: initialBlue2.id),
      );
      expect(badPlay.isRejected, isTrue);
      expect(
        badPlay.errorCode,
        equals(ActionErrorCode.onlyNewlyDrawnCardPlayable),
      );

      final badNormalPlay = engine.submitAction(
        PlayCardAction(playerId: 'human', cardId: initialBlue2.id),
      );
      expect(badNormalPlay.isRejected, isTrue);
      expect(
        badNormalPlay.errorCode,
        equals(ActionErrorCode.invalidPhaseForAction),
      );

      // Playing the newly drawn Red 7 succeeds and passes turn to cpu_1
      final playDrawn = engine.submitAction(
        PlayDrawnCardAction(playerId: 'human', cardId: drawnId),
      );
      expect(playDrawn.isAccepted, isTrue);
      expect(engine.state.topDiscard.id, equals(drawnId));
      expect(engine.currentPlayerId, equals('cpu_1'));
      expect(engine.state.phase, equals(GamePhase.awaitingPlayerAction));
      expect(GameInvariants.check(engine.state).isValid, isTrue);
    });

    test('Case A: newly drawn playable card can be kept and ends turn', () {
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
              EngineTestHelper.numberCard(CardColour.yellow, 4),
              EngineTestHelper.numberCard(CardColour.blue, 4),
            ],
          ),
        ],
        topDiscardPredicate: EngineTestHelper.numberCard(CardColour.red, 9),
        topOfDrawPilePredicates: [
          EngineTestHelper.numberCard(CardColour.red, 7),
        ],
      );

      final engine = UnoGameEngine.fromState(state: state);
      engine.submitAction(const DrawCardAction(playerId: 'human'));
      expect(engine.state.phase, equals(GamePhase.awaitingNormalDrawDecision));

      final keepRes = engine.submitAction(
        const KeepDrawnCardAction(playerId: 'human'),
      );
      expect(keepRes.isAccepted, isTrue);
      expect(engine.state.playerById('human')!.cardCount, equals(3));
      expect(engine.currentPlayerId, equals('cpu_1'));
      expect(engine.state.phase, equals(GamePhase.awaitingPlayerAction));
      expect(engine.state.pendingNormalDrawnCardId, isNull);
    });

    test(
      'Case A: newly drawn unplayable card is kept automatically and ends turn',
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
                EngineTestHelper.numberCard(CardColour.yellow, 4),
                EngineTestHelper.numberCard(CardColour.blue, 4),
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
        expect(drawRes.isAccepted, isTrue);
        expect(engine.state.playerById('human')!.cardCount, equals(3));
        expect(engine.currentPlayerId, equals('cpu_1'));
        expect(engine.state.phase, equals(GamePhase.awaitingPlayerAction));
        expect(drawRes.events.whereType<DrawnCardPlayable>(), isEmpty);
      },
    );

    test('Case B: player WITH a playable card draws 1, keeps it, and turn ends immediately', () {
      final state = EngineTestHelper.buildCustomState(
        players: [
          PlayerSpec(
            id: 'human',
            name: 'You',
            kind: PlayerKind.human,
            cardPredicates: [
              EngineTestHelper.numberCard(CardColour.red, 2), // playable!
              EngineTestHelper.numberCard(CardColour.green, 3),
            ],
          ),
          PlayerSpec(
            id: 'cpu_1',
            name: 'CPU 1',
            kind: PlayerKind.cpu,
            cardPredicates: [
              EngineTestHelper.numberCard(CardColour.yellow, 4),
              EngineTestHelper.numberCard(CardColour.blue, 4),
            ],
          ),
        ],
        topDiscardPredicate: EngineTestHelper.numberCard(CardColour.red, 9),
        topOfDrawPilePredicates: [
          EngineTestHelper.numberCard(CardColour.red, 7), // even if playable!
        ],
      );

      final engine = UnoGameEngine.fromState(state: state);
      final drawRes = engine.submitAction(
        const DrawCardAction(playerId: 'human'),
      );
      expect(drawRes.isAccepted, isTrue);
      expect(engine.state.playerById('human')!.cardCount, equals(3));
      expect(engine.currentPlayerId, equals('cpu_1'));
      expect(engine.state.phase, equals(GamePhase.awaitingPlayerAction));
      expect(drawRes.events.whereType<DrawnCardPlayable>(), isEmpty);
    });

    test('cannot draw normally while a +2 or Wild decision is pending', () {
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
              EngineTestHelper.numberCard(CardColour.yellow, 4),
              EngineTestHelper.numberCard(CardColour.blue, 4),
            ],
          ),
        ],
        topDiscardPredicate: EngineTestHelper.actionCard(
          CardColour.red,
          CardType.drawTwo,
        ),
        phase: GamePhase.awaitingPlusTwoDecision,
        pendingPlusTwoPenalty: 2,
      );

      final engine = UnoGameEngine.fromState(state: state);
      final res = engine.submitAction(const DrawCardAction(playerId: 'human'));
      expect(res.isRejected, isTrue);
      expect(res.errorCode, equals(ActionErrorCode.invalidPhaseForAction));
    });
  });
}
