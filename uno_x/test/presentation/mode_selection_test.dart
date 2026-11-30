import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uno_x/presentation/app/uno_x_app.dart';
import 'package:uno_x/presentation/settings/feedback_service.dart';
import 'package:uno_x/presentation/settings/settings_controller.dart';
import 'package:uno_x/presentation/settings/settings_store.dart';

void main() {
  testWidgets(
    'Setup allows choosing Classic UNO (with 300pt target) vs UNO-X Custom and reflects in gameplay & HowToPlay',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(920, 440);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final settings = SettingsController(store: InMemorySettingsStore());
      await settings.initialize();

      await tester.pumpWidget(
        UnoXApp(
          settingsController: settings,
          feedbackService: PlatformFeedbackService(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('welcome_play_button')));
      await tester.pumpAndSettle();

      // Check How to Play tabs for both modes.
      await tester.tap(find.byKey(const ValueKey('menu_how_to_play_button')));
      await tester.pumpAndSettle();
      expect(find.text('UNO X Custom'), findsOneWidget);
      expect(find.text('Classic UNO'), findsOneWidget);
      await tester.tap(find.text('Classic UNO'));
      await tester.pumpAndSettle();
      expect(
        find.text('1. Classic 108-Card Deck & Goal Scoring'),
        findsOneWidget,
      );

      await tester.pageBack();
      await tester.pumpAndSettle();

      // Open setup, choose Classic UNO + 300 pts goal.
      await tester.tap(find.byKey(const ValueKey('menu_play_button')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('mode_classic_chip')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('classic_goal_300')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('start_match_button')));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('classic_round_score_badge')),
        findsOneWidget,
      );
      expect(find.text('R1 • You: 0/300'), findsOneWidget);
    },
  );

  testWidgets(
    'Portrait layout (400x800) renders Welcome, Menu, Setup, and 4-player Classic arena cleanly without overflow',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final settings = SettingsController(store: InMemorySettingsStore());
      await settings.initialize();

      await tester.pumpWidget(
        UnoXApp(
          settingsController: settings,
          feedbackService: PlatformFeedbackService(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('welcome_play_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('menu_play_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('mode_classic_chip')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('start_match_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(
        find.byKey(const ValueKey('classic_round_score_badge')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('human_hand_widget')), findsOneWidget);
    },
  );
}
