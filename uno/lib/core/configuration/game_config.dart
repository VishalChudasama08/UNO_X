import '../constants/game_constants.dart';

/// Game mode options (`CLASSIC`, `SPECIAL`, and reserved future `UNO X` mode).
enum GameMode {
  classic('CLASSIC'),
  special('SPECIAL'),
  unoX('UNO X');

  const GameMode(this.label);
  final String label;
}

/// Top-level screen state matching `curPage` (`main`, `options`, `game`, `result`).
enum AppScreen {
  main,
  options,
  game,
  result,
}

/// Match configuration selected in Options Page 1.
class GameConfig {
  const GameConfig({
    this.playerCount = GameConstants.minPlayers,
    this.goalPointIndex = 0,
    this.mode = GameMode.classic,
    this.themeIndex = 0,
  });

  final int playerCount;
  final int goalPointIndex;
  final GameMode mode;
  final int themeIndex;

  int get goalPoints => GameConstants.goalPointOptions[goalPointIndex];

  bool get isSpecial => mode == GameMode.special;

  GameConfig copyWith({
    int? playerCount,
    int? goalPointIndex,
    GameMode? mode,
    int? themeIndex,
  }) {
    return GameConfig(
      playerCount: playerCount ?? this.playerCount,
      goalPointIndex: goalPointIndex ?? this.goalPointIndex,
      mode: mode ?? this.mode,
      themeIndex: themeIndex ?? this.themeIndex,
    );
  }
}
