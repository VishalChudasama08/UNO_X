import 'dart:convert';

/// Available dark premium table themes.
enum AppTableTheme {
  obsidianSlate,
  emeraldFelt;

  String get displayName => switch (this) {
    obsidianSlate => 'Obsidian Slate',
    emeraldFelt => 'Emerald Felt',
  };
}

/// Persisted user preferences for audio, haptics, animations, and table theme.
class AppSettings {
  const AppSettings({
    this.musicEnabled = true,
    this.sfxEnabled = true,
    this.vibrationEnabled = true,
    this.animationsEnabled = true,
    this.tableTheme = AppTableTheme.obsidianSlate,
  });

  factory AppSettings.fromJsonString(String raw) {
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    final themeName = decoded['tableTheme'] as String?;
    final parsedTheme = AppTableTheme.values.firstWhere(
      (t) => t.name == themeName,
      orElse: () => AppTableTheme.obsidianSlate,
    );
    return AppSettings(
      musicEnabled: decoded['musicEnabled'] as bool? ?? true,
      sfxEnabled: decoded['sfxEnabled'] as bool? ?? true,
      vibrationEnabled: decoded['vibrationEnabled'] as bool? ?? true,
      animationsEnabled: decoded['animationsEnabled'] as bool? ?? true,
      tableTheme: parsedTheme,
    );
  }

  final bool musicEnabled;
  final bool sfxEnabled;
  final bool vibrationEnabled;
  final bool animationsEnabled;
  final AppTableTheme tableTheme;

  /// Reduced-motion helper derived from [animationsEnabled].
  bool get isReducedMotion => !animationsEnabled;

  String toJsonString() {
    return jsonEncode({
      'musicEnabled': musicEnabled,
      'sfxEnabled': sfxEnabled,
      'vibrationEnabled': vibrationEnabled,
      'animationsEnabled': animationsEnabled,
      'tableTheme': tableTheme.name,
    });
  }

  AppSettings copyWith({
    bool? musicEnabled,
    bool? sfxEnabled,
    bool? vibrationEnabled,
    bool? animationsEnabled,
    AppTableTheme? tableTheme,
  }) {
    return AppSettings(
      musicEnabled: musicEnabled ?? this.musicEnabled,
      sfxEnabled: sfxEnabled ?? this.sfxEnabled,
      vibrationEnabled: vibrationEnabled ?? this.vibrationEnabled,
      animationsEnabled: animationsEnabled ?? this.animationsEnabled,
      tableTheme: tableTheme ?? this.tableTheme,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppSettings &&
          musicEnabled == other.musicEnabled &&
          sfxEnabled == other.sfxEnabled &&
          vibrationEnabled == other.vibrationEnabled &&
          animationsEnabled == other.animationsEnabled &&
          tableTheme == other.tableTheme;

  @override
  int get hashCode => Object.hash(
    musicEnabled,
    sfxEnabled,
    vibrationEnabled,
    animationsEnabled,
    tableTheme,
  );
}
