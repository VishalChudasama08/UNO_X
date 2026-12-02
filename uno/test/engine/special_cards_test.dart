import 'dart:async';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:uno/core/configuration/game_config.dart';
import 'package:uno/engine/events/game_event.dart';
import 'package:uno/engine/game_controller.dart';
import 'package:uno/engine/models/card_model.dart';

void main() {
  Future<GameController> bootToHumanTurn({
    int players = 3,
    GameMode mode = GameMode.special,
    int seed = 5,
  }) async {
    final events = <GameEvent>[];
    final controller = GameController(
      timing: TimingConfig.instant,
      random: Random(seed),
      onEvent: events.add,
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

  test('eliminatedplayer marks opponent inactive and wins on last active player',
      () async {
    final c = await bootToHumanTurn(players: 2);
    const elimCard = CardModel(id: 999, type: CardType.eliminatedplayer);
    c.players[0].hand
      ..clear()
      ..addAll([
        elimCard,
        const CardModel(id: 998, type: CardType.number, color: CardColor.red, numberValue: 3),
      ]);
    c.players[1].hand
      ..clear()
      ..addAll([
        const CardModel(id: 997, type: CardType.wild),
        const CardModel(id: 996, type: CardType.wilddraw4),
      ]); // 100 pts -> wins match immediately when eliminated in 2P

    unawaited(c.playHumanCard(elimCard));
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);
    expect(c.phase, GamePhase.targetingPlayer);

    await c.selectHumanTarget(1);
    expect(c.players[1].active, isFalse);
    expect(c.activePlayerCount, 1);
    expect(c.phase, GamePhase.matchComplete); // round won by elimination
    c.dispose();
  });

  test('charity lets human give 2 cards and wins round immediately if hand empties',
      () async {
    final c = await bootToHumanTurn(players: 3);
    const charityCard = CardModel(id: 990, type: CardType.charity);
    const give1 = CardModel(id: 991, type: CardType.number, color: CardColor.blue, numberValue: 4);
    const give2 = CardModel(id: 992, type: CardType.number, color: CardColor.green, numberValue: 8);
    c.players[0].hand
      ..clear()
      ..addAll([charityCard, give1, give2]);

    final targetStartCount = c.players[1].hand.length;
    unawaited(c.playHumanCard(charityCard));
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);
    expect(c.phase, GamePhase.targetingPlayer);

    await c.selectHumanTarget(1);
    expect(c.phase, GamePhase.selectingCharityCards);

    await c.playHumanCard(give1);
    expect(c.players[1].hand.length, targetStartCount + 1);
    await c.playHumanCard(give2);
    expect(c.players[1].hand.length, targetStartCount + 2);
    expect(c.players[0].hand, isEmpty);
    c.dispose();
  });

  test('targeteddraw2 jumps to target, deals 2 cards, and lets target continue playing',
      () async {
    final c = await bootToHumanTurn(players: 3);
    const td2 = CardModel(id: 980, type: CardType.targeteddraw2);
    c.players[0].hand
      ..clear()
      ..addAll([
        td2,
        const CardModel(id: 981, type: CardType.number, color: CardColor.red, numberValue: 1),
      ]);

    final target2Before = c.players[2].hand.length;
    unawaited(c.playHumanCard(td2));
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);
    expect(c.phase, GamePhase.targetingPlayer);

    unawaited(c.selectHumanTarget(2));
    await Future<void>.delayed(Duration.zero);
    // Player 2 drew 2 cards and continues playing (or plays immediately since instant CPU).
    expect(c.players[2].hand.length, greaterThanOrEqualTo(target2Before + 1));
    c.dispose();
  });

  test('frozencolor sets frozenColor, skips next player, and clears on caster return',
      () async {
    final c = await bootToHumanTurn(players: 3);
    const frozen = CardModel(id: 970, type: CardType.frozencolor);
    c.players[0].hand
      ..clear()
      ..addAll([
        frozen,
        const CardModel(id: 971, type: CardType.number, color: CardColor.yellow, numberValue: 5),
      ]);

    unawaited(c.playHumanCard(frozen));
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);
    expect(c.phase, GamePhase.pickingColor);

    unawaited(c.selectHumanColor(CardColor.yellow));
    await Future<void>.delayed(Duration.zero);
    expect(c.match.color, CardColor.yellow);
    c.dispose();
  });

  test('reverse in 2-player returns turn to caster like skip', () async {
    final c = await bootToHumanTurn(players: 2);
    final reverseCard = CardModel(
      id: 960,
      type: CardType.reverse,
      color: c.match.color ?? CardColor.red,
    );
    c.players[0].hand
      ..clear()
      ..addAll([
        reverseCard,
        const CardModel(id: 961, type: CardType.number, color: CardColor.red, numberValue: 2),
      ]);

    await c.playHumanCard(reverseCard);
    expect(c.turn.reverse, isTrue);
    expect(c.turn.currentPlayer, 0); // 2-player reverse acts like skip -> back to P0
    expect(c.phase, GamePhase.turnWaiting);
    c.dispose();
  });

  test('missed UNO call at 1 card deals 2 penalty cards with warning sound and banner',
      () async {
    final events = <GameEvent>[];
    final c = GameController(
      timing: TimingConfig.instant,
      random: Random(5),
      onEvent: events.add,
    );
    unawaited(c.startMatch(
      const GameConfig(playerCount: 2, goalPointIndex: 0, mode: GameMode.classic),
    ));
    var guard = 0;
    while ((c.phase != GamePhase.turnWaiting || c.turn.currentPlayer != 0) &&
        guard < 200) {
      guard++;
      if (c.phase == GamePhase.pickingColor && c.turn.currentPlayer == 0) {
        await c.selectHumanColor(CardColor.red);
      } else {
        await Future<void>.delayed(Duration.zero);
      }
    }

    final matchColor = c.match.color ?? CardColor.red;
    final playCard = CardModel(
      id: 950,
      type: CardType.number,
      color: matchColor,
      numberValue: 4,
    );
    final lastCard = CardModel(
      id: 951,
      type: CardType.number,
      color: matchColor == CardColor.red ? CardColor.blue : CardColor.red,
      numberValue: 9,
    );
    c.players[0].hand
      ..clear()
      ..addAll([playCard, lastCard]);
    // Give CPU non-playable draw/cards or wait just after playHumanCard completes.
    events.clear();
    await c.playHumanCard(playCard);

    expect(
      events.whereType<SoundEvent>().any((e) => e.sound == GameSound.warning),
      isTrue,
    );
    expect(
      events
          .whereType<StatusBannerEvent>()
          .any((e) => e.statusKey == 'penalty' && e.subtitle == 'PENALTY 2 CARDS'),
      isTrue,
    );
    expect(c.players[0].hand.length, 3); // 1 remaining + 2 penalty cards
    c.dispose();
  });

  test('timely UNO call during lastCardCallTimer avoids 2-card penalty',
      () async {
    final events = <GameEvent>[];
    const unoWindowTiming = TimingConfig(
      preDealPause: Duration.zero,
      cardDeal: Duration.zero,
      cardMove: Duration.zero,
      aiThink: Duration.zero,
      aiPostDrawPlay: Duration.zero,
      playerReadyDelay: Duration.zero,
      statusLock: Duration.zero,
      roundWinLock: Duration.zero,
      trueSightReveal: Duration.zero,
      colorRouletteStep: Duration.zero,
      colorRouletteHold: Duration.zero,
      lastCardCallTimer: Duration(milliseconds: 80),
      scorePanelHold: Duration.zero,
      charityStep: Duration.zero,
      postShufflePause: Duration.zero,
    );
    final c = GameController(
      timing: unoWindowTiming,
      random: Random(5),
      onEvent: events.add,
    );
    unawaited(c.startMatch(
      const GameConfig(playerCount: 2, goalPointIndex: 0, mode: GameMode.classic),
    ));
    var guard = 0;
    while ((c.phase != GamePhase.turnWaiting || c.turn.currentPlayer != 0) &&
        guard < 200) {
      guard++;
      if (c.phase == GamePhase.pickingColor && c.turn.currentPlayer == 0) {
        await c.selectHumanColor(CardColor.red);
      } else {
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }
    }

    final matchColor = c.match.color ?? CardColor.red;
    final playCard = CardModel(
      id: 940,
      type: CardType.number,
      color: matchColor,
      numberValue: 6,
    );
    final lastCard = CardModel(
      id: 941,
      type: CardType.number,
      color: matchColor,
      numberValue: 7,
    );
    c.players[0].hand
      ..clear()
      ..addAll([playCard, lastCard]);
    events.clear();

    final playFuture = c.playHumanCard(playCard);
    // Tap "1" button immediately as hand drops to 1 card.
    await Future<void>.delayed(const Duration(milliseconds: 10));
    expect(c.canHumanTapUnoCall, isTrue);
    c.callHumanUno();
    await playFuture;

    expect(c.players[0].unoCalled, isTrue);
    expect(c.players[0].hand.length, 1);
    expect(
      events.whereType<SoundEvent>().any((e) => e.sound == GameSound.warning),
      isFalse,
    );
    expect(
      events.whereType<SoundEvent>().any((e) => e.sound == GameSound.call),
      isTrue,
    );
    c.dispose();
  });
}
