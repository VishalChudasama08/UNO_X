import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uno/core/configuration/game_config.dart';
import 'package:uno/engine/game_controller.dart';
import 'package:uno/engine/models/card_model.dart';
import 'package:uno/presentation/app/uno_app.dart';
import 'package:uno/presentation/screens/game_screen.dart';
import 'package:uno/settings/settings_store.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('SettingsStore persists hintsEnabled and defaults to true', () async {
    final store = SettingsStore();
    await store.init();
    expect(store.hintsEnabled, isTrue);

    await store.setHintsEnabled(false);

    final reloaded = SettingsStore();
    await reloaded.init();
    expect(reloaded.hintsEnabled, isFalse);
  });

  testWidgets('UnoApp Settings drawer toggles Hint ON/OFF and persists state',
      (tester) async {
    await tester.pumpWidget(const UnoApp(enableAudio: false));
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('Settings'));
    await tester.pump();

    expect(find.text('HINT ON'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('settings_hint_button')));
    await tester.pump();

    expect(find.text('HINT OFF'), findsOneWidget);

    final reloaded = SettingsStore();
    await reloaded.init();
    expect(reloaded.hintsEnabled, isFalse);
  });

  testWidgets(
      'Hint ON shows yellow card highlights and 1-card UNO pulse; Hint OFF hides both while keeping button and legal cards interactive',
      (tester) async {
    final controller = GameController(timing: TimingConfig.instant);
    addTearDown(controller.dispose);
    await tester.runAsync(() async {
      await controller.startMatch(
        const GameConfig(playerCount: 2, goalPointIndex: 0, mode: GameMode.classic),
      );
    });
    controller.hudVisible = true;
    controller.phase = GamePhase.turnWaiting;
    controller.turn.currentPlayer = 0;
    controller.turn.actionEnabled = true;
    controller.turn.animating = false;
    controller.turn.played = false;
    controller.turn.drawCardEnabled = true;
    controller.match
      ..color = CardColor.red
      ..lastColor = CardColor.red
      ..type = CardType.number
      ..numberValue = 5;

    // 1 playable card in human hand triggers both playable highlight AND 1-card UNO pulse.
    controller.players[0].hand
      ..clear()
      ..add(
        const CardModel(
          id: 901,
          type: CardType.number,
          color: CardColor.red,
          numberValue: 7,
        ),
      );
    controller.players[0].unoCalled = false;

    final highlightFinder = find.byWidgetPredicate(
      (w) => w.toString().contains('theme_highlight.png'),
    );
    final callBtnFinder = find.byWidgetPredicate(
      (w) => w.toString().contains('button_call.png'),
    );
    final unoScaleFinder = find.ancestor(
      of: callBtnFinder,
      matching: find.byType(ScaleTransition),
    );

    Widget buildGame(bool hintsEnabled) => MaterialApp(
          home: Scaffold(
            body: FittedBox(
              child: SizedBox(
                width: 768,
                height: 1024,
                child: GameScreen(
                  controller: controller,
                  activeStatusBanner: null,
                  showExitDialog: false,
                  hintsEnabled: hintsEnabled,
                  onConfirmExit: () {},
                  onCancelExit: () {},
                ),
              ),
            ),
          ),
        );

    // Hint ON: yellow card highlight (playable card + draw pile) + pulsing UNO 1 button both active.
    await tester.pumpWidget(buildGame(true));
    await tester.pump();
    expect(highlightFinder, findsNWidgets(2));
    expect(callBtnFinder, findsOneWidget);
    expect(unoScaleFinder, findsOneWidget);

    // Hint OFF: yellow highlight AND UNO pulse animation are both off,
    // yet UNO button remains visible and still triggers UNO call on tap!
    await tester.pumpWidget(buildGame(false));
    await tester.pump();
    expect(highlightFinder, findsNothing);
    expect(callBtnFinder, findsOneWidget);
    expect(unoScaleFinder, findsNothing);

    await tester.tap(callBtnFinder);
    await tester.pumpWidget(buildGame(false));
    await tester.pump();
    expect(controller.players[0].unoCalled, isTrue);
    expect(
      find.byWidgetPredicate((w) => w.toString().contains('button_called.png')),
      findsOneWidget,
    );
  });
}
