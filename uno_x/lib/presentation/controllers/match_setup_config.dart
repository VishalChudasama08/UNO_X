import '../../cpu/uno_x_cpu.dart';
import '../../engine/uno_x_engine.dart';

/// Setup selections passed from Game Setup / CPU Setup into Gameplay and
/// retained for Play Again preselection.
enum CpuSetupModeChoice { manual, balancedRandom, customDistribution }

class MatchSetupConfig {
  MatchSetupConfig({
    this.modeConfig = const GameModeConfig.unoX(),
    this.totalPlayers = 4,
    this.cpuSetupMode = CpuSetupModeChoice.balancedRandom,
    Map<String, CpuDifficulty>? manualDifficulties,
    this.easyPercent = 25,
    this.mediumPercent = 15,
    this.hardPercent = 60,
  }) : manualDifficulties = Map<String, CpuDifficulty>.unmodifiable(
         manualDifficulties ??
             const {
               'cpu_1': CpuDifficulty.easy,
               'cpu_2': CpuDifficulty.medium,
               'cpu_3': CpuDifficulty.hard,
             },
       ) {
    if (totalPlayers < 2 || totalPlayers > 4) {
      throw ArgumentError.value(
        totalPlayers,
        'totalPlayers',
        'Total players must be between 2 and 4.',
      );
    }
  }

  final GameModeConfig modeConfig;
  final int totalPlayers;
  final CpuSetupModeChoice cpuSetupMode;
  final Map<String, CpuDifficulty> manualDifficulties;
  final int easyPercent;
  final int mediumPercent;
  final int hardPercent;

  GameMode get mode => modeConfig.mode;

  int get classicGoalPoints => modeConfig.classicGoalPoints;

  int get cpuCount => totalPlayers - 1;

  int get customTotalPercent => easyPercent + mediumPercent + hardPercent;

  bool get isCustomDistributionValid =>
      easyPercent >= 0 &&
      mediumPercent >= 0 &&
      hardPercent >= 0 &&
      customTotalPercent == 100;

  bool get isValid =>
      totalPlayers >= 2 &&
      totalPlayers <= 4 &&
      (cpuSetupMode != CpuSetupModeChoice.customDistribution ||
          isCustomDistributionValid);

  GameConfig buildGameConfig() => GameConfig.standard(cpuCount: cpuCount);

  CpuAssignmentMode buildAssignmentMode() {
    switch (cpuSetupMode) {
      case CpuSetupModeChoice.manual:
        final map = <String, CpuDifficulty>{
          for (var i = 1; i <= cpuCount; i++)
            'cpu_$i': manualDifficulties['cpu_$i'] ?? CpuDifficulty.medium,
        };
        return ManualCpuAssignment(difficultiesByCpuId: map);
      case CpuSetupModeChoice.balancedRandom:
        return const BalancedRandomCpuAssignment();
      case CpuSetupModeChoice.customDistribution:
        return CustomDistributionCpuAssignment(
          CpuProbabilityDistribution(
            easyPercent: easyPercent.toDouble(),
            mediumPercent: mediumPercent.toDouble(),
            hardPercent: hardPercent.toDouble(),
          ),
        );
    }
  }

  MatchSetupConfig copyWith({
    GameModeConfig? modeConfig,
    int? totalPlayers,
    CpuSetupModeChoice? cpuSetupMode,
    Map<String, CpuDifficulty>? manualDifficulties,
    int? easyPercent,
    int? mediumPercent,
    int? hardPercent,
  }) {
    return MatchSetupConfig(
      modeConfig: modeConfig ?? this.modeConfig,
      totalPlayers: totalPlayers ?? this.totalPlayers,
      cpuSetupMode: cpuSetupMode ?? this.cpuSetupMode,
      manualDifficulties: manualDifficulties ?? this.manualDifficulties,
      easyPercent: easyPercent ?? this.easyPercent,
      mediumPercent: mediumPercent ?? this.mediumPercent,
      hardPercent: hardPercent ?? this.hardPercent,
    );
  }
}
