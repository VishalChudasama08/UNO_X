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

/// Match configuration selected across Options Page 1 and Page 2 (Mode & CPU Intelligence).
class GameConfig {
  static const int defaultCpuIntelligence = 50;

  const GameConfig({
    this.playerCount = GameConstants.minPlayers,
    this.goalPointIndex = 0,
    this.mode = GameMode.classic,
    this.themeIndex = 0,
    this.cpuIntelligences = const [defaultCpuIntelligence],
  });

  final int playerCount;
  final int goalPointIndex;
  final GameMode mode;
  final int themeIndex;
  final List<int> cpuIntelligences;

  int get cpuCount =>
      (playerCount - 1).clamp(1, GameConstants.maxPlayers - 1);

  int get goalPoints => GameConstants.goalPointOptions[goalPointIndex];

  bool get isSpecial => mode == GameMode.special;

  /// Returns an immutable list of exact length `cpuCount` with `0..100` clamped values.
  List<int> get normalizedCpuIntelligences => List<int>.unmodifiable(
        List<int>.generate(cpuCount, (i) => intelligenceForCpuIndex(i)),
      );

  /// Reads intelligence (`0..100`) for a 0-based CPU slot (`0 = PLAYER 2`, etc.).
  int intelligenceForCpuIndex(int cpuIndex) {
    if (cpuIndex >= 0 && cpuIndex < cpuIntelligences.length) {
      return cpuIntelligences[cpuIndex].clamp(0, 100);
    }
    return defaultCpuIntelligence;
  }

  /// Reads intelligence (`0..100`) for a match seat (`1 = PLAYER 2`, `2 = PLAYER 3`, `3 = PLAYER 4`).
  int intelligenceForSeat(int seatIndex) {
    if (seatIndex <= 0) return 100;
    return intelligenceForCpuIndex(seatIndex - 1);
  }

  /// Updates player count, trimming removed CPUs and initializing new ones cleanly.
  GameConfig withPlayerCount(int nextPlayerCount) {
    final clamped = nextPlayerCount.clamp(
      GameConstants.minPlayers,
      GameConstants.maxPlayers,
    );
    final nextCpuCount = clamped - 1;
    final nextList = List<int>.generate(
      nextCpuCount,
      (i) => i < cpuIntelligences.length
          ? cpuIntelligences[i].clamp(0, 100)
          : defaultCpuIntelligence,
    );
    return copyWith(
      playerCount: clamped,
      cpuIntelligences: List<int>.unmodifiable(nextList),
    );
  }

  /// Updates only the single CPU slot at [cpuIndex] (`0..100`) without affecting others.
  GameConfig withCpuIntelligence(int cpuIndex, int percent) {
    final current = List<int>.from(normalizedCpuIntelligences);
    if (cpuIndex >= 0 && cpuIndex < current.length) {
      current[cpuIndex] = percent.clamp(0, 100);
    }
    return copyWith(cpuIntelligences: List<int>.unmodifiable(current));
  }

  GameConfig copyWith({
    int? playerCount,
    int? goalPointIndex,
    GameMode? mode,
    int? themeIndex,
    List<int>? cpuIntelligences,
  }) {
    return GameConfig(
      playerCount: playerCount ?? this.playerCount,
      goalPointIndex: goalPointIndex ?? this.goalPointIndex,
      mode: mode ?? this.mode,
      themeIndex: themeIndex ?? this.themeIndex,
      cpuIntelligences: cpuIntelligences ?? this.cpuIntelligences,
    );
  }
}
