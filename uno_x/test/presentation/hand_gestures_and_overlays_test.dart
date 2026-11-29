import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uno_x/cpu/uno_x_cpu.dart';
import 'package:uno_x/engine/uno_x_engine.dart';
import 'package:uno_x/presentation/controllers/game_session_controller.dart';
import 'package:uno_x/presentation/controllers/match_setup_config.dart';
import 'package:uno_x/presentation/screens/gameplay_screen.dart';
import 'package:uno_x/presentation/settings/feedback_service.dart';
import 'package:uno_x/presentation/settings/settings_controller.dart';
import 'package:uno_x/presentation/settings/settings_store.dart';

import '../engine/test_helpers.dart';

void main() {
  group('Human Hand Gestures, Draw Flows & Special Overlays', () {
    late SettingsController settingsCtrl;

    setUp(() async {
      settingsCtrl = SettingsController(store: InMemorySettingsStore());
      await settingsCtrl.initialize();
    });

    Future<GameSessionController> pumpCustomGameplay(
      WidgetTester tester,
      GameState state, {
      Map<String, CpuDifficulty>? cpuDiffs,
    }) async {
      tester.view.physicalSize = const Size(844, 390);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final engine = UnoGameEngine.fromState(
        state: state,
        randomSource: SeededRandomSource(7),
      );
      final diffs =
          cpuDiffs ??
          {
            for (final p in state.players.where(
              (p) => p.kind == PlayerKind.cpu,
            ))
              p.id: CpuDifficulty.medium,
          };
      final session = GameSessionController.fromExisting(
        setupConfig: MatchSetupConfig(totalPlayers: state.players.length),
        engine: engine,
        assignments: CpuMatchAssignments(
          difficultiesByCpuId: diffs,
          mode: ManualCpuAssignment(difficultiesByCpuId: diffs),
        ),
        feedbackService: PlatformFeedbackService(),
        settings: settingsCtrl.settings,
        decisionService: StrategicCpuDecisionService(
          randomSource: SeededRandomSource(8),
        ),
        delayResolver: (_, _) => const Duration(seconds: 10),
        sequentialHighlightStep: Duration.zero,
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
      return session;
    }

    testWidgets(
      'tap selects, second tap plays, horizontal swipe changes selection, upward swipe plays, no PLAY button',
      (WidgetTester tester) async {
        final state = EngineTestHelper.buildCustomState(
          players: [
            PlayerSpec(
              id: 'human',
              name: 'You',
              kind: PlayerKind.human,
              cardPredicates: [
                EngineTestHelper.numberCard(CardColour.red, 1),
                EngineTestHelper.numberCard(CardColour.red, 2),
                EngineTestHelper.numberCard(CardColour.blue, 8), // unplayable
              ],
            ),
            PlayerSpec(
              id: 'cpu_1',
              name: 'CPU 1',
              kind: PlayerKind.cpu,
              cardPredicates: [
                EngineTestHelper.numberCard(CardColour.yellow, 4),
                EngineTestHelper.numberCard(CardColour.green, 5),
              ],
            ),
          ],
          topDiscardPredicate: EngineTestHelper.numberCard(CardColour.red, 9),
        );

        final session = await pumpCustomGameplay(tester, state);
        final hand = session.snapshot.viewerHand;

        // No separate PLAY button
        expect(find.widgetWithText(ElevatedButton, 'PLAY'), findsNothing);

        // 1. Tap 1st card -> selects without playing
        await tester.tap(find.byKey(ValueKey('hand_card_${hand[0].id}')));
        await tester.pump();
        expect(session.selectedCardId, equals(hand[0].id));
        expect(session.snapshot.viewerHand.length, equals(3));

        // 2. Tap DIFFERENT card -> selects that card without playing
        await tester.tap(find.byKey(ValueKey('hand_card_${hand[1].id}')));
        await tester.pump();
        expect(session.selectedCardId, equals(hand[1].id));
        expect(session.snapshot.viewerHand.length, equals(3));

        // 3. Horizontal swipe across hand -> changes selection safely without playing
        await tester.drag(
          find.byKey(const ValueKey('human_hand_widget')),
          const Offset(-120, 0),
        );
        await tester.pump();
        expect(session.snapshot.viewerHand.length, equals(3));

        // 4. Tap invalid card (Blue 8) twice -> rejected cleanly without state mutation
        await tester.tap(find.byKey(ValueKey('hand_card_${hand[2].id}')));
        await tester.pump();
        expect(session.selectedCardId, equals(hand[2].id));
        await tester.tap(find.byKey(ValueKey('hand_card_${hand[2].id}')));
        await tester.pump();
        expect(session.snapshot.viewerHand.length, equals(3));
        expect(
          find.byKey(const ValueKey('error_toast_banner')),
          findsOneWidget,
        );

        // 5. Select Red 2 and swipe upward to play!
        await tester.tap(find.byKey(ValueKey('hand_card_${hand[1].id}')));
        await tester.pump();
        await tester.drag(
          find.byKey(ValueKey('hand_card_${hand[1].id}')),
          const Offset(0, -80),
        );
        await tester.pump();
        expect(session.snapshot.topDiscard.id, equals(hand[1].id));
        expect(session.snapshot.viewerHand.length, equals(2));

        session.dispose();
      },
    );

    testWidgets(
      'Wild colour overlay and +2 challenge + Last-Chance PLAY/KEEP overlays integrate with engine',
      (WidgetTester tester) async {
        // Part A: Wild colour overlay
        final wildState = EngineTestHelper.buildCustomState(
          players: [
            PlayerSpec(
              id: 'human',
              name: 'You',
              kind: PlayerKind.human,
              cardPredicates: [
                EngineTestHelper.wildCard(CardType.wild),
                EngineTestHelper.numberCard(CardColour.green, 3),
              ],
            ),
            PlayerSpec(
              id: 'cpu_1',
              name: 'CPU 1',
              kind: PlayerKind.cpu,
              cardPredicates: [
                EngineTestHelper.numberCard(CardColour.blue, 1),
                EngineTestHelper.numberCard(CardColour.yellow, 2),
              ],
            ),
          ],
          topDiscardPredicate: EngineTestHelper.numberCard(CardColour.red, 9),
        );

        final wildSession = await pumpCustomGameplay(tester, wildState);
        final wildCard = wildSession.snapshot.viewerHand.first;

        await tester.tap(find.byKey(ValueKey('hand_card_${wildCard.id}')));
        await tester.pump();
        await tester.tap(find.byKey(ValueKey('hand_card_${wildCard.id}')));
        await tester.pump();

        expect(find.byKey(const ValueKey('wild_colour_green')), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey('wild_colour_green')));
        await tester.pump();
        expect(wildSession.snapshot.activeColour, equals(CardColour.green));
        expect(wildSession.snapshot.currentPlayerId, equals('cpu_1'));
        wildSession.dispose();

        // Part B: +2 challenge -> Last-Chance Draw revealing +2 -> PLAY vs KEEP
        final plusTwoState = EngineTestHelper.buildCustomState(
          players: [
            PlayerSpec(
              id: 'human',
              name: 'You',
              kind: PlayerKind.human,
              cardPredicates: [
                EngineTestHelper.actionCard(CardColour.blue, CardType.drawTwo),
                EngineTestHelper.numberCard(CardColour.red, 4),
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
          topDiscardPredicate: EngineTestHelper.actionCard(
            CardColour.red,
            CardType.drawTwo,
          ),
          phase: GamePhase.awaitingPlusTwoDecision,
          pendingPlusTwoPenalty: 4,
          topOfDrawPilePredicates: [
            EngineTestHelper.actionCard(CardColour.yellow, CardType.drawTwo),
          ],
        );

        final p2Session = await pumpCustomGameplay(tester, plusTwoState);
        expect(
          find.byKey(const ValueKey('pending_plus_two_badge')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('accept_plus_two_button')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('last_chance_draw_button')),
          findsOneWidget,
        );

        await tester.tap(find.byKey(const ValueKey('last_chance_draw_button')));
        await tester.pump();
        expect(
          find.byKey(const ValueKey('last_chance_play_button')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('last_chance_keep_button')),
          findsOneWidget,
        );

        await tester.tap(find.byKey(const ValueKey('last_chance_keep_button')));
        await tester.pump();
        // 2 initial + 1 kept +2 + 4 penalty = 7 cards!
        expect(p2Session.snapshot.viewerHand.length, equals(7));
        expect(p2Session.snapshot.currentPlayerId, equals('cpu_1'));
        p2Session.dispose();
      },
    );

    testWidgets(
      'Case A normal draw overlay lets human play or keep newly drawn card',
      (WidgetTester tester) async {
        final state = EngineTestHelper.buildCustomState(
          players: [
            PlayerSpec(
              id: 'human',
              name: 'You',
              kind: PlayerKind.human,
              cardPredicates: [
                EngineTestHelper.numberCard(CardColour.blue, 2),
                EngineTestHelper.numberCard(CardColour.green, 3),
              ],
            ),
            PlayerSpec(
              id: 'cpu_1',
              name: 'CPU 1',
              kind: PlayerKind.cpu,
              cardPredicates: [
                EngineTestHelper.numberCard(CardColour.yellow, 4),
                EngineTestHelper.numberCard(CardColour.blue, 5),
              ],
            ),
          ],
          topDiscardPredicate: EngineTestHelper.numberCard(CardColour.red, 9),
          topOfDrawPilePredicates: [
            EngineTestHelper.numberCard(CardColour.red, 7),
          ],
        );

        final session = await pumpCustomGameplay(tester, state);
        await tester.tap(find.byKey(const ValueKey('draw_pile_button')));
        await tester.pump();

        expect(
          find.byKey(const ValueKey('play_drawn_card_button')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('keep_drawn_card_button')),
          findsOneWidget,
        );

        await tester.tap(find.byKey(const ValueKey('play_drawn_card_button')));
        await tester.pump();
        expect(session.snapshot.topDiscard.number, equals(7));
        expect(session.snapshot.currentPlayerId, equals('cpu_1'));
        session.dispose();
      },
    );
  });
}
