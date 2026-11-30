import 'package:shared_preferences/shared_preferences.dart';

/// Persisted offline audio and match preference settings.
class SettingsStore {
  SettingsStore({this._prefs});

  static const _keySfxEnabled = 'sfx_enabled';
  static const _keyMusicEnabled = 'music_enabled';
  static const _keySfxVolume = 'sfx_volume';
  static const _keyMusicVolume = 'music_volume';

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  bool get sfxEnabled => _prefs?.getBool(_keySfxEnabled) ?? true;
  bool get musicEnabled => _prefs?.getBool(_keyMusicEnabled) ?? true;
  double get sfxVolume => (_prefs?.getDouble(_keySfxVolume) ?? 1.0).clamp(0.0, 1.0);
  double get musicVolume =>
      (_prefs?.getDouble(_keyMusicVolume) ?? 1.0).clamp(0.0, 1.0);

  Future<void> setSfxEnabled(bool value) async {
    await init();
    await _prefs?.setBool(_keySfxEnabled, value);
  }

  Future<void> setMusicEnabled(bool value) async {
    await init();
    await _prefs?.setBool(_keyMusicEnabled, value);
  }

  Future<void> setSfxVolume(double value) async {
    await init();
    await _prefs?.setDouble(_keySfxVolume, value.clamp(0.0, 1.0));
  }

  Future<void> setMusicVolume(double value) async {
    await init();
    await _prefs?.setDouble(_keyMusicVolume, value.clamp(0.0, 1.0));
  }
}
