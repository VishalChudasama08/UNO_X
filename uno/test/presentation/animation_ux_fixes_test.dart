import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uno/core/configuration/game_config.dart';
import 'package:uno/core/constants/game_constants.dart';
import 'package:uno/engine/events/game_event.dart';
import 'package:uno/engine/game_controller.dart';
import 'package:uno/engine/models/card_model.dart';
import 'package:uno/engine/models/player_state.dart';
import 'package:uno/engine/scoring/round_scorer.dart';
import 'package:uno/presentation/overlays/action_status_banner.dart';
import 'package:uno/presentation/overlays/color_picker_overlay.dart';
import 'package:uno/presentation/overlays/score_board_overlay.dart';
import 'package:uno/presentation/screens/game_screen.dart';
import 'package:uno/presentation/screens/result_screen.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Dealt & drawn cards animate via flying overlay instead of teleporting',
      (tester) async {
    final controller = GameController(timing: TimingConfig.instant);
    addTearDown(controller.dispose);
    await tester.runAsync(() async {
      await controller.startMatch(
        const GameConfig(playerCount: 2, goalPointIndex: 0, mode: GameMode.classic),
      );
    });
    controller.hudVisible = true;
    controller.phase = GamePhase.turnWaiting;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 576,
            height: 800,
            child: GameScreen(
              controller: controller,
              showExitDialog: false,
              onConfirmExit: () {},
              onCancelExit: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    // Add a newly drawn card -> spawns flying card overlay immediately.
    const drawnCard = CardModel(
      id: 999,
      type: CardType.number,
      color: CardColor.blue,
      numberValue: 9,
    );
    controller.players[0].hand.add(drawnCard);
    controller.setPaused(true);
    controller.setPaused(false);
    await tester.pump();

    expect(
      find.byWidgetPredicate(
        (w) => w.key?.toString().contains('flight_999_') ?? false,
      ),
      findsOneWidget,
    );

    await tester.pump(const Duration(milliseconds: GameConstants.cardMoveMs + 40));
    await tester.pump();

    expect(
      find.byWidgetPredicate(
        (w) => w.key?.toString().contains('flight_999_') ?? false,
      ),
      findsNothing,
    );
  });

  testWidgets('Idle human turn stops highlight pulse after entrance & respects disableAnimations',
      (tester) async {
    final controller = GameController(timing: TimingConfig.instant);
    addTearDown(controller.dispose);
    await tester.runAsync(() async {
      await controller.startMatch(
        const GameConfig(playerCount: 2, goalPointIndex: 0, mode: GameMode.classic),
      );
    });
    controller.hudVisible = true;
    controller.phase = GamePhase.turnWaiting;
    controller.turn.currentPlayer = 0;
    controller.turn.actionEnabled = true;
    controller.turn.animating = false;
    controller.turn.played = false;
    controller.match
      ..color = CardColor.red
      ..lastColor = CardColor.red
      ..type = CardType.number
      ..numberValue = 5;
    controller.players[0].hand
      ..clear()
      ..addAll(const [
        CardModel(id: 501, type: CardType.number, color: CardColor.red, numberValue: 3),
        CardModel(id: 502, type: CardType.number, color: CardColor.red, numberValue: 7),
      ]);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 576,
            height: 800,
            child: GameScreen(
              controller: controller,
              showExitDialog: false,
              hintsEnabled: true,
              onConfirmExit: () {},
              onCancelExit: () {},
            ),
          ),
        ),
      ),
    );

    // Let bounded entrance pulses complete cleanly, leaving 0 continuous idle callbacks.
    await tester.pumpAndSettle();
    expect(SchedulerBinding.instance.transientCallbackCount, 0);
    expect(tester.binding.hasScheduledFrame, isFalse);
    expect(
      find.byWidgetPredicate((w) => w.toString().contains('theme_highlight.png')),
      findsNWidgets(2),
    );
  });

  testWidgets('CPU ColorPicker renders compact roulette pill; ScoreBoard hides arrows & fixes WINS grammar',
      (tester) async {
    final controller = GameController(timing: TimingConfig.instant);
    addTearDown(controller.dispose);
    await tester.runAsync(() async {
      await controller.startMatch(
        const GameConfig(playerCount: 4, goalPointIndex: 0, mode: GameMode.classic),
      );
    });
    controller.hudVisible = true;
    controller.phase = GamePhase.pickingColor;
    controller.turn.currentPlayer = 1; // CPU
    controller.rouletteHighlightedColorIndex = 2;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 576,
            height: 800,
            child: GameScreen(
              controller: controller,
              showExitDialog: false,
              onConfirmExit: () {},
              onCancelExit: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(ColorPickerOverlay), findsOneWidget);
    expect(find.text('PICKING COLORS'), findsOneWidget);

    // Round summary suppresses direction arrows & renders `WINS THE GAME`.
    controller.phase = GamePhase.roundSummary;
    controller.players[1].score = 120;
    controller.lastRoundResult = const RoundScoreResult(
      winnerIndex: 1,
      pointsEarned: 120,
      newWinnerTotal: 120,
      matchEnded: true,
    );
    controller.setPaused(true);
    controller.setPaused(false);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.byType(ScoreBoardOverlay), findsOneWidget);
    expect(find.text('PLAYER 2 WINS THE GAME'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (w) => w.toString().contains('item_arrow_sigle_small.png'),
      ),
      findsNothing,
    );
  });

  testWidgets('Penalty ActionStatusBanner shows warning icon and ResultScreen shows final scores immediately',
      (tester) async {
    final players = [
      PlayerState(index: 0, name: 'PLAYER 1', isHuman: true)..score = 68,
      PlayerState(index: 1, name: 'PLAYER 2', isHuman: false)..score = 202,
    ];

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Stack(
            children: [
              ResultScreen(
                players: players,
                winnerIndex: 1,
                onContinuePressed: () {},
              ),
              const ActionStatusBanner(
                event: StatusBannerEvent(
                  statusKey: 'penalty',
                  title: 'PLAYER 2',
                  subtitle: 'PENALTY 2 CARDS',
                ),
                stageWidth: 576,
                stageHeight: 800,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump(); // First frame (0ms) already shows exact final scores, not 114/38!

    expect(find.text('202 PTS'), findsOneWidget);
    expect(find.text('68 PTS'), findsOneWidget);
    expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
  });

  test('Opening round returns excluded starter card to drawPile leaving 1 initial discard card',
      () async {
    for (var s = 0; s < 15; s++) {
      final events = <GameEvent>[];
      final controller = GameController(
        timing: TimingConfig.instant,
        onEvent: events.add,
      );
      await controller.startMatch(
        const GameConfig(playerCount: 4, goalPointIndex: 0, mode: GameMode.special),
      );
      final realPlays = events.whereType<CardPlayedEvent>().length;
      expect(controller.discardPile.length - realPlays, 1);
      controller.dispose();
    }
  });

  testWidgets('Played card keeps discard count & active color synced until cardMoveMs landing',
      (tester) async {
    const timed = TimingConfig(
      preDealPause: Duration.zero,
      cardDeal: Duration.zero,
      cardMove: Duration(milliseconds: 180),
      aiThink: Duration.zero,
      aiPostDrawPlay: Duration.zero,
      playerReadyDelay: Duration.zero,
      statusLock: Duration(milliseconds: 200),
      roundWinLock: Duration(milliseconds: 200),
      trueSightReveal: Duration(milliseconds: 200),
      colorRouletteStep: Duration.zero,
      colorRouletteHold: Duration.zero,
      lastCardCallTimer: Duration.zero,
      scorePanelHold: Duration(milliseconds: 200),
      charityStep: Duration.zero,
      postShufflePause: Duration.zero,
    );
    final controller = GameController(timing: timed);
    addTearDown(controller.dispose);
    await tester.runAsync(() async {
      await controller.startMatch(
        const GameConfig(playerCount: 2, goalPointIndex: 0, mode: GameMode.classic),
      );
    });
    controller.hudVisible = true;
    controller.phase = GamePhase.turnWaiting;
    controller.turn.currentPlayer = 0;
    controller.turn.actionEnabled = true;
    controller.turn.animating = false;
    controller.turn.played = false;
    controller.match
      ..color = CardColor.red
      ..lastColor = CardColor.red
      ..type = CardType.number
      ..numberValue = 5;

    // Play a matching Yellow 5 while red is active.
    const yellowFive = CardModel(
      id: 777,
      type: CardType.number,
      color: CardColor.yellow,
      numberValue: 5,
    );
    const keepYellow = CardModel(
      id: 778,
      type: CardType.number,
      color: CardColor.yellow,
      numberValue: 2,
    );
    controller.players[0].hand
      ..clear()
      ..addAll(const [yellowFive, keepYellow]);
    final initialDiscardCount = controller.discardPile.length;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 576,
            height: 800,
            child: GameScreen(
              controller: controller,
              showExitDialog: false,
              onConfirmExit: () {},
              onCancelExit: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    // Start playing yellowFive cleanly inside fakeAsync zone.
    controller.playHumanCard(yellowFive);
    await tester.pump(const Duration(milliseconds: 50));

    // Mid-flight: card is marked in-flight, match color stays red, visible count stays pre-landing.
    expect(controller.inFlightDiscardCardId, 777);
    expect(controller.match.color, CardColor.red);
    expect(find.text('$initialDiscardCount'), findsOneWidget);

    // Advance past 180ms cardMove: card lands, count increments, color switches to yellow.
    await tester.pump(const Duration(milliseconds: 150));
    expect(controller.inFlightDiscardCardId, isNull);
    expect(controller.match.color, CardColor.yellow);
    expect(find.text('${initialDiscardCount + 1}'), findsOneWidget);

    // Drain remaining status/AI timers cleanly before tearDown.
    await tester.pump(const Duration(seconds: 1));
  });
}
