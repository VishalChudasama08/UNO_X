import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Persists active UNO match state locally so interrupted matches survive
/// Android lifecycle pauses, switches, phone calls, and app restarts.
class MatchStateStore {
  MatchStateStore({this._prefs});

  static const _keyActiveMatch = 'active_match_state_v1';

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  Future<void> saveMatchSnapshot(Map<String, dynamic> snapshot) async {
    await init();
    await _prefs?.setString(_keyActiveMatch, jsonEncode(snapshot));
  }

  Future<Map<String, dynamic>?> loadMatchSnapshot() async {
    await init();
    final raw = _prefs?.getString(_keyActiveMatch);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
    } catch (_) {
      await clearMatchSnapshot();
    }
    return null;
  }

  Future<void> clearMatchSnapshot() async {
    await init();
    await _prefs?.remove(_keyActiveMatch);
  }
}
