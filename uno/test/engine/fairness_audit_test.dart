import 'dart:async';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:uno/core/configuration/game_config.dart';
import 'package:uno/cpu/cpu_ai.dart';
import 'package:uno/engine/deck/deck_manager.dart';
import 'package:uno/engine/events/game_event.dart';
import 'package:uno/engine/game_controller.dart';
import 'package:uno/engine/models/card_model.dart';
import 'package:uno/engine/models/player_state.dart';

void main() {
  Future<GameController> bootToHumanTurn({
    int players = 3,
    GameMode mode = GameMode.special,
    int seed = 5,
    List<GameEvent>? events,
  }) async {
    final controller = GameController(
      timing: TimingConfig.instant,
      random: Random(seed),
      onEvent: events?.add,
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

  group('Fairness audit protections', () {
    test('CPU target selection breaks ties randomly instead of favoring seat 0', () {
      final targets = <int>{};
      final players = [
        PlayerState(index: 0, name: 'PLAYER 1', isHuman: true)
          ..hand.addAll(
            List.generate(
              7,
              (i) => CardModel(
                id: i,
                type: CardType.number,
                color: CardColor.red,
                numberValue: i,
              ),
            ),
          ),
        PlayerState(index: 1, name: 'PLAYER 2', isHuman: false)
          ..hand.addAll(
            List.generate(
              7,
              (i) => CardModel(
                id: 10 + i,
                type: CardType.number,
                color: CardColor.blue,
                numberValue: i,
              ),
            ),
          ),
        PlayerState(index: 2, name: 'PLAYER 3', isHuman: false)
          ..hand.addAll(
            List.generate(
              7,
              (i) => CardModel(
                id: 20 + i,
                type: CardType.number,
                color: CardColor.green,
                numberValue: i,
              ),
            ),
          ),
      ];

      for (var seed = 0; seed < 20; seed++) {
        final ai = CpuAi(random: Random(seed));
        targets.add(ai.pickTargetOpponent(currentPlayer: 1, players: players));
      }

      // Seat 1 is current CPU; both seat 0 (Human) and seat 2 (CPU) tie at 7 cards.
      expect(targets, containsAll(<int>[0, 2]));
    });

    test('CPU misses UNO call probabilistically and draws same 2-card penalty', () async {
      var observedCpuPenalty = false;
      for (var s = 0; s < 30 && !observedCpuPenalty; s++) {
        final runEvents = <GameEvent>[];
        final ctrl = await bootToHumanTurn(
          players: 2,
          mode: GameMode.classic,
          seed: s,
          events: runEvents,
        );
        final cpuCard1 = const CardModel(
          id: 901,
          type: CardType.number,
          color: CardColor.red,
          numberValue: 4,
        );
        final cpuCard2 = const CardModel(
          id: 902,
          type: CardType.number,
          color: CardColor.blue,
          numberValue: 9,
        );
        final humanDiscard = const CardModel(
          id: 903,
          type: CardType.number,
          color: CardColor.red,
          numberValue: 2,
        );
        ctrl.match
          ..type = CardType.number
          ..color = CardColor.red
          ..lastColor = CardColor.red
          ..numberValue = 2;
        ctrl.players[0].hand
          ..clear()
          ..addAll([
            humanDiscard,
            const CardModel(
              id: 904,
              type: CardType.number,
              color: CardColor.yellow,
              numberValue: 6,
            ),
          ]);
        ctrl.players[1].hand
          ..clear()
          ..addAll([cpuCard1, cpuCard2]);

        unawaited(ctrl.playHumanCard(humanDiscard));
        var steps = 0;
        while (steps < 40 && !observedCpuPenalty) {
          steps++;
          observedCpuPenalty = runEvents.any(
            (e) =>
                e is StatusBannerEvent &&
                e.statusKey == 'penalty' &&
                e.title == 'PLAYER 2',
          );
          if (!observedCpuPenalty) {
            await Future<void>.delayed(Duration.zero);
          }
        }
        if (observedCpuPenalty) {
          var settle = 0;
          while (settle < 20 && ctrl.players[1].hand.length < 3) {
            settle++;
            await Future<void>.delayed(Duration.zero);
          }
          // Player 2 played down to 1 card then drew 2 penalty cards -> 3 cards.
          expect(ctrl.players[1].hand.length, greaterThanOrEqualTo(3));
        }
        ctrl.dispose();
      }
      expect(observedCpuPenalty, isTrue);
    });

    test('frozenColor keeps match.color synchronized when off-color number matches', () async {
      final c = await bootToHumanTurn(players: 3, mode: GameMode.special);
      const frozen = CardModel(id: 950, type: CardType.frozencolor);
      const humanKeep = CardModel(
        id: 951,
        type: CardType.number,
        color: CardColor.yellow,
        numberValue: 9,
      );
      const p1BlueFive = CardModel(
        id: 952,
        type: CardType.number,
        color: CardColor.blue,
        numberValue: 5,
      );
      const p1Keep = CardModel(
        id: 953,
        type: CardType.number,
        color: CardColor.yellow,
        numberValue: 8,
      );
      const p2RedFive = CardModel(
        id: 954,
        type: CardType.number,
        color: CardColor.red,
        numberValue: 5,
      );
      const p2Keep = CardModel(
        id: 955,
        type: CardType.number,
        color: CardColor.green,
        numberValue: 7,
      );

      c.players[0].hand
        ..clear()
        ..addAll([frozen, humanKeep]);
      c.players[1].hand
        ..clear()
        ..addAll([p1BlueFive, p1Keep]);
      c.players[2].hand
        ..clear()
        ..addAll([p2RedFive, p2Keep]);

      unawaited(c.playHumanCard(frozen));
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      expect(c.phase, GamePhase.pickingColor);

      unawaited(c.selectHumanColor(CardColor.blue));

      // Wait until turn returns back to seat 0 (or seat 2 plays Red 5 on Blue 5).
      CardColor? colorAfterRedFive;
      CardColor? indicatorAfterRedFive;
      var guard = 0;
      while (guard < 80 && c.turn.currentPlayer != 0) {
        guard++;
        if (c.match.numberValue == 5 && !c.players[2].hand.contains(p2RedFive)) {
          colorAfterRedFive = c.match.color;
          indicatorAfterRedFive = c.match.lastColor;
          break;
        }
        await Future<void>.delayed(Duration.zero);
      }

      expect(colorAfterRedFive, CardColor.blue);
      expect(indicatorAfterRedFive, CardColor.blue);
      c.dispose();
    });

    test('rapid double-tap on selectHumanTarget cannot double-resolve targeting', () async {
      final events = <GameEvent>[];
      final c = await bootToHumanTurn(
        players: 3,
        mode: GameMode.special,
        events: events,
      );
      const targetDraw = CardModel(id: 970, type: CardType.targeteddraw2);
      const filler = CardModel(
        id: 971,
        type: CardType.number,
        color: CardColor.red,
        numberValue: 3,
      );
      c.players[0].hand
        ..clear()
        ..addAll([targetDraw, filler]);

      unawaited(c.playHumanCard(targetDraw));
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      expect(c.phase, GamePhase.targetingPlayer);

      events.clear();
      await Future.wait([
        c.selectHumanTarget(1),
        c.selectHumanTarget(2),
      ]);

      final lockedTargets = events
          .whereType<TargetLockedEvent>()
          .map((e) => e.targetPlayerIndex)
          .toList();
      expect(lockedTargets, isNotEmpty);
      expect(lockedTargets.first, 1);
      // Before any next card is played, only target 1 receives the forced +2 draw (target 2 is untouched).
      final preNextPlayEvents = events.takeWhile((e) => e is! CardPlayedEvent).toList();
      expect(
        preNextPlayEvents.whereType<TargetLockedEvent>().map((e) => e.targetPlayerIndex),
        [1],
      );
      expect(
        preNextPlayEvents.whereType<CardDrawnEvent>().where((e) => e.playerIndex == 1).length,
        2,
      );
      expect(
        preNextPlayEvents.whereType<CardDrawnEvent>().where((e) => e.playerIndex == 2).length,
        0,
      );
      c.dispose();
    });

    test('rapid double-tap on playHumanCard cannot play two cards in one turn', () async {
      final c = await bootToHumanTurn(players: 2, mode: GameMode.classic);
      const c1 = CardModel(
        id: 980,
        type: CardType.number,
        color: CardColor.red,
        numberValue: 4,
      );
      const c2 = CardModel(
        id: 981,
        type: CardType.number,
        color: CardColor.red,
        numberValue: 7,
      );
      c.match
        ..type = CardType.number
        ..color = CardColor.red
        ..lastColor = CardColor.red
        ..numberValue = 4;
      c.players[0].hand
        ..clear()
        ..addAll([c1, c2]);

      await Future.wait([
        c.playHumanCard(c1),
        c.playHumanCard(c2),
      ]);

      // Only c1 should have been discarded by the human; c2 remains (CPU may
      // still be in its turn or ended, but human never played both c1 and c2).
      expect(c.players[0].hand, contains(c2));
      c.dispose();
    });

    test('discard recycle preserves exact total deck cardinality', () {
      final manager = DeckManager(random: Random(123));
      final deck = CardModel.buildStandardDeck(GameMode.classic);
      manager.drawPile.add(deck.first);
      manager.discardPile.addAll(deck.sublist(1));

      final seenIds = <int>{};
      while (manager.drawPile.isNotEmpty) {
        final next = manager.takeNextDrawCard();
        if (next != null) {
          expect(seenIds.add(next.id), isTrue);
          manager.discardPile.add(next);
        }
        if (seenIds.length == 50) break;
      }

      final allIds = <int>{
        ...manager.drawPile.map((c) => c.id),
        ...manager.discardPile.map((c) => c.id),
      };
      expect(allIds.length, 108);
      expect(manager.drawPile.length + manager.discardPile.length, 108);
    });
  });
}
