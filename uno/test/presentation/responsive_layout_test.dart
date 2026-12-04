import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uno/audio/audio_service.dart';
import 'package:uno/core/configuration/game_config.dart';
import 'package:uno/engine/game_controller.dart';
import 'package:uno/engine/models/card_model.dart';
import 'package:uno/presentation/app/uno_app.dart';
import 'package:uno/presentation/cards/uno_card_widget.dart';
import 'package:uno/presentation/screens/game_screen.dart';
import 'package:uno/presentation/widgets/uno_stage.dart';
import 'package:uno/settings/match_state_store.dart';
import 'package:uno/settings/settings_store.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> verifyNoHandOverlapForScreen({
    required WidgetTester tester,
    required Size screenSize,
    required int sideHandCount,
    required int humanHandCount,
  }) async {
    final controller = GameController(timing: TimingConfig.instant);
    await tester.runAsync(() async {
      await controller.startMatch(
        const GameConfig(
            playerCount: 4, goalPointIndex: 0, mode: GameMode.classic),
      );
    });
    final fullDeck = CardModel.buildStandardDeck(GameMode.classic);

    controller.players[0].hand
      ..clear()
      ..addAll(fullDeck.take(humanHandCount));
    controller.players[1].hand
      ..clear()
      ..addAll(fullDeck.skip(22).take(sideHandCount));
    controller.players[2].hand
      ..clear()
      ..addAll(fullDeck.skip(45).take(9));
    controller.players[3].hand
      ..clear()
      ..addAll(fullDeck.skip(56).take(sideHandCount));
    controller.drawPile
      ..clear()
      ..addAll(fullDeck.skip(80).take(10));
    controller.discardPile
      ..clear()
      ..add(fullDeck[95]);
    controller.hudVisible = true;
    controller.phase = GamePhase.turnWaiting;
    controller.turn.currentPlayer = 0;
    controller.turn.actionEnabled = true;

    final audio = AudioService(settingsStore: SettingsStore(), enableAudio: false);

    tester.view.physicalSize = screenSize;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      MaterialApp(
        home: UnoStage(
          audioService: audio,
          inGame: true,
          gameConfig: controller.config,
          child: GameScreen(
            controller: controller,
            activeStatusBanner: null,
            showExitDialog: false,
            onConfirmExit: () {},
            onCancelExit: () {},
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.text('UNO KING'), findsOneWidget);
    expect(find.text('4 Players | Classic | 100 PTS'), findsOneWidget);

    Rect visualScreenRect(CardModel c) {
      final cardFinder = find.descendant(
        of: find.byKey(ValueKey('card_${c.id}')),
        matching: find.byType(UnoCardWidget),
      );
      final box = tester.renderObject<RenderBox>(cardFinder);
      final transform = box.getTransformTo(null);
      return MatrixUtils.transformRect(transform, Offset.zero & box.size);
    }

    Rect groupBounds(List<CardModel> cards) {
      var rect = visualScreenRect(cards.first);
      for (final c in cards.skip(1)) {
        rect = rect.expandToInclude(visualScreenRect(c));
      }
      return rect;
    }

    final p1Rect = groupBounds(controller.players[0].hand); // Bottom
    final p2Rect = groupBounds(controller.players[1].hand); // Left
    final p3Rect = groupBounds(controller.players[2].hand); // Top
    final p4Rect = groupBounds(controller.players[3].hand); // Right

    // Side hands must never overlap Top or Bottom hands, nor clip off-screen!
    expect(p2Rect.overlaps(p3Rect), isFalse,
        reason: 'P2 overlaps P3 on $screenSize (side=$sideHandCount)');
    expect(p2Rect.overlaps(p1Rect), isFalse,
        reason: 'P2 overlaps P1 on $screenSize (side=$sideHandCount)');
    expect(p4Rect.overlaps(p3Rect), isFalse,
        reason: 'P4 overlaps P3 on $screenSize (side=$sideHandCount)');
    expect(p4Rect.overlaps(p1Rect), isFalse,
        reason: 'P4 overlaps P1 on $screenSize (side=$sideHandCount)');

    // Human cards expand across full available width (just like Top hand) and stay
    // strictly below side hands & inside horizontal screen bounds!
    expect(p1Rect.left, greaterThanOrEqualTo(0.0));
    expect(p1Rect.right, lessThanOrEqualTo(screenSize.width + 0.5));
    expect(p2Rect.bottom, lessThan(p1Rect.top));
    expect(p4Rect.bottom, lessThan(p1Rect.top));

    // Side hands stay fully within screen width.
    expect(p2Rect.left, greaterThanOrEqualTo(0.0));
    expect(p4Rect.right, lessThanOrEqualTo(screenSize.width + 0.5));

    controller.dispose();
  }

  testWidgets('Side and bottom hands fit dynamically without overlap across card counts & screen sizes',
      (tester) async {
    for (final screen in const [
      Size(360, 640),
      Size(360, 800),
      Size(412, 915),
    ]) {
      for (final counts in const [
        [15, 5],
        [18, 10],
        [20, 15],
        [16, 20],
      ]) {
        await verifyNoHandOverlapForScreen(
          tester: tester,
          screenSize: screen,
          sideHandCount: counts[0],
          humanHandCount: counts[1],
        );
      }
    }
  });

  testWidgets('Android Back navigates Options pages cleanly and pauses active match instead of closing',
      (tester) async {
    await tester.pumpWidget(const UnoApp(enableAudio: false));
    await tester.pumpAndSettle();

    // Open Options Page 1 -> Page 2 -> How to Play
    await tester.tap(
      find.byWidgetPredicate((w) => w.toString().contains('button_play.png')),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byWidgetPredicate((w) => w.toString().contains('button_next.png')),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byWidgetPredicate((w) => w.toString().contains('button_tutorial.png')),
    );
    await tester.pumpAndSettle();
    expect(find.text('HOW TO PLAY?'), findsOneWidget);

    // Back from Tutorial -> Page 2 (Mode selection)
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('CLASSIC'), findsOneWidget);

    // Back from Page 2 -> Page 1 (2 PLAYERS / GOAL 100PTS)
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('2 PLAYERS'), findsOneWidget);

    // Back from Page 1 -> Main Menu
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('UNO\nGAMES'), findsOneWidget);

    // Back on Main Menu -> opens EXIT UNO confirm dialog instead of sudden close
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('EXIT UNO'), findsOneWidget);
    await tester.tap(
      find.byWidgetPredicate((w) => w.toString().contains('button_cancel.png')),
    );
    await tester.pumpAndSettle();
    expect(find.text('EXIT UNO'), findsNothing);
  });

  testWidgets('UnoApp automatically restores interrupted match on relaunch and pauses on Back',
      (tester) async {
    // Prepare saved match snapshot in SharedPreferences before launching UnoApp.
    final c = GameController(timing: TimingConfig.instant);
    await tester.runAsync(() async {
      await c.startMatch(
        const GameConfig(
            playerCount: 3, goalPointIndex: 2, mode: GameMode.special),
      );
    });
    c.players[0].score = 55;
    c.players[1].score = 90;
    c.hudVisible = true;
    c.phase = GamePhase.turnWaiting;
    c.turn.currentPlayer = 0;
    final snap = c.exportSnapshot()!;
    c.dispose();

    final store = MatchStateStore();
    await store.saveMatchSnapshot(snap);

    await tester.pumpWidget(UnoApp(enableAudio: false, matchStateStore: store));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    // App opens directly back into the saved active match!
    expect(find.text('UNO KING'), findsOneWidget);
    expect(find.text('3 Players | Special | 300 PTS'), findsOneWidget);
    expect(find.text('55P'), findsOneWidget);
    expect(find.text('90P'), findsOneWidget);

    // Back gesture opens Pause / Exit confirmation instead of discarding match
    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('EXIT GAME'), findsOneWidget);

    // Cancel resumes match cleanly
    await tester.tap(
      find.byWidgetPredicate((w) => w.toString().contains('button_cancel.png')),
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('EXIT GAME'), findsNothing);
    expect(find.text('UNO KING'), findsOneWidget);
  });
}
