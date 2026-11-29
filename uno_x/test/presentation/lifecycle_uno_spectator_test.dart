import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uno_x/cpu/uno_x_cpu.dart';
import 'package:uno_x/engine/uno_x_engine.dart';
import 'package:uno_x/presentation/controllers/game_session_controller.dart';
import 'package:uno_x/presentation/controllers/match_setup_config.dart';
import 'package:uno_x/presentation/controllers/pausable_game_clock.dart';
import 'package:uno_x/presentation/screens/gameplay_screen.dart';
import 'package:uno_x/presentation/screens/results_screen.dart';
import 'package:uno_x/presentation/settings/app_settings.dart';
import 'package:uno_x/presentation/settings/feedback_service.dart';
import 'package:uno_x/presentation/settings/settings_controller.dart';
import 'package:uno_x/presentation/settings/settings_store.dart';

import '../engine/test_helpers.dart';

void main() {
  group('UNO Window, Pause/Restart, Spectator Mode & Results Flow', () {
    testWidgets(
      'temporary UNO button appears only during open window with no countdown, and declares UNO',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(844, 390);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        final settingsCtrl = SettingsController(store: InMemorySettingsStore());
        await settingsCtrl.initialize();

        final state = EngineTestHelper.buildCustomState(
          players: [
            PlayerSpec(
              id: 'human',
              name: 'You',
              kind: PlayerKind.human,
              cardPredicates: [
                EngineTestHelper.numberCard(CardColour.red, 3),
                EngineTestHelper.numberCard(CardColour.blue, 4),
              ],
            ),
            PlayerSpec(
              id: 'cpu_1',
              name: 'CPU 1',
              kind: PlayerKind.cpu,
              cardPredicates: [
                EngineTestHelper.numberCard(CardColour.green, 5),
                EngineTestHelper.numberCard(CardColour.yellow, 6),
              ],
            ),
          ],
          topDiscardPredicate: EngineTestHelper.numberCard(CardColour.red, 9),
        );

        final clock = PausableGameClock();
        final engine = UnoGameEngine.fromState(state: state, clock: clock);
        final session = GameSessionController.fromExisting(
          setupConfig: MatchSetupConfig(totalPlayers: 2),
          engine: engine,
          assignments: CpuMatchAssignments(
            difficultiesByCpuId: {'cpu_1': CpuDifficulty.medium},
            mode: ManualCpuAssignment(
              difficultiesByCpuId: {'cpu_1': CpuDifficulty.medium},
            ),
          ),
          feedbackService: PlatformFeedbackService(),
          settings: settingsCtrl.settings,
          clock: clock,
          delayResolver: (_, _) => const Duration(seconds: 10),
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

        // Initially no UNO button
        expect(find.byKey(const ValueKey('uno_declare_button')), findsNothing);

        // Play Red 3 -> 1 card left -> UNO button appears temporarily
        final card = session.snapshot.viewerHand.first;
        await tester.tap(find.byKey(ValueKey('hand_card_${card.id}')));
        await tester.pump();
        await tester.tap(find.byKey(ValueKey('hand_card_${card.id}')));
        await tester.pump();

        expect(
          find.byKey(const ValueKey('uno_declare_button')),
          findsOneWidget,
        );
        // No visible countdown string
        expect(find.textContaining('2.5'), findsNothing);

        await tester.tap(find.byKey(const ValueKey('uno_declare_button')));
        await tester.pump();

        expect(find.byKey(const ValueKey('uno_declare_button')), findsNothing);
        expect(
          session.snapshot.playerSummaryById('human')!.hasDeclaredUno,
          isTrue,
        );

        session.dispose();
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'Pause stops CPU actions, Restart requires confirmation, and Watch enables spectator speed bar',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(844, 390);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        final settingsCtrl = SettingsController(store: InMemorySettingsStore());
        await settingsCtrl.initialize();

        // 3-player state where human has 1 final playable card
        final state = EngineTestHelper.buildCustomState(
          players: [
            PlayerSpec(
              id: 'human',
              name: 'You',
              kind: PlayerKind.human,
              cardPredicates: [EngineTestHelper.numberCard(CardColour.red, 1)],
            ),
            PlayerSpec(
              id: 'cpu_1',
              name: 'CPU 1',
              kind: PlayerKind.cpu,
              cardPredicates: [
                EngineTestHelper.numberCard(CardColour.red, 2),
                EngineTestHelper.numberCard(CardColour.blue, 3),
              ],
            ),
            PlayerSpec(
              id: 'cpu_2',
              name: 'CPU 2',
              kind: PlayerKind.cpu,
              cardPredicates: [
                EngineTestHelper.numberCard(CardColour.green, 4),
                EngineTestHelper.numberCard(CardColour.yellow, 5),
              ],
            ),
          ],
          topDiscardPredicate: EngineTestHelper.numberCard(CardColour.red, 9),
        );

        final engine = UnoGameEngine.fromState(state: state);
        final session = GameSessionController.fromExisting(
          setupConfig: MatchSetupConfig(totalPlayers: 3),
          engine: engine,
          assignments: CpuMatchAssignments(
            difficultiesByCpuId: {
              'cpu_1': CpuDifficulty.medium,
              'cpu_2': CpuDifficulty.medium,
            },
            mode: ManualCpuAssignment(
              difficultiesByCpuId: {
                'cpu_1': CpuDifficulty.medium,
                'cpu_2': CpuDifficulty.medium,
              },
            ),
          ),
          feedbackService: PlatformFeedbackService(),
          settings: settingsCtrl.settings,
          delayResolver: (_, _) => const Duration(seconds: 10),
        );

        List<PlayerSummary>? completedPlayers;
        List<String>? completedOrder;

        await tester.pumpWidget(
          MaterialApp(
            home: GameplayScreen(
              sessionController: session,
              settingsController: settingsCtrl,
              onMatchCompleted: (players, order) {
                completedPlayers = players;
                completedOrder = order;
              },
              onExitToMainMenu: () {},
            ),
          ),
        );
        await tester.pump();

        // Test Pause & Restart confirmation cancel -> resume
        await tester.tap(find.byKey(const ValueKey('pause_button')));
        await tester.pump();
        expect(session.isPaused, isTrue);
        expect(
          find.byKey(const ValueKey('pause_resume_button')),
          findsOneWidget,
        );

        await tester.tap(find.byKey(const ValueKey('pause_restart_button')));
        await tester.pump();
        expect(find.textContaining('does not save'), findsOneWidget);
        await tester.tap(
          find.byKey(const ValueKey('pause_confirm_cancel_button')),
        );
        await tester.pump();
        await tester.tap(find.byKey(const ValueKey('pause_resume_button')));
        await tester.pump();
        expect(session.isPaused, isFalse);

        // Human plays final Red 1 -> SpectatorChoiceOverlay appears
        final finalCard = session.snapshot.viewerHand.single;
        await tester.tap(find.byKey(ValueKey('hand_card_${finalCard.id}')));
        await tester.pump();
        await tester.tap(find.byKey(ValueKey('hand_card_${finalCard.id}')));
        await tester.pump();

        expect(
          find.byKey(const ValueKey('spectator_watch_button')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('spectator_leave_button')),
          findsOneWidget,
        );
        expect(find.byKey(const ValueKey('spectator_speed_bar')), findsNothing);

        // Tap WATCH -> spectator mode & 1x-4x speed bar appear
        await tester.tap(find.byKey(const ValueKey('spectator_watch_button')));
        await tester.pump();
        expect(session.isSpectatorMode, isTrue);
        expect(find.byKey(const ValueKey('spectator_badge')), findsOneWidget);
        expect(
          find.byKey(const ValueKey('spectator_speed_bar')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('spectator_speed_4x')),
          findsOneWidget,
        );

        await tester.tap(find.byKey(const ValueKey('spectator_speed_4x')));
        await tester.pump();
        expect(session.spectatorSpeed, equals(4.0));
        expect(completedPlayers, isNull);
        expect(completedOrder, isNull);

        session.dispose();
      },
    );

    testWidgets(
      'ResultsScreen shows ordered rankings without points and supports Play Again',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(844, 390);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        var playAgainCalled = false;
        await tester.pumpWidget(
          MaterialApp(
            home: ResultsScreen(
              tableTheme: AppTableTheme.obsidianSlate,
              players: const [
                PlayerSummary(
                  id: 'human',
                  name: 'You',
                  kind: PlayerKind.human,
                  cardCount: 0,
                  finishingPosition: 1,
                  hasDeclaredUno: false,
                ),
                PlayerSummary(
                  id: 'cpu_1',
                  name: 'CPU 1',
                  kind: PlayerKind.cpu,
                  cardCount: 0,
                  finishingPosition: 2,
                  hasDeclaredUno: false,
                ),
              ],
              finishedOrder: const ['human', 'cpu_1'],
              onPlayAgain: () => playAgainCalled = true,
              onMainMenu: () {},
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Match Results'), findsOneWidget);
        expect(find.text('#1'), findsOneWidget);
        expect(find.text('#2'), findsOneWidget);
        expect(find.text('Winner'), findsOneWidget);

        await tester.tap(
          find.byKey(const ValueKey('results_play_again_button')),
        );
        expect(playAgainCalled, isTrue);
      },
    );
  });
}
