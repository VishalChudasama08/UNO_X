/// Game ruleset selection supported by UNO X.
enum GameMode {
  /// Standard 108-card Classic mode derived from Candidate A/B reference rules.
  classic,

  /// Custom 116-card UNO-X mode with Skip Everyone, +2 stacking, and Last-Chance Draw.
  unoX;

  String get displayName => switch (this) {
    GameMode.classic => 'CLASSIC',
    GameMode.unoX => 'UNO-X',
  };

  String get tagline => switch (this) {
    GameMode.classic => 'The familiar classic 108-card game',
    GameMode.unoX => 'Expanded rules and special UNO X cards',
  };
}
