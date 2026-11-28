import 'package:flutter_test/flutter_test.dart';
import 'package:uno_x/engine/uno_x_engine.dart';

import 'test_helpers.dart';

void main() {
  group('Flexible +2 Stacking & Last-Chance Draw', () {
    test('any colour +2 stacks across colours, adds +2 each, and accept draws exact total', () {
      final state = EngineTestHelper.buildCustomState(
        players: [
          PlayerSpec(
            id: 'human',
            name: 'You',
            kind: PlayerKind.human,
            cardPredicates: [
              EngineTestHelper.actionCard(CardColour.red, CardType.drawTwo),
              EngineTestHelper.numberCard(CardColour.red, 1),
            ],
          ),
          PlayerSpec(
            id: 'cpu_1',
            name: 'CPU 1',
            kind: PlayerKind.cpu,
            cardPredicates: [
              EngineTestHelper.actionCard(CardColour.blue, CardType.drawTwo),
              EngineTestHelper.numberCard(CardColour.blue, 2),
            ],
          ),
          PlayerSpec(
            id: 'cpu_2',
            name: 'CPU 2',
            kind: PlayerKind.cpu,
            cardPredicates: [
              EngineTestHelper.actionCard(CardColour.green, CardType.drawTwo),
              EngineTestHelper.numberCard(CardColour.green, 3),
            ],
          ),
          PlayerSpec(
            id: 'cpu_3',
            name: 'CPU 3',
            kind: PlayerKind.cpu,
            cardPredicates: [
              EngineTestHelper.numberCard(CardColour.yellow, 4),
              EngineTestHelper.numberCard(CardColour.yellow, 5),
            ],
          ),
        ],
        topDiscardPredicate: EngineTestHelper.numberCard(CardColour.red, 9),
      );

      final engine = UnoGameEngine.fromState(state: state);

      // Human plays Red +2 -> penalty 2 on cpu_1
      engine.submitAction(
        PlayCardAction(
          playerId: 'human',
          cardId: engine.state.playerById('human')!.hand.first.id,
        ),
      );
      expect(engine.state.pendingPlusTwoPenalty, equals(2));
      expect(engine.currentPlayerId, equals('cpu_1'));
      expect(engine.state.phase, equals(GamePhase.awaitingPlusTwoDecision));

      // CPU 1 stacks Blue +2 -> penalty 4 on cpu_2
      engine.submitAction(
        PlayHeldPlusTwoAction(
          playerId: 'cpu_1',
          cardId: engine.state.playerById('cpu_1')!.hand.first.id,
        ),
      );
      expect(engine.state.pendingPlusTwoPenalty, equals(4));
      expect(engine.state.activeColour, equals(CardColour.blue));
      expect(engine.currentPlayerId, equals('cpu_2'));

      // CPU 2 stacks Green +2 -> penalty 6 on cpu_3
      engine.submitAction(
        PlayHeldPlusTwoAction(
          playerId: 'cpu_2',
          cardId: engine.state.playerById('cpu_2')!.hand.first.id,
        ),
      );
      expect(engine.state.pendingPlusTwoPenalty, equals(6));
      expect(engine.state.activeColour, equals(CardColour.green));
      expect(engine.currentPlayerId, equals('cpu_3'));

      // CPU 3 has no +2 in legalActions
      final cpu3Legal = engine.legalActionsForCurrentPlayer();
      expect(cpu3Legal.whereType<PlayHeldPlusTwoAction>(), isEmpty);
      expect(
        cpu3Legal.whereType<AcceptPlusTwoPenaltyAction>().length,
        equals(1),
      );
      expect(cpu3Legal.whereType<LastChanceDrawAction>().length, equals(1));

      // CPU 3 accepts 6 penalty cards and is skipped -> turn passes to human
      final acceptRes = engine.submitAction(
        const AcceptPlusTwoPenaltyAction(playerId: 'cpu_3'),
      );
      expect(acceptRes.isAccepted, isTrue);
      expect(engine.state.playerById('cpu_3')!.cardCount, equals(8)); // 2 + 6
      expect(engine.state.pendingPlusTwoPenalty, equals(0));
      expect(engine.state.phase, equals(GamePhase.awaitingPlayerAction));
      expect(engine.currentPlayerId, equals('human'));
      expect(GameInvariants.check(engine.state).isValid, isTrue);
    });

    test('Last Chance Draw allowed even with held +2; non-+2 keeps card + full penalty and skips', () {
      final state = EngineTestHelper.buildCustomState(
        players: [
          PlayerSpec(
            id: 'human',
            name: 'You',
            kind: PlayerKind.human,
            cardPredicates: [
              // Holds a +2, yet still allowed to choose LastChanceDrawAction!
              EngineTestHelper.actionCard(CardColour.blue, CardType.drawTwo),
              EngineTestHelper.numberCard(CardColour.red, 1),
            ],
          ),
          PlayerSpec(
            id: 'cpu_1',
            name: 'CPU 1',
            kind: PlayerKind.cpu,
            cardPredicates: [
              EngineTestHelper.numberCard(CardColour.yellow, 4),
              EngineTestHelper.numberCard(CardColour.green, 5),
            ],
          ),
        ],
        topDiscardPredicate: EngineTestHelper.actionCard(
          CardColour.red,
          CardType.drawTwo,
        ),
        phase: GamePhase.awaitingPlusTwoDecision,
        pendingPlusTwoPenalty: 6,
        topOfDrawPilePredicates: [
          EngineTestHelper.numberCard(CardColour.yellow, 8), // non-+2
        ],
      );

      final engine = UnoGameEngine.fromState(state: state);
      final legal = engine.legalActionsForCurrentPlayer();
      expect(legal.whereType<PlayHeldPlusTwoAction>().length, equals(1));
      expect(legal.whereType<LastChanceDrawAction>().length, equals(1));

      final res = engine.submitAction(
        const LastChanceDrawAction(playerId: 'human'),
      );
      expect(res.isAccepted, isTrue);
      // 2 initial + 1 drawn non-+2 + 6 penalty = 9 cards
      expect(engine.state.playerById('human')!.cardCount, equals(9));
      expect(engine.state.pendingPlusTwoPenalty, equals(0));
      expect(engine.currentPlayerId, equals('cpu_1'));
      expect(engine.state.phase, equals(GamePhase.awaitingPlayerAction));
      expect(GameInvariants.check(engine.state).isValid, isTrue);
    });

    test(
      'Last Chance Draw revealing +2 offers PLAY and KEEP without forcing PLAY',
      () {
        GameState makeState() => EngineTestHelper.buildCustomState(
          players: [
            PlayerSpec(
              id: 'human',
              name: 'You',
              kind: PlayerKind.human,
              cardPredicates: [
                EngineTestHelper.numberCard(CardColour.red, 1),
                EngineTestHelper.numberCard(CardColour.red, 2),
              ],
            ),
            PlayerSpec(
              id: 'cpu_1',
              name: 'CPU 1',
              kind: PlayerKind.cpu,
              cardPredicates: [
                EngineTestHelper.numberCard(CardColour.yellow, 4),
                EngineTestHelper.numberCard(CardColour.green, 5),
              ],
            ),
          ],
          topDiscardPredicate: EngineTestHelper.actionCard(
            CardColour.red,
            CardType.drawTwo,
          ),
          phase: GamePhase.awaitingPlusTwoDecision,
          pendingPlusTwoPenalty: 6,
          topOfDrawPilePredicates: [
            EngineTestHelper.actionCard(CardColour.yellow, CardType.drawTwo),
          ],
        );

        // Branch 1: PLAY drawn +2
        final playEngine = UnoGameEngine.fromState(state: makeState());
        final drawRes1 = playEngine.submitAction(
          const LastChanceDrawAction(playerId: 'human'),
        );
        expect(drawRes1.isAccepted, isTrue);
        expect(
          playEngine.state.phase,
          equals(GamePhase.awaitingLastChancePlusTwoDecision),
        );
        expect(playEngine.legalActionsForCurrentPlayer().length, equals(2));

        final playRes = playEngine.submitAction(
          const PlayLastChancePlusTwoAction(playerId: 'human'),
        );
        expect(playRes.isAccepted, isTrue);
        expect(playEngine.state.playerById('human')!.cardCount, equals(2));
        expect(playEngine.state.pendingPlusTwoPenalty, equals(8));
        expect(playEngine.state.activeColour, equals(CardColour.yellow));
        expect(playEngine.currentPlayerId, equals('cpu_1'));
        expect(
          playEngine.state.phase,
          equals(GamePhase.awaitingPlusTwoDecision),
        );
        expect(GameInvariants.check(playEngine.state).isValid, isTrue);

        // Branch 2: KEEP drawn +2 and accept accumulated 6 penalty
        final keepEngine = UnoGameEngine.fromState(state: makeState());
        keepEngine.submitAction(const LastChanceDrawAction(playerId: 'human'));
        final keepRes = keepEngine.submitAction(
          const KeepLastChancePlusTwoAndAcceptAction(playerId: 'human'),
        );
        expect(keepRes.isAccepted, isTrue);
        // 2 initial + 1 kept +2 + 6 penalty = 9 cards
        expect(keepEngine.state.playerById('human')!.cardCount, equals(9));
        expect(keepEngine.state.pendingPlusTwoPenalty, equals(0));
        expect(keepEngine.currentPlayerId, equals('cpu_1'));
        expect(keepEngine.state.phase, equals(GamePhase.awaitingPlayerAction));
        expect(GameInvariants.check(keepEngine.state).isValid, isTrue);
      },
    );

    test('finishing by playing final +2 during stack awards position and passes challenge to next active player', () {
      final state = EngineTestHelper.buildCustomState(
        players: [
          PlayerSpec(
            id: 'human',
            name: 'You',
            kind: PlayerKind.human,
            cardPredicates: [
              EngineTestHelper.actionCard(CardColour.green, CardType.drawTwo),
            ],
          ),
          PlayerSpec(
            id: 'cpu_1',
            name: 'CPU 1',
            kind: PlayerKind.cpu,
            cardPredicates: [],
            finishingPosition: 1, // already finished!
          ),
          PlayerSpec(
            id: 'cpu_2',
            name: 'CPU 2',
            kind: PlayerKind.cpu,
            cardPredicates: [
              EngineTestHelper.actionCard(CardColour.yellow, CardType.drawTwo),
              EngineTestHelper.numberCard(CardColour.blue, 2),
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
        topDiscardPredicate: EngineTestHelper.actionCard(
          CardColour.red,
          CardType.drawTwo,
        ),
        phase: GamePhase.awaitingPlusTwoDecision,
        pendingPlusTwoPenalty: 2,
        finishedOrder: const ['cpu_1'],
      );

      final engine = UnoGameEngine.fromState(state: state);
      final finalPlus2 = engine.state.playerById('human')!.hand.single;

      final res = engine.submitAction(
        PlayHeldPlusTwoAction(playerId: 'human', cardId: finalPlus2.id),
      );
      expect(res.isAccepted, isTrue);
      expect(engine.state.playerById('human')!.finishingPosition, equals(2));
      expect(engine.finishedPlayerIds, equals(['cpu_1', 'human']));
      expect(engine.state.pendingPlusTwoPenalty, equals(4));
      // Finished cpu_1 was skipped; active cpu_2 receives the +4 challenge!
      expect(engine.currentPlayerId, equals('cpu_2'));
      expect(engine.state.phase, equals(GamePhase.awaitingPlusTwoDecision));
      expect(engine.isSpectatorEligible, isTrue);

      // cpu_2 stacks Yellow +2 -> passes to cpu_3 (NOT finished human or cpu_1)
      final cpu2Plus2 = engine.state.playerById('cpu_2')!.hand.first;
      final res2 = engine.submitAction(
        PlayHeldPlusTwoAction(playerId: 'cpu_2', cardId: cpu2Plus2.id),
      );
      expect(res2.isAccepted, isTrue);
      expect(engine.state.pendingPlusTwoPenalty, equals(6));
      expect(engine.currentPlayerId, equals('cpu_3'));
      expect(GameInvariants.check(engine.state).isValid, isTrue);
    });
  });
}
