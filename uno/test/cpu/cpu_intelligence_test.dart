import 'dart:async';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:uno/core/configuration/game_config.dart';
import 'package:uno/cpu/cpu_ai.dart';
import 'package:uno/cpu/cpu_decision_evaluator.dart';
import 'package:uno/engine/game_controller.dart';
import 'package:uno/engine/models/card_model.dart';
import 'package:uno/engine/models/player_state.dart';
import 'package:uno/engine/models/turn_state.dart';
import 'package:uno/engine/rules/match_evaluator.dart';

void main() {
  CardModel card(
    int id,
    CardType type, {
    CardColor? color,
    int? number,
  }) =>
      CardModel(
        id: id,
        type: type,
        color: color,
        numberValue: number,
      );

  group('GameConfig CPU intelligence management', () {
    test('defaults, clamps, isolates edits, and trims/extends on playerCount change', () {
      const base = GameConfig(playerCount: 4, goalPointIndex: 1, mode: GameMode.classic);
      expect(base.cpuCount, 3);
      expect(base.normalizedCpuIntelligences, [50, 50, 50]);

      final updated = base
          .withCpuIntelligence(0, 15)
          .withCpuIntelligence(1, 140) // clamps to 100
          .withCpuIntelligence(2, -10); // clamps to 0
      expect(updated.normalizedCpuIntelligences, [15, 100, 0]);
      expect(updated.intelligenceForSeat(0), 100);
      expect(updated.intelligenceForSeat(1), 15);
      expect(updated.intelligenceForSeat(2), 100);
      expect(updated.intelligenceForSeat(3), 0);

      // Editing CPU 1 leaves CPU 0 and CPU 2 untouched.
      final singleEdit = updated.withCpuIntelligence(1, 75);
      expect(singleEdit.normalizedCpuIntelligences, [15, 75, 0]);

      // Shrinking 4P -> 2P trims CPU 3 & CPU 4 while preserving CPU 2.
      final shrunk = singleEdit.withPlayerCount(2);
      expect(shrunk.cpuCount, 1);
      expect(shrunk.normalizedCpuIntelligences, [15]);

      // Expanding 2P -> 4P preserves CPU 2 and assigns default 50% to new CPUs.
      final expanded = shrunk.withPlayerCount(4);
      expect(expanded.cpuCount, 3);
      expect(expanded.normalizedCpuIntelligences, [15, 50, 50]);
    });
  });

  group('CPU intelligence strategic behavior', () {
    test('0% makes varied random legal choices while 100% consistently picks best strategic card', () {
      final match = MatchState()
        ..color = CardColor.red
        ..lastColor = CardColor.red
        ..type = CardType.number
        ..numberValue = 5;

      final hand = [
        card(1, CardType.wilddraw4),
        card(2, CardType.number, color: CardColor.red, number: 8),
        card(3, CardType.number, color: CardColor.blue, number: 9),
      ];
      final playable = MatchEvaluator.playableCards(hand, match);
      expect(playable.length, 2); // red 8 & wilddraw4

      const opponents = [
        CpuOpponentSummary(
          seatIndex: 0,
          cardCount: 6,
          active: true,
          isNextPlayer: true,
        ),
      ];

      // At 0%, CPU chooses among playable cards nearly uniformly (including wasting Wild+4 early).
      final lowAi = CpuAi(random: Random(1));
      var lowChoseRed8 = 0;
      for (var i = 0; i < 200; i++) {
        final pick = lowAi.pickCard(
          playable,
          hand: hand,
          match: match,
          opponents: opponents,
          activePlayerCount: 2,
          intelligence: 0,
        );
        expect(playable.contains(pick), isTrue);
        if (pick.id == 2) lowChoseRed8++;
      }
      expect(lowChoseRed8, inInclusiveRange(60, 140));

      // At 100%, CPU saves Wild Draw Four when a high red number cleanly fits with safe opponents.
      final highAi = CpuAi(random: Random(1));
      for (var i = 0; i < 50; i++) {
        final pick = highAi.pickCard(
          playable,
          hand: hand,
          match: match,
          opponents: opponents,
          activePlayerCount: 2,
          intelligence: 100,
        );
        expect(pick.id, 2);
      }
    });

    test('monotonic improvement across 0%, 25%, 50%, 75%, 100% on urgent defense', () {
      final match = MatchState()
        ..color = CardColor.red
        ..lastColor = CardColor.red
        ..type = CardType.number
        ..numberValue = 3;

      final draw2 = card(1, CardType.draw2, color: CardColor.red);
      final weakRed1 = card(2, CardType.number, color: CardColor.red, number: 1);
      final hand = [
        draw2,
        weakRed1,
        card(3, CardType.number, color: CardColor.blue, number: 6),
        card(4, CardType.number, color: CardColor.green, number: 4),
      ];
      final playable = [weakRed1, draw2];
      // Next opponent is 1 card from winning; playing Draw2 stops them immediately.
      const opponents = [
        CpuOpponentSummary(
          seatIndex: 2,
          cardCount: 1,
          active: true,
          isNextPlayer: true,
        ),
        CpuOpponentSummary(
          seatIndex: 0,
          cardCount: 6,
          active: true,
          isNextPlayer: false,
        ),
      ];

      final rates = <int, double>{};
      for (final level in const [0, 25, 50, 75, 100]) {
        final ai = CpuAi(random: Random(42));
        var optimalPicks = 0;
        const trials = 300;
        for (var i = 0; i < trials; i++) {
          final picked = ai.pickCard(
            playable,
            hand: hand,
            match: match,
            opponents: opponents,
            activePlayerCount: 3,
            intelligence: level,
          );
          if (picked.id == draw2.id) optimalPicks++;
        }
        rates[level] = optimalPicks / trials;
      }

      expect(rates[0]!, lessThan(0.65));
      expect(rates[100]!, 1.0);
      expect(rates[25]!, greaterThan(rates[0]!));
      expect(rates[75]!, greaterThan(rates[25]!));
      expect(rates[100]!, greaterThanOrEqualTo(rates[75]!));
    });

    test('pickColor chooses dominant hand color reliably at high intelligence vs random at 0%', () {
      final hand = [
        card(1, CardType.number, color: CardColor.blue, number: 7),
        card(2, CardType.draw2, color: CardColor.blue),
        card(3, CardType.skip, color: CardColor.blue),
        card(4, CardType.number, color: CardColor.green, number: 1),
      ];

      final lowAi = CpuAi(random: Random(7));
      final lowColors = <CardColor>{};
      for (var i = 0; i < 60; i++) {
        lowColors.add(lowAi.pickColor(hand, intelligence: 0));
      }
      expect(lowColors.length, 4);

      final highAi = CpuAi(random: Random(7));
      for (var i = 0; i < 40; i++) {
        expect(highAi.pickColor(hand, intelligence: 100), CardColor.blue);
      }
    });

    test('pickTargetOpponent targets lowest-hand danger at high intelligence', () {
      final players = [
        PlayerState(index: 0, name: 'PLAYER 1', isHuman: true)
          ..hand.addAll(List.generate(6, (i) => card(i, CardType.number, color: CardColor.red, number: i))),
        PlayerState(index: 1, name: 'PLAYER 2', isHuman: false)
          ..hand.addAll(List.generate(4, (i) => card(20 + i, CardType.number, color: CardColor.blue, number: i))),
        PlayerState(index: 2, name: 'PLAYER 3', isHuman: false)
          ..hand.addAll(List.generate(5, (i) => card(40 + i, CardType.number, color: CardColor.green, number: i))),
        PlayerState(index: 3, name: 'PLAYER 4', isHuman: false)
          ..hand.add(card(60, CardType.number, color: CardColor.yellow, number: 2)),
      ];

      final highAi = CpuAi(random: Random(9));
      for (var i = 0; i < 40; i++) {
        expect(
          highAi.pickTargetOpponent(
            currentPlayer: 1,
            players: players,
            intelligence: 100,
          ),
          3,
        );
      }

      final lowAi = CpuAi(random: Random(9));
      final lowTargets = <int>{};
      for (var i = 0; i < 60; i++) {
        lowTargets.add(
          lowAi.pickTargetOpponent(
            currentPlayer: 1,
            players: players,
            intelligence: 0,
          ),
        );
      }
      expect(lowTargets.containsAll({0, 2, 3}), isTrue);
      expect(lowTargets.contains(1), isFalse);
    });

    test('pickCharityCard gives away expendable off-color number and preserves wild at 100%', () {
      final wild = card(1, CardType.wild);
      final blueDraw2 = card(2, CardType.draw2, color: CardColor.blue);
      final blue9 = card(3, CardType.number, color: CardColor.blue, number: 9);
      final lonelyGreen2 = card(4, CardType.number, color: CardColor.green, number: 2);
      final hand = [wild, blueDraw2, blue9, lonelyGreen2];

      final highAi = CpuAi(random: Random(3));
      for (var i = 0; i < 30; i++) {
        expect(highAi.pickCharityCard(hand, intelligence: 100).id, lonelyGreen2.id);
      }
    });

    test('shouldCallUno probability scales cleanly from 0% to 100%', () {
      final ai0 = CpuAi(random: Random(11));
      var calls0 = 0;
      for (var i = 0; i < 500; i++) {
        if (ai0.shouldCallUno(intelligence: 0)) calls0++;
      }

      final ai100 = CpuAi(random: Random(11));
      var calls100 = 0;
      for (var i = 0; i < 500; i++) {
        if (ai100.shouldCallUno(intelligence: 100)) calls100++;
      }

      expect(calls0, inInclusiveRange(210, 340));
      expect(calls100, greaterThan(calls0 + 120));
      expect(calls100, greaterThan(430));
    });
  });

  group('GameController CPU intelligence wiring and snapshots', () {
    test('exportSnapshot & restoreFromSnapshot preserve per-CPU intelligences', () async {
      final controller = GameController(
        timing: TimingConfig.instant,
        random: Random(19),
      );
      const config = GameConfig(
        playerCount: 4,
        goalPointIndex: 0,
        mode: GameMode.classic,
        cpuIntelligences: [10, 55, 95],
      );
      unawaited(controller.startMatch(config));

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

      final snapshot = controller.exportSnapshot();
      expect(snapshot, isNotNull);
      controller.dispose();

      final restored = GameController(
        timing: TimingConfig.instant,
        random: Random(19),
      );
      expect(restored.restoreFromSnapshot(snapshot!, resumeLoops: false), isTrue);
      expect(restored.config.normalizedCpuIntelligences, [10, 55, 95]);
      restored.dispose();
    });

    test('full 4P Classic and Special games with mixed [0, 50, 100] CPU levels run cleanly', () async {
      for (final mode in const [GameMode.classic, GameMode.special]) {
        final controller = GameController(
          timing: TimingConfig.instant,
          random: Random(mode == GameMode.classic ? 101 : 202),
        );
        unawaited(controller.startMatch(
          GameConfig(
            playerCount: 4,
            goalPointIndex: 0,
            mode: mode,
            cpuIntelligences: const [0, 50, 100],
          ),
        ));

        var steps = 0;
        while (controller.phase != GamePhase.matchComplete && steps < 800) {
          steps++;
          if (controller.phase == GamePhase.turnWaiting &&
              controller.turn.currentPlayer == 0) {
            final hand = controller.players[0].hand;
            final playable = MatchEvaluator.playableCards(hand, controller.match);
            if (playable.isNotEmpty) {
              await controller.playHumanCard(playable.first);
            } else if (controller.turn.drawCardEnabled) {
              await controller.drawHumanCard();
            } else {
              await Future<void>.delayed(Duration.zero);
            }
          } else if (controller.phase == GamePhase.pickingColor &&
              controller.turn.currentPlayer == 0) {
            await controller.selectHumanColor(CardColor.red);
          } else if (controller.phase == GamePhase.targetingPlayer &&
              controller.turn.currentPlayer == 0) {
            final valid = controller.players
                .firstWhere((p) => p.index != 0 && p.active)
                .index;
            await controller.selectHumanTarget(valid);
          } else if (controller.phase == GamePhase.selectingCharityCards &&
              controller.turn.currentPlayer == 0 &&
              controller.players[0].hand.isNotEmpty) {
            await controller.playHumanCard(controller.players[0].hand.first);
          } else {
            await Future<void>.delayed(Duration.zero);
          }
        }

        // Verify game progressed smoothly across turns without illegal state.
        expect(steps, greaterThan(5));
        expect(controller.config.normalizedCpuIntelligences, [0, 50, 100]);
        controller.dispose();
      }
    });
  });
}
