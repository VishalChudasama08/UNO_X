import 'package:flutter/services.dart';

import 'app_settings.dart';

/// Persistence abstraction for local offline settings.
abstract interface class SettingsStore {
  Future<AppSettings> load();
  Future<void> save(AppSettings settings);
}

/// Android-native SharedPreferences-backed store via `MainActivity` method
/// channel, with graceful in-memory fallback when no platform channel is bound
/// (e.g. headless widget tests).
class ChannelSettingsStore implements SettingsStore {
  ChannelSettingsStore({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel('com.example.uno_x/settings');

  final MethodChannel _channel;
  AppSettings _fallback = const AppSettings();

  @override
  Future<AppSettings> load() async {
    try {
      final raw = await _channel.invokeMethod<String>('readJson');
      if (raw == null || raw.isEmpty) {
        return _fallback;
      }
      _fallback = AppSettings.fromJsonString(raw);
      return _fallback;
    } on MissingPluginException {
      return _fallback;
    } catch (_) {
      return _fallback;
    }
  }

  @override
  Future<void> save(AppSettings settings) async {
    _fallback = settings;
    try {
      await _channel.invokeMethod<bool>('writeJson', {
        'json': settings.toJsonString(),
      });
    } on MissingPluginException {
      // Headless tests without platform binary messenger use fallback memory.
    } catch (_) {
      // Ignore storage errors safely without crashing gameplay.
    }
  }
}

/// Deterministic in-memory store for automated tests.
class InMemorySettingsStore implements SettingsStore {
  InMemorySettingsStore([this._stored = const AppSettings()]);

  AppSettings _stored;

  @override
  Future<AppSettings> load() async => _stored;

  @override
  Future<void> save(AppSettings settings) async {
    _stored = settings;
  }
}
