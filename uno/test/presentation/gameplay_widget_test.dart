import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uno/core/configuration/game_config.dart';
import 'package:uno/engine/game_controller.dart';
import 'package:uno/presentation/overlays/color_picker_overlay.dart';
import 'package:uno/presentation/overlays/exit_dialog.dart';
import 'package:uno/presentation/screens/game_screen.dart';
import 'package:uno/presentation/screens/result_screen.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('GameScreen renders 4-player seats, ColorPicker, and ExitDialog',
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
    expect(find.text('PLAYER 2'), findsOneWidget);
    expect(find.text('PLAYER 3'), findsOneWidget);
    expect(find.text('PLAYER 4'), findsOneWidget);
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

  testWidgets('ResultScreen animates score and invokes continue', (tester) async {
    var continued = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FittedBox(
            child: SizedBox(
              width: 768,
              height: 1024,
              child: ResultScreen(
                humanScore: 145,
                onContinuePressed: () => continued = true,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('GAME OVER'), findsOneWidget);
    expect(find.text('145PTS'), findsOneWidget);

    final continueBtn = find.byWidgetPredicate(
      (w) => w.toString().contains('button_continue.png'),
    );
    await tester.tap(continueBtn);
    expect(continued, isTrue);
  });
}
