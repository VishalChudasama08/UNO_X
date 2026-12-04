import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uno/presentation/app/uno_app.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Home shows UNO GAMES and Options navigates Page 1 -> Mode Selection -> mode-specific How to Play',
      (tester) async {
    await tester.pumpWidget(const UnoApp(enableAudio: false));
    await tester.pumpAndSettle();

    // Home page displays UNO GAMES title (not FOUR COLORS)
    expect(find.text('UNO\nGAMES'), findsOneWidget);

    // Settings drawer still toggles SFX/Music
    await tester.tap(find.bySemanticsLabel('Settings'));
    await tester.pump();
    expect(find.bySemanticsLabel('Mute SFX'), findsOneWidget);
    expect(find.bySemanticsLabel('Mute Music'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Mute SFX'));
    await tester.pump();
    expect(find.bySemanticsLabel('Unmute SFX'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Settings'));
    await tester.pump();

    // Navigate to Options Page 1 (Second Page) via Play image button
    final playButton = find.byWidgetPredicate(
      (w) => w.toString().contains('button_play.png'),
    );
    await tester.tap(playButton);
    await tester.pumpAndSettle();

    expect(find.text('OPTIONS'), findsOneWidget);
    expect(find.text('2 PLAYERS'), findsOneWidget);
    expect(find.text('GOAL 100PTS'), findsOneWidget);
    // Page 1 must NOT contain Mode selector or How to Play button
    expect(find.text('CLASSIC'), findsNothing);
    expect(
      find.byWidgetPredicate((w) => w.toString().contains('button_tutorial.png')),
      findsNothing,
    );

    // Advance to Mode Selection (Third Page)
    final nextButton = find.byWidgetPredicate(
      (w) => w.toString().contains('button_next.png'),
    );
    await tester.tap(nextButton);
    await tester.pumpAndSettle();

    expect(find.text('CLASSIC'), findsOneWidget);
    expect(
      find.byWidgetPredicate((w) => w.toString().contains('button_start.png')),
      findsOneWidget,
    );

    // Open Tutorial in CLASSIC mode -> shows only 10 Classic pages (1/10)
    final tutorialButton = find.byWidgetPredicate(
      (w) => w.toString().contains('button_tutorial.png'),
    );
    await tester.tap(tutorialButton);
    await tester.pumpAndSettle();
    expect(find.text('HOW TO PLAY?'), findsOneWidget);
    expect(find.text('1/10'), findsOneWidget);

    // Return to Third Page and switch mode -> SPECIAL -> UNO X
    final backButton = find.byWidgetPredicate(
      (w) => w.toString().contains('button_back.png'),
    );
    await tester.tap(backButton);
    await tester.pumpAndSettle();

    final rightArrow = find.byWidgetPredicate(
      (w) => w.toString().contains('button_arrow_right.png'),
    );
    await tester.tap(rightArrow);
    await tester.pump();
    expect(find.text('SPECIAL'), findsOneWidget);

    // Open Tutorial in SPECIAL mode -> shows all 15 pages (1/15)
    await tester.tap(tutorialButton);
    await tester.pumpAndSettle();
    expect(find.text('1/15'), findsOneWidget);
    await tester.tap(backButton);
    await tester.pumpAndSettle();

    // Switch to UNO X reserved future mode
    await tester.tap(rightArrow);
    await tester.pump();
    expect(find.text('UNO X'), findsOneWidget);
    expect(find.text('COMING SOON'), findsOneWidget);
  });
}
