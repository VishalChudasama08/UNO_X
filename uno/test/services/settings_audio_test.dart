import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uno/audio/audio_service.dart';
import 'package:uno/engine/events/game_event.dart';
import 'package:uno/settings/settings_store.dart';

void main() {
  test('SettingsStore persists SFX and Music toggles and volumes', () async {
    SharedPreferences.setMockInitialValues({});
    final store = SettingsStore();
    await store.init();

    expect(store.sfxEnabled, isTrue);
    expect(store.musicEnabled, isTrue);
    expect(store.sfxVolume, 1.0);
    expect(store.musicVolume, 1.0);

    await store.setSfxEnabled(false);
    await store.setMusicEnabled(false);
    await store.setSfxVolume(0.45);
    await store.setMusicVolume(0.7);

    final reloaded = SettingsStore();
    await reloaded.init();
    expect(reloaded.sfxEnabled, isFalse);
    expect(reloaded.musicEnabled, isFalse);
    expect(reloaded.sfxVolume, closeTo(0.45, 0.001));
    expect(reloaded.musicVolume, closeTo(0.7, 0.001));
  });

  test('AudioService maps all 21 GameSound enum entries and toggles cleanly',
      () async {
    SharedPreferences.setMockInitialValues({});
    expect(AudioService.assetPaths.length, GameSound.values.length);
    expect(AudioService.assetPaths.length, 21);

    final service = AudioService(
      settingsStore: SettingsStore(),
      enableAudio: false,
    );
    await service.init();
    expect(service.sfxEnabled, isTrue);
    expect(service.musicEnabled, isTrue);

    await service.toggleSfx();
    await service.toggleMusic();
    await service.setSfxVolume(0.3);
    await service.setMusicVolume(0.8);

    expect(service.sfxEnabled, isFalse);
    expect(service.musicEnabled, isFalse);
    expect(service.sfxVolume, closeTo(0.3, 0.001));
    expect(service.musicVolume, closeTo(0.8, 0.001));
    service.dispose();
  });
}
