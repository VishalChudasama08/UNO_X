import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:uno_x/presentation/app/uno_x_app.dart';
import 'package:uno_x/presentation/settings/settings_controller.dart';
import 'package:uno_x/presentation/settings/settings_store.dart';

void main() {
  testWidgets(
    'UNO X app smoke test boots Welcome screen and navigates to Main Menu',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(844, 390);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final settings = SettingsController(store: InMemorySettingsStore());
      await settings.initialize();

      await tester.pumpWidget(UnoXApp(settingsController: settings));
      await tester.pumpAndSettle();

      expect(find.text('UNO X'), findsOneWidget);
      expect(find.byKey(const ValueKey('welcome_play_button')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('welcome_play_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('menu_play_button')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('menu_how_to_play_button')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('menu_settings_button')),
        findsOneWidget,
      );
    },
  );
}
