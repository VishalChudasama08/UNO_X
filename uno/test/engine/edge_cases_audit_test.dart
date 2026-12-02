import 'dart:async';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:uno/core/configuration/game_config.dart';
import 'package:uno/engine/deck/deck_manager.dart';
import 'package:uno/engine/events/game_event.dart';
import 'package:uno/engine/game_controller.dart';
import 'package:uno/engine/models/card_model.dart';
import 'package:uno/engine/scoring/round_scorer.dart';

void main() {
  Future<GameController> bootToHumanTurn({
    int players = 2,
    GameMode mode = GameMode.classic,
    int seed = 5,
    List<GameEvent>? events,
    void Function(GameController)? onRoundSummary,
  }) async {
    late GameController controller;
    controller = GameController(
      timing: TimingConfig.instant,
      random: Random(seed),
      onEvent: events?.add,
      onStateChanged: () {
        if (controller.phase == GamePhase.roundSummary) {
          onRoundSummary?.call(controller);
        }
      },
    );
    unawaited(controller.startMatch(
      GameConfig(playerCount: players, goalPointIndex: 0, mode: mode),
    ));

    var guard = 0;
    while ((controller.phase != GamePhase.turnWaiting ||
            controller.turn.currentPlayer != 0) &&
        guard < 200) {
      guard++;
      if (controller.phase == GamePhase.pickingColor &&
          controller.turn.currentPlayer == 0) {
        await controller.selectHumanColor(CardColor.red);
      } else {
        await Future<void>.delayed(Duration.zero);
      }
    }
    expect(controller.phase, GamePhase.turnWaiting);
    expect(controller.turn.currentPlayer, 0);
    return controller;
  }

  group('Edge-case audit ("What if" scenarios)', () {
    test('empty drawPile with 2 discard cards recycles final hidden card and keeps wild colorless', () {
      final manager = DeckManager(random: Random(9));
      const wild = CardModel(id: 1, type: CardType.wild);
      const topRedSeven = CardModel(
        id: 2,
        type: CardType.number,
        color: CardColor.red,
        numberValue: 7,
      );
      manager.discardPile.addAll([wild, topRedSeven]);

      var reshuffled = false;
      final drawn = manager.takeNextDrawCard(onReshuffled: () => reshuffled = true);
      expect(reshuffled, isTrue);
      expect(drawn, wild);
      expect(drawn?.color, isNull);
      expect(manager.discardPile, [topRedSeven]);

      // Now drawPile is empty and discardPile only has the top active card -> null, no throw.
      expect(manager.takeNextDrawCard(), isNull);
    });

    test('winning with +2 deals 2 cards to opponent before scoring round points', () async {
      final events = <GameEvent>[];
      int? opponentHandAtSummary;
      RoundScoreResult? capturedResult;

      final c = await bootToHumanTurn(
        players: 2,
        mode: GameMode.classic,
        events: events,
        onRoundSummary: (ctrl) {
          opponentHandAtSummary ??= ctrl.players[1].hand.length;
          capturedResult ??= ctrl.lastRoundResult;
        },
      );
      const winningDraw2 = CardModel(
        id: 901,
        type: CardType.draw2,
        color: CardColor.red,
      );
      const oppThree = CardModel(
        id: 902,
        type: CardType.number,
        color: CardColor.blue,
        numberValue: 3,
      );
      const deckCardA = CardModel(
        id: 903,
        type: CardType.number,
        color: CardColor.green,
        numberValue: 9,
      );
      const deckCardB = CardModel(
        id: 904,
        type: CardType.skip,
        color: CardColor.yellow,
      ); // 20 pts

      c.match
        ..type = CardType.number
        ..color = CardColor.red
        ..lastColor = CardColor.red
        ..numberValue = 1;
      c.players[0].hand
        ..clear()
        ..add(winningDraw2);
      c.players[1].hand
        ..clear()
        ..add(oppThree);
      c.drawPile
        ..clear()
        ..addAll([deckCardA, deckCardB]);

      await c.playHumanCard(winningDraw2);

      // Opponent received 2 penalty cards (3 total) and all 3 + 9 + 20 = 32 pts were scored!
      final roundEvent = events.whereType<RoundEndedEvent>().first;
      expect(opponentHandAtSummary, 3);
      expect(capturedResult?.winnerIndex, 0);
      expect(capturedResult?.pointsEarned, 32);
      expect(roundEvent.winnerIndex, 0);
      expect(roundEvent.pointsEarned, 32);
      c.dispose();
    });

    test('winning with Wild +4 deals 4 cards to opponent before scoring round points', () async {
      final events = <GameEvent>[];
      int? opponentHandAtSummary;
      RoundScoreResult? capturedResult;

      final c = await bootToHumanTurn(
        players: 2,
        mode: GameMode.classic,
        events: events,
        onRoundSummary: (ctrl) {
          opponentHandAtSummary ??= ctrl.players[1].hand.length;
          capturedResult ??= ctrl.lastRoundResult;
        },
      );
      const winningWd4 = CardModel(id: 910, type: CardType.wilddraw4);
      const oppOne = CardModel(
        id: 911,
        type: CardType.number,
        color: CardColor.blue,
        numberValue: 1,
      );
      final deckExtras = List.generate(
        4,
        (i) => CardModel(
          id: 920 + i,
          type: CardType.number,
          color: CardColor.green,
          numberValue: 5,
        ),
      );

      c.players[0].hand
        ..clear()
        ..add(winningWd4);
      c.players[1].hand
        ..clear()
        ..add(oppOne);
      c.drawPile
        ..clear()
        ..addAll(deckExtras);

      await c.playHumanCard(winningWd4);

      // Opponent drew 4 cards (total 5 cards) -> 1 + 4*5 = 21 pts scored without hanging for color pick.
      final roundEvent = events.whereType<RoundEndedEvent>().first;
      expect(opponentHandAtSummary, 5);
      expect(capturedResult?.winnerIndex, 0);
      expect(capturedResult?.pointsEarned, 21);
      expect(roundEvent.pointsEarned, 21);
      c.dispose();
    });

    test('empty draw/discard piles with no playable cards terminates via stalemate instead of hanging', () async {
      final events = <GameEvent>[];
      RoundScoreResult? capturedResult;

      final c = await bootToHumanTurn(
        players: 2,
        mode: GameMode.classic,
        events: events,
        onRoundSummary: (ctrl) {
          capturedResult ??= ctrl.lastRoundResult;
        },
      );
      const redNine = CardModel(
        id: 930,
        type: CardType.number,
        color: CardColor.red,
        numberValue: 9,
      );
      const yellowOne = CardModel(
        id: 931,
        type: CardType.number,
        color: CardColor.yellow,
        numberValue: 1,
      );
      const greenTwo = CardModel(
        id: 932,
        type: CardType.number,
        color: CardColor.green,
        numberValue: 2,
      );

      c.match
        ..type = CardType.number
        ..color = CardColor.blue
        ..lastColor = CardColor.blue
        ..numberValue = 7;
      c.drawPile.clear();
      c.discardPile
        ..clear()
        ..add(const CardModel(
          id: 933,
          type: CardType.number,
          color: CardColor.blue,
          numberValue: 7,
        ));
      c.players[0].hand
        ..clear()
        ..add(redNine); // 9 pts
      c.players[1].hand
        ..clear()
        ..addAll([yellowOne, greenTwo]); // 3 pts -> CPU should win stalemate cleanly

      c.turn.drawCardEnabled = true;
      await c.drawHumanCard();

      var steps = 0;
      while (steps < 40 && capturedResult == null) {
        steps++;
        await Future<void>.delayed(Duration.zero);
      }

      expect(capturedResult, isNotNull);
      expect(capturedResult!.winnerIndex, 1);
      expect(capturedResult!.pointsEarned, 12);
      c.dispose();
    });

    test('+2 draw forces next player to draw 2 cards and lose turn without playing', () async {
      final c = await bootToHumanTurn(players: 2, mode: GameMode.classic);
      const humanDraw2 = CardModel(
        id: 940,
        type: CardType.draw2,
        color: CardColor.red,
      );
      const humanKeep = CardModel(
        id: 941,
        type: CardType.number,
        color: CardColor.red,
        numberValue: 6,
      );
      const cpuDraw2 = CardModel(
        id: 942,
        type: CardType.draw2,
        color: CardColor.blue,
      );

      c.match
        ..type = CardType.number
        ..color = CardColor.red
        ..lastColor = CardColor.red
        ..numberValue = 3;
      c.players[0].hand
        ..clear()
        ..addAll([humanDraw2, humanKeep]);
      c.players[1].hand
        ..clear()
        ..add(cpuDraw2);
      c.callHumanUno();
      c.players[0].unoCalled = true;

      unawaited(c.playHumanCard(humanDraw2));
      var steps = 0;
      while (steps < 60 &&
          (c.phase != GamePhase.turnWaiting || c.turn.currentPlayer != 0)) {
        steps++;
        await Future<void>.delayed(Duration.zero);
      }

      expect(c.players[1].hand.length, 3);
      expect(c.turn.currentPlayer, 0);
      expect(c.phase, GamePhase.turnWaiting);
      c.dispose();
    });

    test('rapid out-of-turn taps during CPU turn and color pick are ignored safely', () async {
      final c = await bootToHumanTurn(players: 2, mode: GameMode.classic);
      const humanWild = CardModel(id: 950, type: CardType.wild);
      const humanKeep = CardModel(
        id: 951,
        type: CardType.number,
        color: CardColor.red,
        numberValue: 8,
      );
      c.players[0].hand
        ..clear()
        ..addAll([humanWild, humanKeep]);

      unawaited(c.playHumanCard(humanWild));
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      expect(c.phase, GamePhase.pickingColor);

      final countBefore = c.players[0].hand.length;
      await c.drawHumanCard();
      await c.playHumanCard(humanKeep);
      expect(c.players[0].hand.length, countBefore);

      c.players[1].hand
        ..clear()
        ..add(const CardModel(
          id: 952,
          type: CardType.number,
          color: CardColor.red,
          numberValue: 1,
        ));

      await Future.wait([
        c.selectHumanColor(CardColor.green),
        c.selectHumanColor(CardColor.blue),
      ]);
      expect(c.match.color, CardColor.green);
      c.dispose();
    });
  });
}
