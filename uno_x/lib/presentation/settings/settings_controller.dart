import 'package:flutter/foundation.dart';

import 'app_settings.dart';
import 'settings_store.dart';

/// Observable settings controller with local persistence.
class SettingsController extends ChangeNotifier {
  SettingsController({SettingsStore? store})
    : _store = store ?? ChannelSettingsStore();

  final SettingsStore _store;
  AppSettings _settings = const AppSettings();
  bool _isLoaded = false;

  AppSettings get settings => _settings;
  bool get isLoaded => _isLoaded;

  Future<void> initialize() async {
    _settings = await _store.load();
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> updateSettings(AppSettings updated) async {
    if (updated == _settings) return;
    _settings = updated;
    notifyListeners();
    await _store.save(updated);
  }

  Future<void> setMusicEnabled(bool value) =>
      updateSettings(_settings.copyWith(musicEnabled: value));

  Future<void> setMusicVolume(double value) =>
      updateSettings(_settings.copyWith(musicVolume: value));

  Future<void> setSfxEnabled(bool value) =>
      updateSettings(_settings.copyWith(sfxEnabled: value));

  Future<void> setSfxVolume(double value) =>
      updateSettings(_settings.copyWith(sfxVolume: value));

  Future<void> setVibrationEnabled(bool value) =>
      updateSettings(_settings.copyWith(vibrationEnabled: value));

  Future<void> setAnimationsEnabled(bool value) =>
      updateSettings(_settings.copyWith(animationsEnabled: value));

  Future<void> setTableTheme(AppTableTheme theme) =>
      updateSettings(_settings.copyWith(tableTheme: theme));
}
