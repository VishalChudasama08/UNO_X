import 'package:shared_preferences/shared_preferences.dart';

import '../core/configuration/game_config.dart';

/// Persisted offline audio and CPU intelligence preference settings.
class SettingsStore {
  SettingsStore({this._prefs});

  static const _keySfxEnabled = 'sfx_enabled';
  static const _keyMusicEnabled = 'music_enabled';
  static const _keySfxVolume = 'sfx_volume';
  static const _keyMusicVolume = 'music_volume';
  static const _keyCpuIntelligences = 'cpu_intelligences_v1';
  static const _keyHintsEnabled = 'hints_enabled';

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  bool get sfxEnabled => _prefs?.getBool(_keySfxEnabled) ?? true;
  bool get musicEnabled => _prefs?.getBool(_keyMusicEnabled) ?? true;
  bool get hintsEnabled => _prefs?.getBool(_keyHintsEnabled) ?? true;
  double get sfxVolume => (_prefs?.getDouble(_keySfxVolume) ?? 1.0).clamp(0.0, 1.0);
  double get musicVolume =>
      (_prefs?.getDouble(_keyMusicVolume) ?? 1.0).clamp(0.0, 1.0);

  List<int> get cpuIntelligences {
    final raw = _prefs?.getStringList(_keyCpuIntelligences);
    if (raw == null || raw.isEmpty) {
      return const [GameConfig.defaultCpuIntelligence];
    }
    final parsed = <int>[];
    for (final item in raw) {
      final val = int.tryParse(item);
      if (val != null) {
        parsed.add(val.clamp(0, 100));
      }
    }
    return parsed.isEmpty
        ? const [GameConfig.defaultCpuIntelligence]
        : List<int>.unmodifiable(parsed);
  }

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

  Future<void> setHintsEnabled(bool value) async {
    await init();
    await _prefs?.setBool(_keyHintsEnabled, value);
  }

  Future<void> setCpuIntelligences(List<int> values) async {
    await init();
    await _prefs?.setStringList(
      _keyCpuIntelligences,
      [for (final v in values) v.clamp(0, 100).toString()],
    );
  }
}
