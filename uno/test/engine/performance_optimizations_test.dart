import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uno/audio/audio_service.dart';
import 'package:uno/core/configuration/game_config.dart';
import 'package:uno/cpu/cpu_decision_evaluator.dart';
import 'package:uno/engine/game_controller.dart';
import 'package:uno/engine/models/card_model.dart';
import 'package:uno/engine/models/turn_state.dart';
import 'package:uno/presentation/app/uno_app.dart';
import 'package:uno/presentation/screens/game_screen.dart';
import 'package:uno/settings/settings_store.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('CpuTurnContext scoring matches direct scorePlayableCard identically',
      () {
    final hand = <CardModel>[
      const CardModel(id: 1, type: CardType.number, color: CardColor.red, numberValue: 9),
      const CardModel(id: 2, type: CardType.draw2, color: CardColor.red),
      const CardModel(id: 3, type: CardType.reverse, color: CardColor.blue),
      const CardModel(id: 4, type: CardType.wild),
      const CardModel(id: 5, type: CardType.wilddraw4),
      const CardModel(id: 6, type: CardType.charity),
      const CardModel(id: 7, type: CardType.frozencolor),
    ];
    final match = MatchState()
      ..color = CardColor.red
      ..type = CardType.number
      ..numberValue = 5;
    const opponents = [
      CpuOpponentSummary(
        seatIndex: 2,
        cardCount: 2,
        active: true,
        isNextPlayer: true,
      ),
      CpuOpponentSummary(
        seatIndex: 3,
        cardCount: 5,
        active: true,
        isPreviousPlayer: true,
      ),
    ];
    final context = CpuTurnContext.from(hand: hand, opponents: opponents);

    for (final card in hand) {
      final direct = CpuDecisionEvaluator.scorePlayableCard(
        card: card,
        hand: hand,
        match: match,
        opponents: opponents,
        activePlayerCount: 3,
        isFrozenColor: false,
      );
      final pooled = CpuDecisionEvaluator.scorePlayableCardWithContext(
        card: card,
        hand: hand,
        context: context,
        activePlayerCount: 3,
        isFrozenColor: false,
      );
      expect(pooled, equals(direct));
    }
  });

  test('GameController single-shot timer pauses cleanly and resumes to finish',
      () async {
    final controller = GameController(
      timing: const TimingConfig(
        preDealPause: Duration(milliseconds: 40),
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
        lastCardCallTimer: Duration.zero,
        scorePanelHold: Duration.zero,
        charityStep: Duration.zero,
        postShufflePause: Duration.zero,
      ),
    );

    final startFuture = controller.startMatch(
      const GameConfig(playerCount: 2, mode: GameMode.classic),
    );
    expect(controller.phase, GamePhase.dealing);
    expect(controller.shouldPersistSnapshot, isFalse);

    controller.setPaused(true);
    await Future<void>.delayed(const Duration(milliseconds: 80));
    expect(controller.phase, GamePhase.dealing);

    controller.setPaused(false);
    await startFuture;
    expect(controller.phase, isNot(GamePhase.dealing));
    controller.dispose();
  });

  testWidgets('GameScreen disables TickerMode and stops scheduled frames when paused',
      (tester) async {
    final controller = GameController(timing: TimingConfig.instant);
    await tester.runAsync(() async {
      await controller.startMatch(
        const GameConfig(playerCount: 4, mode: GameMode.special),
      );
    });
    controller.hudVisible = true;
    controller.turn.currentPlayer = 0;
    controller.turn.actionEnabled = true;
    controller.phase = GamePhase.targetingPlayer;
    // Also force 1-card UNO pulse on human seat
    while (controller.players[0].hand.length > 1) {
      controller.players[0].hand.removeLast();
    }
    controller.players[0].unoCalled = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GameScreen(
            controller: controller,
            showExitDialog: false,
            onConfirmExit: () {},
            onCancelExit: () {},
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));
    expect(tester.binding.hasScheduledFrame, isTrue);

    controller.setPaused(true);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GameScreen(
            controller: controller,
            showExitDialog: true,
            onConfirmExit: () {},
            onCancelExit: () {},
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));

    final tickerModes = tester.widgetList<TickerMode>(find.byType(TickerMode));
    expect(tickerModes.any((m) => !m.enabled), isTrue);
    expect(SchedulerBinding.instance.transientCallbackCount, 0);
    expect(tester.binding.hasScheduledFrame, isFalse);
    controller.dispose();
  });

  test('AudioService keeps music paused/unstarted when musicEnabled is false',
      () async {
    SharedPreferences.setMockInitialValues({'music_enabled': false});
    final store = SettingsStore();
    final audio = AudioService(settingsStore: store, enableAudio: false);
    await audio.init();
    expect(audio.musicEnabled, isFalse);
    await audio.startMusicLoop();
    expect(audio.musicEnabled, isFalse);
    audio.dispose();
  });

  testWidgets('UnoApp stops all frame ticks when pause ExitDialog opens',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const UnoApp(enableAudio: false));
    await tester.pump(const Duration(milliseconds: 500));

    await tester.tap(find.byWidgetPredicate(
      (w) => w.toString().contains('button_play.png'),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byWidgetPredicate(
      (w) => w.toString().contains('button_next.png'),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byWidgetPredicate(
      (w) => w.toString().contains('button_start.png'),
    ));
    // Advance past dealing & opening card
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    // Open pause dialog via Settings -> Exit or Back dispatcher
    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));

    expect(find.text('EXIT GAME'), findsOneWidget);
    expect(
      SchedulerBinding.instance.transientCallbackCount,
      0,
      reason: 'No transient tickers should remain active while paused',
    );
    expect(tester.binding.hasScheduledFrame, isFalse);
  });
}
