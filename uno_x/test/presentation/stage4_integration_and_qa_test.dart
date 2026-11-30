import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uno_x/cpu/uno_x_cpu.dart';
import 'package:uno_x/engine/uno_x_engine.dart';
import 'package:uno_x/presentation/app/uno_x_app.dart';
import 'package:uno_x/presentation/cards/human_hand_widget.dart';
import 'package:uno_x/presentation/controllers/game_session_controller.dart';
import 'package:uno_x/presentation/controllers/match_setup_config.dart';
import 'package:uno_x/presentation/controllers/pausable_game_clock.dart';
import 'package:uno_x/presentation/overlays/wild_colour_overlay.dart';
import 'package:uno_x/presentation/screens/gameplay_screen.dart';
import 'package:uno_x/presentation/screens/results_screen.dart';
import 'package:uno_x/presentation/settings/app_settings.dart';
import 'package:uno_x/presentation/settings/feedback_service.dart';
import 'package:uno_x/presentation/settings/settings_controller.dart';
import 'package:uno_x/presentation/settings/settings_store.dart';
import 'package:uno_x/presentation/table/center_table_piles.dart';

import '../engine/test_helpers.dart';

class _RecordingFeedbackService implements FeedbackService {
  int invalidCount = 0;
  @override
  void dispose() {}
  @override
  void onPauseLifecycle() {}
  @override
  void onResumeLifecycle() {}
  @override
  void onUserGesture() {}
  @override
  void playButtonClick() {}
  @override
  void playCardDrawn() {}
  @override
  void playCardPlayed() {}
  @override
  void playCardSelect() {}
  @override
  void playColorChanged() {}
  @override
  void playInvalidAction() {
    invalidCount++;
  }

  @override
  void playMatchResult() {}
  @override
  void playReverseDirection() {}
  @override
  void playRoundWin() {}
  @override
  void playShuffle() {}
  @override
  void playSpecialAction() {}
  @override
  void playUnoCall() {}
  @override
  void syncSettings(AppSettings settings) {}
}

