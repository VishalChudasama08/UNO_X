import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uno/audio/audio_service.dart';
import 'package:uno/core/configuration/game_config.dart';
import 'package:uno/engine/game_controller.dart';
import 'package:uno/presentation/app/uno_app.dart';
import 'package:uno/presentation/screens/game_screen.dart';
import 'package:uno/presentation/screens/options_screen.dart';
import 'package:uno/presentation/widgets/uno_stage.dart';
import 'package:uno/settings/settings_store.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('SettingsStore persists and clamps per-CPU intelligences', () async {
    final store = SettingsStore();
    await store.init();
    expect(store.cpuIntelligences, const [GameConfig.defaultCpuIntelligence]);

    await store.setCpuIntelligences(const [0, 75, 130, -5]);

    final reloaded = SettingsStore();
    await reloaded.init();
    expect(reloaded.cpuIntelligences, const [0, 75, 100, 0]);
  });

  testWidgets(
      'Options Page 2 CPU Intelligence dropdown expands, adjusts independently, respects player count, and never overlaps Start/Tutorial',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    var config = const GameConfig(
      playerCount: 4,
      goalPointIndex: 0,
      mode: GameMode.classic,
    );
    final audioService = AudioService(
      settingsStore: SettingsStore(),
      enableAudio: false,
    );
    addTearDown(audioService.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) {
            return UnoStage(
              audioService: audioService,
              child: OptionsScreen(
                config: config,
                onConfigChanged: (next) => setState(() => config = next),
                onButtonSound: () {},
                onFlipSound: () {},
                onStartGame: () {},
              ),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Advance Page 1 (Players/Goal) -> Page 2 (Mode Selection / Third Screen).
    final nextButton = find.byWidgetPredicate(
      (w) => w.toString().contains('button_next.png'),
    );
    await tester.tap(nextButton);
    await tester.pumpAndSettle();

    // Collapsed initially.
    expect(find.byKey(const ValueKey('cpu_intelligence_toggle')), findsOneWidget);
    expect(find.byKey(const ValueKey('cpu_intelligence_panel')), findsNothing);
    expect(find.byType(Slider), findsNothing);

    // Expand CPU Intelligence dropdown -> 3 sliders for 4 players (Players 2..4).
    await tester.tap(find.byKey(const ValueKey('cpu_intelligence_toggle')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('cpu_intelligence_panel')), findsOneWidget);
    expect(find.text('PLAYER 2'), findsOneWidget);
    expect(find.text('PLAYER 3'), findsOneWidget);
    expect(find.text('PLAYER 4'), findsOneWidget);
    expect(find.byType(Slider), findsNWidgets(3));

    // Verify no overlap with START or Tutorial (?) buttons.
    final panelRect =
        tester.getRect(find.byKey(const ValueKey('cpu_intelligence_panel')));
    final startRect = tester.getRect(
      find.byWidgetPredicate((w) => w.toString().contains('button_start.png')),
    );
    final tutorialRect = tester.getRect(
      find.byWidgetPredicate((w) => w.toString().contains('button_tutorial.png')),
    );
    expect(panelRect.overlaps(startRect), isFalse);
    expect(panelRect.overlaps(tutorialRect), isFalse);
    expect(panelRect.bottom, lessThan(startRect.top));

    // Drag CPU 3 (index 1) slider and confirm CPU 2 & CPU 4 remain unchanged.
    final slider1Rect = tester.getRect(find.byKey(const ValueKey('cpu_slider_1')));
    await tester.dragFrom(
      slider1Rect.center,
      Offset(slider1Rect.width * 0.4, 0),
    );
    await tester.pumpAndSettle();

    expect(config.normalizedCpuIntelligences[0], 50);
    expect(config.normalizedCpuIntelligences[1], greaterThan(70));
    expect(config.normalizedCpuIntelligences[2], 50);

    // Drag CPU 2 (index 0) near 0%.
    final slider0Rect = tester.getRect(find.byKey(const ValueKey('cpu_slider_0')));
    await tester.dragFrom(
      slider0Rect.center,
      Offset(-slider0Rect.width * 0.45, 0),
    );
    await tester.pumpAndSettle();
    expect(config.normalizedCpuIntelligences[0], lessThan(15));
    final savedP2 = config.normalizedCpuIntelligences[0];

    // Switch back to Page 1 via Android back and reduce 4P -> 2P -> 3P cleanly.
    final optionsState = tester.state<OptionsScreenState>(find.byType(OptionsScreen));
    expect(optionsState.handleBack(), isTrue);
    await tester.pumpAndSettle();

    final leftArrow = find
        .byWidgetPredicate((w) => w.toString().contains('button_arrow_left.png'))
        .first;
    await tester.tap(leftArrow); // 4 -> 3
    await tester.pump();
    await tester.tap(leftArrow); // 3 -> 2
    await tester.pump();
    expect(find.text('2 PLAYERS'), findsOneWidget);

    await tester.tap(nextButton);
    await tester.pumpAndSettle();
    expect(find.text('PLAYER 2'), findsOneWidget);
    expect(find.text('PLAYER 3'), findsNothing);
    expect(find.text('PLAYER 4'), findsNothing);
    expect(find.byType(Slider), findsOneWidget);
    expect(config.normalizedCpuIntelligences, [savedP2]);
  });

  testWidgets('UnoApp persists CPU intelligences configured on Third Screen across rebuilds',
      (tester) async {
    await tester.pumpWidget(const UnoApp(enableAudio: false));
    await tester.pumpAndSettle();

    await tester.tap(find.byWidgetPredicate((w) => w.toString().contains('button_play.png')));
    await tester.pumpAndSettle();

    // 2P -> 3P so we have 2 CPU sliders.
    final rightArrow = find
        .byWidgetPredicate((w) => w.toString().contains('button_arrow_right.png'))
        .first;
    await tester.tap(rightArrow);
    await tester.pump();
    expect(find.text('3 PLAYERS'), findsOneWidget);

    await tester.tap(find.byWidgetPredicate((w) => w.toString().contains('button_next.png')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('cpu_intelligence_toggle')));
    await tester.pumpAndSettle();

    final slider1Rect = tester.getRect(find.byKey(const ValueKey('cpu_slider_1')));
    await tester.dragFrom(
      slider1Rect.center,
      Offset(slider1Rect.width * 0.45, 0),
    );
    await tester.pumpAndSettle();

    final valueText = tester.widget<Text>(find.byKey(const ValueKey('cpu_value_1'))).data!;
    final numericVal = int.parse(valueText.replaceAll('%', ''));
    expect(numericVal, greaterThan(80));

    // Verify SharedPreferences stored both values via SettingsStore.
    final store = SettingsStore();
    await store.init();
    expect(store.cpuIntelligences, [50, numericVal]);
  });

  testWidgets('GameScreen shows CPU intelligence percentage after each CPU name',
      (tester) async {
    final controller = GameController(timing: TimingConfig.instant);
    addTearDown(controller.dispose);
    await tester.runAsync(() async {
      await controller.startMatch(
        const GameConfig(
          playerCount: 4,
          goalPointIndex: 0,
          mode: GameMode.classic,
          cpuIntelligences: [4, 50, 98],
        ),
      );
    });
    controller.hudVisible = true;
    controller.phase = GamePhase.turnWaiting;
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
    expect(find.text('PLAYER 2 (4%)'), findsOneWidget);
    expect(find.text('PLAYER 3 (50%)'), findsOneWidget);
    expect(find.text('PLAYER 4 (98%)'), findsOneWidget);
  });
}
