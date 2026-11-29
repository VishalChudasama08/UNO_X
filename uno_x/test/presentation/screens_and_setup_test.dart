import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uno_x/cpu/uno_x_cpu.dart';
import 'package:uno_x/engine/uno_x_engine.dart';
import 'package:uno_x/presentation/app/uno_x_app.dart';
import 'package:uno_x/presentation/controllers/game_session_controller.dart';
import 'package:uno_x/presentation/controllers/match_setup_config.dart';
import 'package:uno_x/presentation/screens/gameplay_screen.dart';
import 'package:uno_x/presentation/settings/app_settings.dart';
import 'package:uno_x/presentation/settings/feedback_service.dart';
import 'package:uno_x/presentation/settings/settings_controller.dart';
import 'package:uno_x/presentation/settings/settings_store.dart';

void main() {
  group('Navigation, Setup, Settings & Responsive Table Layouts', () {
    testWidgets('Welcome -> Main Menu -> How to Play -> Settings persistence', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(844, 390);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final store = InMemorySettingsStore();
      final settings = SettingsController(store: store);
      await settings.initialize();

      await tester.pumpWidget(UnoXApp(settingsController: settings));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('welcome_play_button')));
      await tester.pumpAndSettle();

      // How to Play
      await tester.tap(find.byKey(const ValueKey('menu_how_to_play_button')));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('5. Flexible +2 Stacking & Last-Chance Draw'),
        160,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.textContaining('Last-Chance Draw'), findsWidgets);
      await tester.scrollUntilVisible(
        find.text('6. Skip, Reverse & Custom Skip Everyone'),
        160,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.textContaining('Skip Everyone'), findsWidgets);

      await tester.pageBack();
      await tester.pumpAndSettle();

      // Settings toggles & persistence check
      await tester.tap(find.byKey(const ValueKey('menu_settings_button')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('settings_music_switch')));
      final animSwitch = find.byKey(
        const ValueKey('settings_animations_switch'),
      );
      await tester.ensureVisible(animSwitch);
      await tester.pumpAndSettle();
      await tester.tap(animSwitch);
      final emeraldChip = find.byKey(const ValueKey('theme_chip_emeraldFelt'));
      await tester.ensureVisible(emeraldChip);
      await tester.pumpAndSettle();
      await tester.tap(emeraldChip);
      await tester.pumpAndSettle();

      final reloaded = SettingsController(store: store);
      await reloaded.initialize();
      expect(reloaded.settings.musicEnabled, isFalse);
      expect(reloaded.settings.animationsEnabled, isFalse);
      expect(reloaded.settings.tableTheme, equals(AppTableTheme.emeraldFelt));
    });

    testWidgets(
      'Game Setup supports 2-4 players, Manual, Balanced Random, and Custom % validation',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(844, 390);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        final settings = SettingsController(store: InMemorySettingsStore());
        await settings.initialize();

        await tester.pumpWidget(
          UnoXApp(
            settingsController: settings,
            delayResolver: (_, _) => Duration.zero,
            engineRandomSource: SeededRandomSource(42),
            assignmentRandomSource: SeededRandomSource(43),
            cpuDecisionRandomSource: SeededRandomSource(44),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const ValueKey('welcome_play_button')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('menu_play_button')));
        await tester.pumpAndSettle();

        // Select 3 players + Manual mode
        await tester.tap(find.byKey(const ValueKey('player_count_3')));
        await tester.tap(find.byKey(const ValueKey('cpu_mode_manual')));
        await tester.pumpAndSettle();

        expect(find.byKey(const ValueKey('manual_cpu_1_easy')), findsOneWidget);
        expect(find.byKey(const ValueKey('manual_cpu_2_hard')), findsOneWidget);
        expect(find.byKey(const ValueKey('manual_cpu_3_hard')), findsNothing);

        // Switch to Custom % and enter invalid sum (90%)
        final customChip = find.byKey(const ValueKey('cpu_mode_custom'));
        await tester.ensureVisible(customChip);
        await tester.pumpAndSettle();
        await tester.tap(customChip);
        await tester.pumpAndSettle();
        final hardInput = find.byKey(const ValueKey('custom_hard_input'));
        await tester.ensureVisible(hardInput);
        await tester.enterText(hardInput, '50');
        await tester.pumpAndSettle();

        expect(find.text('Total: 90%'), findsOneWidget);
        expect(
          find.byKey(const ValueKey('custom_dist_error_text')),
          findsOneWidget,
        );

        final startBtn = tester.widget<ElevatedButton>(
          find.byKey(const ValueKey('start_match_button')),
        );
        expect(startBtn.onPressed, isNull);

        // Fix to 60% -> total 100% -> enabled
        await tester.enterText(
          find.byKey(const ValueKey('custom_hard_input')),
          '60',
        );
        await tester.pumpAndSettle();
        expect(find.text('Total: 100%'), findsOneWidget);

        await tester.tap(find.byKey(const ValueKey('start_match_button')));
        await tester.pumpAndSettle();

        // Gameplay table mounted cleanly with 2 opponent seats (3 players)
        expect(find.byKey(const ValueKey('human_hand_widget')), findsOneWidget);
        expect(find.byKey(const ValueKey('player_seat_cpu_1')), findsOneWidget);
        expect(find.byKey(const ValueKey('player_seat_cpu_2')), findsOneWidget);
      },
    );

    testWidgets(
      'Gameplay table renders cleanly for 2, 3, and 4 players on compact 640x360 landscape without hiding difficulty',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(640, 360);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        final settingsCtrl = SettingsController(store: InMemorySettingsStore());
        await settingsCtrl.initialize();

        for (final total in [2, 3, 4]) {
          final session = GameSessionController(
            setupConfig: MatchSetupConfig(
              totalPlayers: total,
              cpuSetupMode: CpuSetupModeChoice.manual,
              manualDifficulties: const {
                'cpu_1': CpuDifficulty.hard,
                'cpu_2': CpuDifficulty.easy,
                'cpu_3': CpuDifficulty.medium,
              },
            ),
            feedbackService: PlatformFeedbackService(),
            settings: settingsCtrl.settings,
            engineRandomSource: SeededRandomSource(10 + total),
            assignmentRandomSource: SeededRandomSource(20 + total),
            cpuDecisionRandomSource: SeededRandomSource(30 + total),
            firstPlayerPolicy: const FixedFirstPlayerPolicy('human'),
            delayResolver: (_, _) => const Duration(milliseconds: 500),
          );

          await tester.pumpWidget(
            MaterialApp(
              home: GameplayScreen(
                sessionController: session,
                settingsController: settingsCtrl,
                onMatchCompleted: (_, _) {},
                onExitToMainMenu: () {},
              ),
            ),
          );
          await tester.pump();

          for (var c = 1; c <= total - 1; c++) {
            expect(find.byKey(ValueKey('player_seat_cpu_$c')), findsOneWidget);
          }
          // CPU difficulty labels must remain hidden during gameplay!
          expect(find.text('Hard'), findsNothing);
          expect(find.text('Easy'), findsNothing);
          expect(find.text('Medium'), findsNothing);
          // Spectator speed bar must NOT appear during normal play.
          expect(
            find.byKey(const ValueKey('spectator_speed_bar')),
            findsNothing,
          );

          session.dispose();
          await tester.pumpAndSettle();
        }
      },
    );
  });
}
