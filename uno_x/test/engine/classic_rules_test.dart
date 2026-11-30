import 'package:flutter_test/flutter_test.dart';
import 'package:uno_x/cpu/uno_x_cpu.dart';
import 'package:uno_x/engine/uno_x_engine.dart';

void main() {
  group('ClassicDeckBuilder (108-card Classic deck)', () {
    test('contains exact 108-card Classic distribution and zero skipEveryone', () {
      final deck = ClassicDeckBuilder.buildClassicDeck();
      expect(deck.length, equals(108));
      expect(deck.where((c) => c.type == CardType.skipEveryone), isEmpty);
      expect(deck.where((c) => c.type == CardType.number).length, equals(76));
      expect(deck.where((c) => c.type == CardType.skip).length, equals(8));
      expect(deck.where((c) => c.type == CardType.reverse).length, equals(8));
      expect(deck.where((c) => c.type == CardType.drawTwo).length, equals(8));
      expect(deck.where((c) => c.type == CardType.wild).length, equals(4));
      expect(
        deck.where((c) => c.type == CardType.wildDrawFour).length,
        equals(4),
      );
      expect(deck.map((c) => c.id).toSet().length, equals(108));
    });
  });

  group('ClassicGameEngine — Q1 Opening Card, Q2 Wild+4, Q3 Draw, Q4 UNO, Scoring', () {
    ClassicGameEngine findSeededEngine({
      required bool Function(ClassicGameEngine engine) predicate,
      int cpuCount = 3,
      int goalPoints = 100,
      FakeGameClock? clock,
    }) {
      for (var seed = 0; seed < 400; seed++) {
        final engine = ClassicGameEngine.start(
          config: GameConfig.standard(cpuCount: cpuCount),
          goalPoints: goalPoints,
          randomSource: SeededRandomSource(seed),
          clock: clock,
        );
        if (predicate(engine)) return engine;
        engine.dispose();
      }
      fail('No seed in 0..399 matched opening predicate.');
    }

    test('Q1: excludes Wild Draw Four as opening discard across 100 seeds', () {
      for (var seed = 0; seed < 100; seed++) {
        final engine = ClassicGameEngine.start(
          config: GameConfig.standard(cpuCount: 3),
          randomSource: SeededRandomSource(seed),
        );
        expect(
          engine.state.topDiscard.type,
          isNot(equals(CardType.wildDrawFour)),
        );
        engine.dispose();
      }
    });

    test('Q1: opening Skip skips Player 0 so cpu_1 opens', () {
      final engine = findSeededEngine(
        predicate: (e) => e.state.topDiscard.type == CardType.skip,
      );
      expect(engine.currentPlayerId, equals('cpu_1'));
      expect(engine.state.phase, equals(GamePhase.awaitingPlayerAction));
      engine.dispose();
    });

    test('Q1: opening Reverse flips direction and cpu_3 opens in 4p', () {
      final engine = findSeededEngine(
        predicate: (e) => e.state.topDiscard.type == CardType.reverse,
      );
      expect(engine.state.direction, equals(TurnDirection.counterClockwise));
      expect(engine.currentPlayerId, equals('cpu_3'));
      engine.dispose();
    });

    test('Q1: opening Draw Two deals 2 cards to human (9 total) and starts on cpu_1', () {
      final engine = findSeededEngine(
        predicate: (e) => e.state.topDiscard.type == CardType.drawTwo,
      );
      final human = engine.state.playerById('human')!;
      expect(human.cardCount, equals(9));
      expect(engine.currentPlayerId, equals('cpu_1'));
      engine.dispose();
    });

    test('Q1: opening Wild prompts human to pick colour then human plays Turn 1', () {
      final engine = findSeededEngine(
        predicate: (e) => e.state.topDiscard.type == CardType.wild,
      );
      expect(engine.state.phase, equals(GamePhase.awaitingWildColour));
      expect(engine.currentPlayerId, equals('human'));

      final res = engine.chooseWildColour('human', CardColour.blue);
      expect(res.isAccepted, isTrue);
      expect(engine.state.activeColour, equals(CardColour.blue));
      expect(engine.currentPlayerId, equals('human'));
      expect(engine.state.phase, equals(GamePhase.awaitingPlayerAction));
      engine.dispose();
    });

    test('Q2 & Q3: Wild +4 is playable anytime; Draw is forbidden when holding playable card', () {
      final engine = findSeededEngine(
        predicate: (e) {
          if (e.state.phase != GamePhase.awaitingPlayerAction ||
              e.currentPlayerId != 'human') {
            return false;
          }
          final hand = e.state.playerById('human')!.hand;
          final hasWild4 = hand.any((c) => c.type == CardType.wildDrawFour);
          final hasNormalPlayable = hand.any(
            (c) =>
                !c.type.isWild &&
                CardMatcher.isNormallyPlayable(
                  candidate: c,
                  topDiscard: e.state.topDiscard,
                  activeColour: e.state.activeColour,
                ),
          );
          return hasWild4 && hasNormalPlayable;
        },
      );

      final hand = engine.state.playerById('human')!.hand;
      final wild4 = hand.firstWhere((c) => c.type == CardType.wildDrawFour);
      final legal = engine.legalActionsForCurrentPlayer();

      // Q3: No DrawCardAction because player has playable cards.
      expect(legal.whereType<DrawCardAction>(), isEmpty);
      expect(
        engine.submitAction(DrawCardAction(playerId: 'human')).isRejected,
        isTrue,
      );

      // Q2: Wild +4 is legal even while holding another matching card.
      expect(
        legal.whereType<PlayCardAction>().any((a) => a.cardId == wild4.id),
        isTrue,
      );
      final playRes = engine.submitAction(
        PlayCardAction(playerId: 'human', cardId: wild4.id),
      );
      expect(playRes.isAccepted, isTrue);
      expect(engine.state.phase, equals(GamePhase.awaitingWildColour));

      final colourRes = engine.chooseWildColour('human', CardColour.green);
      expect(colourRes.isAccepted, isTrue);
      // cpu_1 received +4 (11 cards total) and was skipped -> cpu_2's turn.
      expect(engine.state.playerById('cpu_1')!.cardCount, equals(11));
      expect(engine.currentPlayerId, equals('cpu_2'));
      engine.dispose();
    });

    test('Q3: drawing a playable card forces PlayDrawnCardAction with NO KeepDrawnCardAction', () {
      final engine = findSeededEngine(
        predicate: (e) {
          if (e.state.phase != GamePhase.awaitingPlayerAction ||
              e.currentPlayerId != 'human') {
            return false;
          }
          final hand = e.state.playerById('human')!.hand;
          final hasAnyPlayable = hand.any(
            (c) => CardMatcher.isNormallyPlayable(
              candidate: c,
              topDiscard: e.state.topDiscard,
              activeColour: e.state.activeColour,
            ),
          );
          if (hasAnyPlayable || e.state.drawPile.isEmpty) return false;
          final topDeckCard = e.state.drawPile.last;
          return CardMatcher.isNormallyPlayable(
            candidate: topDeckCard,
            topDiscard: e.state.topDiscard,
            activeColour: e.state.activeColour,
          );
        },
      );

      final drawRes = engine.submitAction(DrawCardAction(playerId: 'human'));
      expect(drawRes.isAccepted, isTrue);
      expect(engine.state.phase, equals(GamePhase.awaitingNormalDrawDecision));

      final legal = engine.legalActionsForCurrentPlayer();
      expect(legal.whereType<PlayDrawnCardAction>(), hasLength(1));
      expect(legal.whereType<KeepDrawnCardAction>(), isEmpty);

      final keepRejected = engine.submitAction(
        KeepDrawnCardAction(playerId: 'human'),
      );
      expect(keepRejected.isRejected, isTrue);

      final playDrawn = legal.whereType<PlayDrawnCardAction>().single;
      expect(engine.submitAction(playDrawn).isAccepted, isTrue);
      engine.dispose();
    });

    test('Q4: 2000ms UNO window grants +2 penalty when human fails to call UNO in time', () {
      final clock = FakeGameClock();
      final config = GameConfig.standard(cpuCount: 1);
      final engine = ClassicGameEngine.start(
        config: config,
        goalPoints: 100,
        randomSource: SeededRandomSource(17),
        clock: clock,
      );
      final humanAi = StrategicCpuDecisionService(
        randomSource: SeededRandomSource(1),
      );
      final cpuAi = StrategicCpuDecisionService(
        randomSource: SeededRandomSource(2),
      );

      var unoMissedTriggered = false;
      var steps = 0;
      while (!engine.isGameComplete && steps < 400) {
        steps++;
        if (engine.isRoundComplete) {
          engine.startNextRound();
          continue;
        }
        final pid = engine.currentPlayerId!;
        if (pid == 'human') {
          final beforeHand = engine.state.playerById('human')!.cardCount;
          final ctx = CpuDecisionContext(
            snapshot: engine.snapshotForPlayer('human'),
            legalActions: engine.legalActionsForPlayer('human'),
            profile: CpuStrategyProfile.forDifficulty(CpuDifficulty.hard),
          );
          final decision = humanAi.decide(ctx);
          engine.submitAction(decision.action);

          final window = engine.state.unoWindow;
          if (beforeHand == 2 && window != null && window.playerId == 'human') {
            clock.advance(const Duration(milliseconds: 1900));
            expect(engine.checkUnoTimeout(), isEmpty);
            expect(engine.state.playerById('human')!.cardCount, equals(1));

            clock.advance(const Duration(milliseconds: 150));
            final timeoutEvents = engine.checkUnoTimeout();
            final missed = timeoutEvents.whereType<UnoMissed>().toList();
            expect(missed, hasLength(1));
            expect(missed.single.penaltyCardsDrawn, equals(2));
            expect(engine.state.playerById('human')!.cardCount, equals(3));
            unoMissedTriggered = true;
            break;
          }
        } else {
          final ctx = CpuDecisionContext(
            snapshot: engine.snapshotForPlayer(pid),
            legalActions: engine.legalActionsForPlayer(pid),
            profile: CpuStrategyProfile.forDifficulty(CpuDifficulty.hard),
          );
          engine.submitAction(cpuAi.decide(ctx).action);
        }
      }

      expect(unoMissedTriggered, isTrue);
      engine.dispose();

      // Verify ClassicScoring point calculation rules directly.
      expect(
        ClassicScoring.cardPoints(
          UnoCard(
            id: 'n7',
            type: CardType.number,
            colour: CardColour.red,
            number: 7,
          ),
        ),
        equals(7),
      );
      expect(
        ClassicScoring.cardPoints(
          UnoCard(id: 'sk', type: CardType.skip, colour: CardColour.blue),
        ),
        equals(20),
      );
      expect(
        ClassicScoring.cardPoints(
          UnoCard(id: 'w4', type: CardType.wildDrawFour),
        ),
        equals(50),
      );
    });
  });
}
