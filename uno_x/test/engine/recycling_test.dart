import 'package:flutter_test/flutter_test.dart';
import 'package:uno_x/engine/uno_x_engine.dart';

void main() {
  group('Draw Pile Recycling & Unresolved Insufficient Cards', () {
    test('recycles discard pile except top card deterministically while preserving active state', () {
      // Build a custom state where drawPile is empty, discardPile has 106 cards,
      // and a +2 challenge of 4 is pending on cpu_1.
      final fullDeck = DeckBuilder.buildStandardDeck();
      final p1Hand = fullDeck.sublist(0, 5);
      final p2Hand = fullDeck.sublist(5, 10);
      final topPlusTwo = fullDeck.firstWhere(
        (c) => c.type == CardType.drawTwo && c.colour == CardColour.blue,
      );
      final cleanBeneath = fullDeck
          .where(
            (c) =>
                !p1Hand.contains(c) &&
                !p2Hand.contains(c) &&
                c.id != topPlusTwo.id,
          )
          .toList();

      final state = GameState(
        players: [
          Player(
            id: 'human',
            name: 'You',
            kind: PlayerKind.human,
            hand: p1Hand,
          ),
          Player(
            id: 'cpu_1',
            name: 'CPU 1',
            kind: PlayerKind.cpu,
            hand: p2Hand,
          ),
        ],
        drawPile: const [], // EMPTY draw pile!
        discardPile: [...cleanBeneath, topPlusTwo],
        activeColour: CardColour.blue,
        direction: TurnDirection.counterClockwise,
        currentPlayerId: 'cpu_1',
        phase: GamePhase.awaitingPlusTwoDecision,
        turnNumber: 4,
        pendingPlusTwoPenalty: 4,
      );

      expect(GameInvariants.check(state).isValid, isTrue);

      final engine = UnoGameEngine.fromState(
        state: state,
        randomSource: SeededRandomSource(123),
      );

      final res = engine.submitAction(
        const AcceptPlusTwoPenaltyAction(playerId: 'cpu_1'),
      );
      expect(res.isAccepted, isTrue);
      expect(res.events.whereType<DrawPileRecycled>().length, equals(1));
      final recycleEvent = res.events.whereType<DrawPileRecycled>().single;
      expect(recycleEvent.preservedTopDiscardId, equals(topPlusTwo.id));
      expect(recycleEvent.recycledCardCount, equals(cleanBeneath.length));

      // Top discard preserved, rotation preserved, colour preserved, 4 drawn!
      expect(engine.state.topDiscard, equals(topPlusTwo));
      expect(engine.state.discardPile.length, equals(1));
      expect(engine.state.drawPile.length, equals(cleanBeneath.length - 4));
      expect(engine.state.playerById('cpu_1')!.cardCount, equals(9)); // 5 + 4
      expect(engine.state.direction, equals(TurnDirection.counterClockwise));
      expect(engine.state.activeColour, equals(CardColour.blue));
      expect(engine.state.pendingPlusTwoPenalty, equals(0));
      expect(GameInvariants.check(engine.state).isValid, isTrue);
    });

    test('preserves pending +4 state and draws remaining drawPile before recycling mid-draw', () {
      final fullDeck = DeckBuilder.buildStandardDeck();
      final p1Hand = [
        fullDeck.firstWhere((c) => c.type == CardType.wildDrawFour),
        fullDeck.firstWhere((c) => c.type == CardType.number),
      ];
      final p2Hand = fullDeck
          .where((c) => !p1Hand.contains(c) && c.type == CardType.number)
          .take(3)
          .toList();
      final used = {...p1Hand, ...p2Hand};
      final remaining = fullDeck.where((c) => !used.contains(c)).toList();
      final drawPile = remaining.sublist(
        0,
        2,
      ); // Only 2 cards left in drawPile!
      final discardPile = remaining.sublist(2); // 109 cards in discardPile

      final state = GameState(
        players: [
          Player(
            id: 'human',
            name: 'You',
            kind: PlayerKind.human,
            hand: p1Hand,
          ),
          Player(
            id: 'cpu_1',
            name: 'CPU 1',
            kind: PlayerKind.cpu,
            hand: p2Hand,
          ),
          Player(
            id: 'cpu_2',
            name: 'CPU 2',
            kind: PlayerKind.cpu,
            hand: const [],
            finishingPosition: 1,
          ),
        ],
        drawPile: drawPile,
        discardPile: discardPile,
        activeColour: CardColour.red,
        direction: TurnDirection.clockwise,
        currentPlayerId: 'human',
        phase: GamePhase.awaitingPlayerAction,
        turnNumber: 1,
        finishedOrder: const ['cpu_2'],
      );
      expect(GameInvariants.check(state).isValid, isTrue);

      final engine = UnoGameEngine.fromState(
        state: state,
        randomSource: SeededRandomSource(44),
      );
      engine.submitAction(
        PlayCardAction(playerId: 'human', cardId: p1Hand.first.id),
      );
      final colourRes = engine.chooseWildColour('human', CardColour.yellow);
      expect(colourRes.isAccepted, isTrue);
      expect(colourRes.events.whereType<DrawPileRecycled>().length, equals(1));
      expect(engine.state.playerById('cpu_1')!.cardCount, equals(7)); // 3 + 4
      expect(engine.state.activeColour, equals(CardColour.yellow));
      expect(GameInvariants.check(engine.state).isValid, isTrue);
    });

    test('insufficient recyclable cards returns controlled unresolved result without corrupting state', () {
      // Put 113 cards in players' hands, 1 card in drawPile, 2 cards in discardPile
      // (so only 1 + 1 = 2 cards are obtainable), then request a +4 penalty!
      final fullDeck = DeckBuilder.buildStandardDeck();
      final wild4 = fullDeck.firstWhere((c) => c.type == CardType.wildDrawFour);
      final others = fullDeck.where((c) => c.id != wild4.id).toList();

      final p1Hand = [wild4, ...others.sublist(0, 59)]; // 60 cards
      final p2Hand = others.sublist(59, 112); // 53 cards
      final drawPile = [others[112]]; // 1 card
      final discardPile = [others[113], others[114]]; // 2 cards (1 recyclable)

      final state = GameState(
        players: [
          Player(
            id: 'human',
            name: 'You',
            kind: PlayerKind.human,
            hand: p1Hand,
          ),
          Player(
            id: 'cpu_1',
            name: 'CPU 1',
            kind: PlayerKind.cpu,
            hand: p2Hand,
          ),
        ],
        drawPile: drawPile,
        discardPile: discardPile,
        activeColour: CardColour.red,
        direction: TurnDirection.clockwise,
        currentPlayerId: 'human',
        phase: GamePhase.awaitingPlayerAction,
        turnNumber: 1,
      );
      expect(GameInvariants.check(state).isValid, isTrue);

      final engine = UnoGameEngine.fromState(state: state);
      // Playing Wild +4 places it on discardPile -> 3 cards in discard (2 recyclable) + 1 drawPile = 3 available (< 4).
      engine.submitAction(PlayCardAction(playerId: 'human', cardId: wild4.id));

      final snapshotBeforeColour = engine.state;
      final res = engine.chooseWildColour('human', CardColour.green);

      expect(res.isUnresolvedCondition, isTrue);
      expect(res.errorCode, equals(ActionErrorCode.insufficientCardsForDraw));
      expect(
        res.events.whereType<InsufficientPenaltyCards>().length,
        equals(1),
      );
      final insufficient = res.events
          .whereType<InsufficientPenaltyCards>()
          .single;
      expect(insufficient.requestedCount, equals(4));
      expect(insufficient.availableCount, equals(3));

      // State is preserved intact and 116-card invariant still holds!
      expect(engine.state.phase, equals(snapshotBeforeColour.phase));
      expect(engine.state.drawPile.length, equals(1));
      expect(engine.state.discardPile.length, equals(3));
      expect(engine.state.playerById('cpu_1')!.cardCount, equals(53));
      expect(GameInvariants.check(engine.state).isValid, isTrue);
    });
  });
}