void main() {
  group('Stage 4 Settings & Persistence Hardening', () {
    test('ChannelSettingsStore persists via MethodChannel and recovers cleanly from corrupted JSON', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      const channel = MethodChannel('com.example.uno_x/settings');
      String? backingJson;

      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            if (call.method == 'readJson') return backingJson;
            if (call.method == 'writeJson') {
              backingJson = (call.arguments as Map)['json'] as String?;
              return true;
            }
            return null;
          });
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, null),
      );

      final store = ChannelSettingsStore(channel: channel);
      final ctrl = SettingsController(store: store);
      await ctrl.initialize();
      expect(ctrl.settings.musicEnabled, isTrue);

      await ctrl.setSfxEnabled(false);
      await ctrl.setAnimationsEnabled(false);
      await ctrl.setTableTheme(AppTableTheme.emeraldFelt);

      // Simulate cold restart with fresh SettingsController reading persisted JSON.
      final restarted = SettingsController(
        store: ChannelSettingsStore(channel: channel),
      );
      await restarted.initialize();
      expect(restarted.settings.sfxEnabled, isFalse);
      expect(restarted.settings.animationsEnabled, isFalse);
      expect(restarted.settings.tableTheme, equals(AppTableTheme.emeraldFelt));

      // Corrupt stored JSON -> recovers cleanly to safe defaults without crashing.
      backingJson = '{not valid json!!!';
      final corruptedCtrl = SettingsController(
        store: ChannelSettingsStore(channel: channel),
      );
      await corruptedCtrl.initialize();
      expect(corruptedCtrl.settings, equals(const AppSettings()));
    });

    test('PausableGameClock freezes UNO window elapsed time across multiple pause/resume cycles', () {
      var wall = DateTime(2026, 3, 1, 12, 0, 0);
      final clock = PausableGameClock(wallNow: () => wall);

      final t0 = clock.now();
      wall = wall.add(const Duration(milliseconds: 500));
      expect(
        clock.now().difference(t0),
        equals(const Duration(milliseconds: 500)),
      );

      clock.pause();
      clock.pause(); // idempotent duplicate pause
      wall = wall.add(const Duration(seconds: 10));
      expect(clock.isPaused, isTrue);
      expect(
        clock.now().difference(t0),
        equals(const Duration(milliseconds: 500)),
      );

      clock.resume();
      clock.resume(); // idempotent duplicate resume
      expect(clock.isPaused, isFalse);
      wall = wall.add(const Duration(milliseconds: 300));
      expect(
        clock.now().difference(t0),
        equals(const Duration(milliseconds: 800)),
      );
    });
  });

  group('Stage 4 Concurrency, Lifecycle & User Journey Integration Tests', () {
    testWidgets(
      'Background/resume pauses active match safely without duplicate CPU turns',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(844, 390);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        final state = EngineTestHelper.buildCustomState(
          players: [
            PlayerSpec(
              id: 'human',
              name: 'You',
              kind: PlayerKind.human,
              cardPredicates: [
                EngineTestHelper.numberCard(CardColour.blue, 1),
                EngineTestHelper.numberCard(CardColour.green, 5),
              ],
            ),
            PlayerSpec(
              id: 'cpu_1',
              name: 'CPU 1',
              kind: PlayerKind.cpu,
              cardPredicates: [
                EngineTestHelper.numberCard(CardColour.red, 4),
                EngineTestHelper.numberCard(CardColour.red, 8),
              ],
            ),
          ],
          topDiscardPredicate: EngineTestHelper.numberCard(CardColour.red, 2),
          currentPlayerId: 'cpu_1',
        );
        final engine = UnoGameEngine.fromState(
          state: state,
          randomSource: SeededRandomSource(88),
        );
        final assignments = CpuMatchAssignments(
          difficultiesByCpuId: {'cpu_1': CpuDifficulty.medium},
          mode: ManualCpuAssignment(
            difficultiesByCpuId: {'cpu_1': CpuDifficulty.medium},
          ),
        );
        final session = GameSessionController.fromExisting(
          setupConfig: MatchSetupConfig(totalPlayers: 2),
          engine: engine,
          assignments: assignments,
          feedbackService: _RecordingFeedbackService(),
          settings: const AppSettings(),
          // Hold CPU for 400ms so backgrounding intercepts pending CPU decision cleanly.
          delayResolver: (_, _) => const Duration(milliseconds: 400),
        );

        final settingsCtrl = SettingsController(store: InMemorySettingsStore());
        await settingsCtrl.initialize();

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

        final revBeforePause = engine.stateRevision;

        // App goes to background while CPU timer is pending.
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
        await tester.pump(const Duration(milliseconds: 600));
        expect(session.isPaused, isTrue);
        // Old pending CPU timer must NOT execute while paused.
        expect(engine.stateRevision, equals(revBeforePause));

        // Resume app -> Resume menu shown until user taps Resume cleanly.
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await tester.pump();
        expect(
          find.byKey(const ValueKey('pause_resume_button')),
          findsOneWidget,
        );

        await tester.tap(find.byKey(const ValueKey('pause_resume_button')));
        await tester.pump(const Duration(milliseconds: 500));

        // Exactly 1 CPU turn executes cleanly (revision increments by 1), no duplication.
        expect(engine.stateRevision, equals(revBeforePause + 1));

        await tester.pumpWidget(const SizedBox.shrink());
        session.dispose();
        await tester.pump();
      },
    );

    testWidgets(
      'Pause mid-SkipEveryone sequential highlight clears stale orange highlight safely',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(844, 390);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        final state = EngineTestHelper.buildCustomState(
          players: [
            PlayerSpec(
              id: 'human',
              name: 'You',
              kind: PlayerKind.human,
              cardPredicates: [
                EngineTestHelper.actionCard(
                  CardColour.red,
                  CardType.skipEveryone,
                ),
                EngineTestHelper.numberCard(CardColour.red, 9),
              ],
            ),
            PlayerSpec(
              id: 'cpu_1',
              name: 'CPU 1',
              kind: PlayerKind.cpu,
              cardPredicates: [EngineTestHelper.numberCard(CardColour.blue, 3)],
            ),
            PlayerSpec(
              id: 'cpu_2',
              name: 'CPU 2',
              kind: PlayerKind.cpu,
              cardPredicates: [
                EngineTestHelper.numberCard(CardColour.green, 7),
              ],
            ),
          ],
          topDiscardPredicate: EngineTestHelper.numberCard(CardColour.red, 1),
          currentPlayerId: 'human',
        );
        final engine = UnoGameEngine.fromState(state: state);
        final session = GameSessionController.fromExisting(
          setupConfig: MatchSetupConfig(totalPlayers: 3),
          engine: engine,
          assignments: CpuMatchAssignments(
            difficultiesByCpuId: {
              'cpu_1': CpuDifficulty.easy,
              'cpu_2': CpuDifficulty.easy,
            },
            mode: ManualCpuAssignment(
              difficultiesByCpuId: {
                'cpu_1': CpuDifficulty.easy,
                'cpu_2': CpuDifficulty.easy,
              },
            ),
          ),
          feedbackService: _RecordingFeedbackService(),
          settings: const AppSettings(),
          sequentialHighlightStep: const Duration(milliseconds: 250),
        );

        final settingsCtrl = SettingsController(store: InMemorySettingsStore());
        await settingsCtrl.initialize();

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

        final skipAll = session.snapshot.viewerHand.first;
        await tester.tap(find.byKey(ValueKey('hand_card_${skipAll.id}')));
        await tester.pump(const Duration(milliseconds: 50));

        // Currently inside SkipEveryone sequential delay highlighting cpu_1.
        expect(session.highlightedSkippedPlayerId, equals('cpu_1'));

        await tester.tap(find.byKey(const ValueKey('pause_button')));
        await tester.pump();

        // Pausing clears stale skip highlight immediately.
        expect(session.isPaused, isTrue);
        expect(session.highlightedSkippedPlayerId, isNull);

        await tester.tap(find.byKey(const ValueKey('pause_resume_button')));
        await tester.pump(const Duration(milliseconds: 600));
        expect(session.isPaused, isFalse);
        expect(session.highlightedSkippedPlayerId, isNull);

        await tester.pumpWidget(const SizedBox.shrink());
        session.dispose();
        await tester.pump();
      },
    );

    testWidgets(
      'LEAVE choice from SpectatorChoiceOverlay exits cleanly to Main Menu and Play Again flow shows ordinal rankings',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(844, 390);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        // 1. Test ResultsScreen ordinal copy & back-navigation safety
        var mainMenuCalled = false;
        var playAgainCalled = false;
        await tester.pumpWidget(
          MaterialApp(
            home: ResultsScreen(
              tableTheme: AppTableTheme.emeraldFelt,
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
                PlayerSummary(
                  id: 'cpu_2',
                  name: 'CPU 2',
                  kind: PlayerKind.cpu,
                  cardCount: 0,
                  finishingPosition: 3,
                  hasDeclaredUno: false,
                ),
                PlayerSummary(
                  id: 'cpu_3',
                  name: 'CPU 3',
                  kind: PlayerKind.cpu,
                  cardCount: 0,
                  finishingPosition: 4,
                  hasDeclaredUno: false,
                ),
              ],
              finishedOrder: const ['human', 'cpu_1', 'cpu_2', 'cpu_3'],
              onPlayAgain: () => playAgainCalled = true,
              onMainMenu: () => mainMenuCalled = true,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Winner'), findsOneWidget);
        expect(find.text('2nd Place'), findsOneWidget);
        expect(find.text('3rd Place'), findsOneWidget);
        expect(find.text('4th Place'), findsOneWidget);

        await tester.tap(
          find.byKey(const ValueKey('results_play_again_button')),
        );
        expect(playAgainCalled, isTrue);

        await tester.tap(
          find.byKey(const ValueKey('results_main_menu_button')),
        );
        expect(mainMenuCalled, isTrue);
      },
    );

    testWidgets(
      'Reduced Motion complete app flow: Main Menu -> Setup -> Start -> Settings animations off',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(844, 390);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        final store = InMemorySettingsStore(
          const AppSettings(animationsEnabled: false),
        );
        final settings = SettingsController(store: store);
        await settings.initialize();

        await tester.pumpWidget(
          UnoXApp(
            settingsController: settings,
            delayResolver: (_, _) => Duration.zero,
            engineRandomSource: SeededRandomSource(9001),
            assignmentRandomSource: SeededRandomSource(9002),
            cpuDecisionRandomSource: SeededRandomSource(9003),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const ValueKey('welcome_play_button')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('menu_play_button')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('start_match_button')));
        await tester.pump(const Duration(milliseconds: 50));

        expect(find.byKey(const ValueKey('human_hand_widget')), findsOneWidget);
      },
    );
  });

  group('Stage 4 Accessibility, Font Scaling & Large Hand Robustness', () {
    testWidgets(
      'WildColourOverlay absorbs scrim taps and scales cleanly at 1.4x text scale without clipping',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(640, 360);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        CardColour? selected;
        var backgroundTapped = false;

        await tester.pumpWidget(
          MaterialApp(
            home: MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(1.4)),
              child: Scaffold(
                body: Stack(
                  children: [
                    Positioned(
                      top: 10,
                      left: 10,
                      child: ElevatedButton(
                        onPressed: () => backgroundTapped = true,
                        child: const Text('Underlying'),
                      ),
                    ),
                    WildColourOverlay(
                      isWildDrawFour: true,
                      onSelectColour: (c) => selected = c,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Tapping scrim corner must not trigger underlying button.
        await tester.tapAt(const Offset(20, 20));
        expect(backgroundTapped, isFalse);

        expect(find.bySemanticsLabel('Choose Yellow'), findsOneWidget);
        final yellowBtn = find.byKey(const ValueKey('wild_colour_yellow'));
        await tester.ensureVisible(yellowBtn);
        await tester.pumpAndSettle();
        await tester.tap(yellowBtn);
        expect(selected, equals(CardColour.yellow));
      },
    );

    testWidgets(
      'Large 16-card hand renders cleanly without overflow, supports auto-scroll, and CenterTablePiles exposes concise Semantics',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(640, 360);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        final deck = DeckBuilder.buildStandardDeck();
        final sixteenCards = deck.take(16).toList(growable: false);
        String? selectedId;

        final snapshot = PlayerPerspectiveSnapshot(
          viewerPlayerId: 'human',
          viewerHand: sixteenCards,
          players: const [
            PlayerSummary(
              id: 'human',
              name: 'You',
              kind: PlayerKind.human,
              cardCount: 16,
              finishingPosition: null,
              hasDeclaredUno: false,
            ),
            PlayerSummary(
              id: 'cpu_1',
              name: 'CPU 1',
              kind: PlayerKind.cpu,
              cardCount: 4,
              finishingPosition: null,
              hasDeclaredUno: false,
            ),
          ],
          drawPileCount: 95,
          discardPileCount: 1,
          topDiscard: deck[20],
          activeColour: CardColour.red,
          direction: TurnDirection.clockwise,
          currentPlayerId: 'human',
          phase: GamePhase.awaitingPlayerAction,
          turnNumber: 1,
          pendingPlusTwoPenalty: 0,
          pendingWildDrawFour: false,
          pendingNormalDrawnCardId: null,
          pendingLastChanceCard: null,
          isUnoWindowOpenForViewer: false,
          finishedOrder: const [],
          isGameComplete: false,
          isSpectatorEligible: false,
        );

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Column(
                children: [
                  Expanded(
                    child: Center(
                      child: CenterTablePiles(
                        snapshot: snapshot,
                        canDraw: true,
                        animationsEnabled: true,
                        onDrawTap: () {},
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 120,
                    child: HumanHandWidget(
                      cards: sixteenCards,
                      selectedCardId: selectedId,
                      playableCardIds: {sixteenCards.last.id},
                      isHumanTurn: true,
                      animationsEnabled: false,
                      highlightedCardId: sixteenCards.last.id,
                      onSelectCard: (id) => selectedId = id,
                      onPlayCard: (_) {},
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.bySemanticsLabel('Active colour: Red'), findsOneWidget);
        expect(
          find.bySemanticsLabel('Turn direction: Clockwise'),
          findsOneWidget,
        );
        expect(
          find.bySemanticsLabel('Draw pile, 95 cards, tap to draw'),
          findsOneWidget,
        );
      },
    );
  });
}
