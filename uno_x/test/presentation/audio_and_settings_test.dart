import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uno_x/presentation/screens/settings_screen.dart';
import 'package:uno_x/presentation/settings/app_settings.dart';
import 'package:uno_x/presentation/settings/feedback_service.dart';
import 'package:uno_x/presentation/settings/settings_controller.dart';
import 'package:uno_x/presentation/settings/settings_store.dart';

class _SpyAudioBackend implements AudioBackend {
  final List<String> sfxLog = [];
  final List<double> sfxVolumes = [];
  bool musicShouldPlay = false;
  double musicVolume = 0.0;
  int pauseCount = 0;

  @override
  Future<void> playSfx(String assetPath, double volume) async {
    sfxLog.add(assetPath);
    sfxVolumes.add(volume);
  }

  @override
  Future<void> updateMusic({
    required bool shouldPlay,
    required double volume,
    required String assetPath,
  }) async {
    musicShouldPlay = shouldPlay;
    musicVolume = volume;
  }

  @override
  Future<void> pauseMusic() async {
    pauseCount++;
    musicShouldPlay = false;
  }

  @override
  Future<void> dispose() async {}
}

void main() {
  group('Audio & Settings Persistence', () {
    test('PlatformFeedbackService gates audio until gesture, respects independent music/sfx & lifecycle', () {
      final spy = _SpyAudioBackend();
      final service = PlatformFeedbackService(audioBackend: spy);
      service.syncSettings(
        const AppSettings(
          musicEnabled: true,
          musicVolume: 0.4,
          sfxEnabled: true,
          sfxVolume: 0.9,
        ),
      );

      // Blocked prior to first user gesture
      service.playCardPlayed();
      expect(spy.sfxLog, isEmpty);
      expect(spy.musicShouldPlay, isFalse);

      // Unlocked on first gesture
      service.onUserGesture();
      expect(spy.musicShouldPlay, isTrue);
      expect(spy.musicVolume, equals(0.4));

      service.playCardPlayed();
      service.playUnoCall();
      expect(
        spy.sfxLog,
        equals(['audio/sfx_card_deal.wav', 'audio/sfx_uno_call.wav']),
      );
      expect(spy.sfxVolumes, equals([0.9, 0.9]));

      // Mute SFX independently -> Music stays active, SFX suppressed
      service.syncSettings(
        const AppSettings(
          musicEnabled: true,
          musicVolume: 0.4,
          sfxEnabled: false,
          sfxVolume: 0.9,
        ),
      );
      service.playColorChanged();
      expect(spy.sfxLog, hasLength(2));
      expect(spy.musicShouldPlay, isTrue);

      // Pause/Resume lifecycle gates music cleanly
      service.onPauseLifecycle();
      expect(spy.musicShouldPlay, isFalse);
      expect(spy.pauseCount, greaterThanOrEqualTo(1));

      service.onResumeLifecycle();
      expect(spy.musicShouldPlay, isTrue);
      service.dispose();
    });

    test('AppSettings serializes musicVolume, sfxVolume, and royalCobalt defaults', () {
      const original = AppSettings(
        musicEnabled: false,
        musicVolume: 0.25,
        sfxEnabled: true,
        sfxVolume: 0.65,
        tableTheme: AppTableTheme.royalCobalt,
      );
      final parsed = AppSettings.fromJsonString(original.toJsonString());
      expect(parsed, equals(original));
    });

    testWidgets('SettingsScreen displays Music & SFX sliders when enabled', (
      WidgetTester tester,
    ) async {
      final ctrl = SettingsController(store: InMemorySettingsStore());
      await ctrl.initialize();

      await tester.pumpWidget(
        MaterialApp(home: SettingsScreen(controller: ctrl)),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('settings_music_slider')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('settings_sfx_slider')), findsOneWidget);
    });
  });
}
