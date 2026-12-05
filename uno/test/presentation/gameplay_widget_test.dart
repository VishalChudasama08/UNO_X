import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uno/core/configuration/game_config.dart';
import 'package:uno/engine/game_controller.dart';
import 'package:uno/engine/models/player_state.dart';
import 'package:uno/presentation/overlays/color_picker_overlay.dart';
import 'package:uno/presentation/overlays/exit_dialog.dart';
import 'package:uno/presentation/screens/game_screen.dart';
import 'package:uno/presentation/screens/result_screen.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('GameScreen renders 4-player seats, new card back/arrows, live counts, ColorPicker, and ExitDialog',
      (tester) async {
    final controller = GameController(timing: TimingConfig.instant);
    await tester.runAsync(() async {
      await controller.startMatch(
        const GameConfig(playerCount: 4, goalPointIndex: 0, mode: GameMode.special),
      );
    });
    // Ensure a human-visible turn state for UI assertions.
    controller.hudVisible = true;
    controller.phase = GamePhase.pickingColor;
    controller.turn.currentPlayer = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FittedBox(
            child: SizedBox(
              width: 768,
              height: 1024,
              child: GameScreen(
                controller: controller,
                activeStatusBanner: null,
                showExitDialog: false,
                onConfirmExit: () {},
                onCancelExit: () {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('PLAYER 1'), findsOneWidget);
    expect(find.text('PLAYER 2 (50%)'), findsOneWidget);
    expect(find.text('PLAYER 3 (50%)'), findsOneWidget);
    expect(find.text('PLAYER 4 (50%)'), findsOneWidget);
    expect(find.text('${controller.drawPile.length}'), findsWidgets);
    expect(find.text('${controller.discardPile.length}'), findsWidgets);
    expect(find.text('${controller.players[0].hand.length}C'), findsWidgets);
    expect(find.text('${controller.players[0].score}P'), findsWidgets);
    expect(
      find.byWidgetPredicate(
        (w) => w.toString().contains('uno_card_back_side.png'),
      ),
      findsWidgets,
    );
    expect(
      find.byWidgetPredicate(
        (w) => w.toString().contains('item_arrow_sigle_small.png'),
      ),
      findsNWidgets(4),
    );
    expect(find.byType(ColorPickerOverlay), findsOneWidget);
    expect(find.text('PICK COLORS'), findsOneWidget);

    // Show ExitDialog
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FittedBox(
            child: SizedBox(
              width: 768,
              height: 1024,
              child: GameScreen(
                controller: controller,
                activeStatusBanner: null,
                showExitDialog: true,
                onConfirmExit: () {},
                onCancelExit: () {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(ExitDialog), findsOneWidget);
    expect(find.text('EXIT GAME'), findsOneWidget);

    controller.dispose();
  });

  testWidgets('ResultScreen shows all players ranked with winner trophy and continues',
      (tester) async {
    var continued = false;
    final players = [
      PlayerState(index: 0, name: 'PLAYER 1', isHuman: true)..score = 60,
      PlayerState(index: 1, name: 'PLAYER 2', isHuman: false)..score = 125,
      PlayerState(index: 2, name: 'PLAYER 3', isHuman: false)..score = 85,
      PlayerState(index: 3, name: 'PLAYER 4', isHuman: false)..score = 40,
    ];

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FittedBox(
            child: SizedBox(
              width: 768,
              height: 1024,
              child: ResultScreen(
                players: players,
                winnerIndex: 1,
                onContinuePressed: () => continued = true,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('GAME OVER'), findsOneWidget);
    expect(find.text('PLAYER 1'), findsOneWidget);
    expect(find.text('PLAYER 2'), findsOneWidget);
    expect(find.text('PLAYER 3'), findsOneWidget);
    expect(find.text('PLAYER 4'), findsOneWidget);
    expect(find.text('125 PTS'), findsOneWidget);
    expect(find.text('85 PTS'), findsOneWidget);
    expect(find.text('60 PTS'), findsOneWidget);
    expect(find.text('40 PTS'), findsOneWidget);
    expect(find.byIcon(Icons.emoji_events_rounded), findsOneWidget);

    final continueBtn = find.byWidgetPredicate(
      (w) => w.toString().contains('button_continue.png'),
    );
    await tester.tap(continueBtn);
    expect(continued, isTrue);
  });
}
