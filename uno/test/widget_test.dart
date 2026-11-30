import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uno/presentation/app/uno_app.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Main menu navigates through Options Page 1, 2, and Tutorial 1-15',
      (tester) async {
    await tester.pumpWidget(const UnoApp(enableAudio: false));
    await tester.pumpAndSettle();

    // Tap Play button on Main Menu
    await tester.tap(find.bySemanticsLabel('Settings'));
    await tester.pump();
    expect(find.bySemanticsLabel('Mute SFX'), findsOneWidget);
    expect(find.bySemanticsLabel('Mute Music'), findsOneWidget);

    // Toggle SFX mute -> icon changes to Unmute SFX
    await tester.tap(find.bySemanticsLabel('Mute SFX'));
    await tester.pump();
    expect(find.bySemanticsLabel('Unmute SFX'), findsOneWidget);

    // Close settings drawer
    await tester.tap(find.bySemanticsLabel('Settings'));
    await tester.pump();

    // Navigate to Options via Play image button
    final playButton = find.byWidgetPredicate(
      (w) =>
          w.toString().contains('button_play.png'),
    );
    await tester.tap(playButton);
    await tester.pumpAndSettle();

    expect(find.text('OPTIONS'), findsOneWidget);
    expect(find.text('2 PLAYERS'), findsOneWidget);
    expect(find.text('GOAL 100PTS'), findsOneWidget);
    expect(find.text('CLASSIC'), findsOneWidget);

    // Open Tutorial (Page 3)
    final tutorialButton = find.byWidgetPredicate(
      (w) => w.toString().contains('button_tutorial.png'),
    );
    await tester.tap(tutorialButton);
    await tester.pumpAndSettle();

    expect(find.text('HOW TO PLAY?'), findsOneWidget);
    expect(find.text('1/15'), findsOneWidget);

    // Go back to Options Page 1
    final backButton = find.byWidgetPredicate(
      (w) => w.toString().contains('button_back.png'),
    );
    await tester.tap(backButton);
    await tester.pumpAndSettle();
    expect(find.text('OPTIONS'), findsOneWidget);

    // Advance to Options Page 2 (Theme Preview + Start)
    final nextButton = find.byWidgetPredicate(
      (w) => w.toString().contains('button_next.png'),
    );
    await tester.tap(nextButton);
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pumpAndSettle();
    expect(
      find.byWidgetPredicate((w) => w.toString().contains('button_start.png')),
      findsOneWidget,
    );
  });
}
