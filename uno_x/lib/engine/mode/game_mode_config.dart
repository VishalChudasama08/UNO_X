import 'game_mode.dart';

/// Mode-specific ruleset configuration passed into a match session.
class GameModeConfig {
  const GameModeConfig._({
    required this.mode,
    required this.classicGoalPoints,
  });

  const GameModeConfig.unoX()
    : this._(mode: GameMode.unoX, classicGoalPoints: 100);

  factory GameModeConfig.classic({int goalPoints = 100}) {
    if (!allowedClassicGoalPoints.contains(goalPoints)) {
      throw ArgumentError.value(
        goalPoints,
        'goalPoints',
        'Classic goal points must be one of $allowedClassicGoalPoints.',
      );
    }
    return GameModeConfig._(
      mode: GameMode.classic,
      classicGoalPoints: goalPoints,
    );
  }

  static const int defaultClassicGoalPoints = 100;

  static const List<int> allowedClassicGoalPoints = <int>[
    100,
    200,
    300,
    400,
    500,
  ];

  final GameMode mode;
  final int classicGoalPoints;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GameModeConfig &&
          mode == other.mode &&
          classicGoalPoints == other.classicGoalPoints;

  @override
  int get hashCode => Object.hash(mode, classicGoalPoints);
}
