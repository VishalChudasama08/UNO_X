import 'dart:convert';

/// Available dark premium table themes.
enum AppTableTheme {
  royalCobalt,
  obsidianSlate,
  emeraldFelt;

  String get displayName => switch (this) {
    royalCobalt => 'Royal Cobalt',
    obsidianSlate => 'Obsidian Slate',
    emeraldFelt => 'Emerald Felt',
  };
}

/// Persisted user preferences for audio toggles/volumes, haptics, animations,
/// and table theme.
class AppSettings {
  const AppSettings({
    this.musicEnabled = true,
    this.musicVolume = 0.35,
    this.sfxEnabled = true,
    this.sfxVolume = 0.85,
    this.vibrationEnabled = true,
    this.animationsEnabled = true,
    this.tableTheme = AppTableTheme.royalCobalt,
  });

  factory AppSettings.fromJsonString(String raw) {
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    final themeName = decoded['tableTheme'] as String?;
    final parsedTheme = AppTableTheme.values.firstWhere(
      (t) => t.name == themeName,
      orElse: () => AppTableTheme.royalCobalt,
    );
    final rawMusicVol = (decoded['musicVolume'] as num?)?.toDouble() ?? 0.35;
    final rawSfxVol = (decoded['sfxVolume'] as num?)?.toDouble() ?? 0.85;
    return AppSettings(
      musicEnabled: decoded['musicEnabled'] as bool? ?? true,
      musicVolume: rawMusicVol.clamp(0.0, 1.0),
      sfxEnabled: decoded['sfxEnabled'] as bool? ?? true,
      sfxVolume: rawSfxVol.clamp(0.0, 1.0),
      vibrationEnabled: decoded['vibrationEnabled'] as bool? ?? true,
      animationsEnabled: decoded['animationsEnabled'] as bool? ?? true,
      tableTheme: parsedTheme,
    );
  }

  final bool musicEnabled;
  final double musicVolume;
  final bool sfxEnabled;
  final double sfxVolume;
  final bool vibrationEnabled;
  final bool animationsEnabled;
  final AppTableTheme tableTheme;

  /// Reduced-motion helper derived from [animationsEnabled].
  bool get isReducedMotion => !animationsEnabled;

  String toJsonString() {
    return jsonEncode({
      'musicEnabled': musicEnabled,
      'musicVolume': musicVolume,
      'sfxEnabled': sfxEnabled,
      'sfxVolume': sfxVolume,
      'vibrationEnabled': vibrationEnabled,
      'animationsEnabled': animationsEnabled,
      'tableTheme': tableTheme.name,
    });
  }

  AppSettings copyWith({
    bool? musicEnabled,
    double? musicVolume,
    bool? sfxEnabled,
    double? sfxVolume,
    bool? vibrationEnabled,
    bool? animationsEnabled,
    AppTableTheme? tableTheme,
  }) {
    return AppSettings(
      musicEnabled: musicEnabled ?? this.musicEnabled,
      musicVolume: (musicVolume ?? this.musicVolume).clamp(0.0, 1.0),
      sfxEnabled: sfxEnabled ?? this.sfxEnabled,
      sfxVolume: (sfxVolume ?? this.sfxVolume).clamp(0.0, 1.0),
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
          musicVolume == other.musicVolume &&
          sfxEnabled == other.sfxEnabled &&
          sfxVolume == other.sfxVolume &&
          vibrationEnabled == other.vibrationEnabled &&
          animationsEnabled == other.animationsEnabled &&
          tableTheme == other.tableTheme;

  @override
  int get hashCode => Object.hash(
    musicEnabled,
    musicVolume,
    sfxEnabled,
    sfxVolume,
    vibrationEnabled,
    animationsEnabled,
    tableTheme,
  );
}
