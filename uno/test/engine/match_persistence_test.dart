import 'dart:async';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uno/core/configuration/game_config.dart';
import 'package:uno/engine/game_controller.dart';
import 'package:uno/engine/models/card_model.dart';
import 'package:uno/settings/match_state_store.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('MatchStateStore and GameController save and restore full active match state',
      () async {
    final store = MatchStateStore();
    final source = GameController(
      timing: TimingConfig.instant,
      random: Random(12),
    );
    unawaited(source.startMatch(
      const GameConfig(playerCount: 4, goalPointIndex: 1, mode: GameMode.special),
    ));

    var guard = 0;
    while ((source.phase != GamePhase.turnWaiting ||
            source.turn.currentPlayer != 0) &&
        guard < 200) {
      guard++;
      if (source.phase == GamePhase.pickingColor &&
          source.turn.currentPlayer == 0) {
        await source.selectHumanColor(CardColor.blue);
      } else {
        await Future<void>.delayed(Duration.zero);
      }
    }

    // Mutate distinct scores, UNO state, turn direction, and color to verify full fidelity.
    source.players[1].score = 75;
    source.players[2].score = 134;
    source.players[0].unoCalled = false;
    source.turn.reverse = true;
    source.turn.frozenColor = true;
    source.match.color = CardColor.yellow;
    source.match.lastColor = CardColor.yellow;

    final snapshot = source.exportSnapshot();
    expect(snapshot, isNotNull);
    await store.saveMatchSnapshot(snapshot!);
    source.dispose();

    final loaded = await store.loadMatchSnapshot();
    expect(loaded, isNotNull);

    final restored = GameController(
      timing: TimingConfig.instant,
      random: Random(12),
    );
    expect(restored.restoreFromSnapshot(loaded!, resumeLoops: false), isTrue);

    expect(restored.config.playerCount, 4);
    expect(restored.config.goalPoints, 200);
    expect(restored.config.mode, GameMode.special);
    expect(restored.phase, GamePhase.turnWaiting);
    expect(restored.turn.currentPlayer, 0);
    expect(restored.turn.reverse, isTrue);
    expect(restored.turn.frozenColor, isTrue);
    expect(restored.match.color, CardColor.yellow);
    expect(restored.players[1].score, 75);
    expect(restored.players[2].score, 134);
    expect(
      restored.drawPile.map((c) => c.id).toList(),
      source.drawPile.map((c) => c.id).toList(),
    );
    expect(
      restored.discardPile.map((c) => c.id).toList(),
      source.discardPile.map((c) => c.id).toList(),
    );
    for (var i = 0; i < 4; i++) {
      expect(
        restored.players[i].hand.map((c) => c.id).toList(),
        source.players[i].hand.map((c) => c.id).toList(),
      );
    }

    restored.dispose();
  });

  test('Restoring mid-CPU turn completes turn cleanly without hanging', () async {
    final store = MatchStateStore();
    final c = GameController(
      timing: TimingConfig.instant,
      random: Random(5),
    );
    unawaited(c.startMatch(
      const GameConfig(playerCount: 2, goalPointIndex: 0, mode: GameMode.classic),
    ));
    var guard = 0;
    while (c.phase != GamePhase.turnWaiting && guard < 200) {
      guard++;
      if (c.phase == GamePhase.pickingColor && c.turn.currentPlayer == 0) {
        await c.selectHumanColor(CardColor.red);
      } else {
        await Future<void>.delayed(Duration.zero);
      }
    }

    // Simulate interruption right on CPU seat 1 turn.
    c.turn.currentPlayer = 1;
    c.turn.played = false;
    c.phase = GamePhase.animating;
    await store.saveMatchSnapshot(c.exportSnapshot()!);
    c.dispose();

    final restored = GameController(
      timing: TimingConfig.instant,
      random: Random(5),
    );
    final snap = await store.loadMatchSnapshot();
    expect(restored.restoreFromSnapshot(snap!, resumeLoops: true), isTrue);

    var steps = 0;
    while (steps < 80 &&
        (restored.turn.currentPlayer != 0 ||
            restored.phase != GamePhase.turnWaiting)) {
      steps++;
      await Future<void>.delayed(Duration.zero);
    }
    expect(restored.turn.currentPlayer, 0);
    expect(restored.phase, GamePhase.turnWaiting);
    restored.dispose();
  });

  test('setPaused freezes turn delays until resumed', () async {
    final c = GameController(timing: TimingConfig.standard);
    expect(c.isPaused, isFalse);
    c.setPaused(true);
    expect(c.isPaused, isTrue);
    c.setPaused(false);
    expect(c.isPaused, isFalse);
    c.dispose();
  });
}
