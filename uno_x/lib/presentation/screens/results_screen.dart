import 'package:flutter/material.dart';

import '../../engine/uno_x_engine.dart';
import '../settings/app_settings.dart';
import '../theme/table_backdrop.dart';
import '../theme/uno_x_theme.dart';

/// Final results screen showing finishing positions (no points), player
/// identities, Play Again (returns to setup with previous settings preselected),
/// and Main Menu.
class ResultsScreen extends StatelessWidget {
  const ResultsScreen({
    super.key,
    required this.tableTheme,
    required this.players,
    required this.finishedOrder,
    required this.onPlayAgain,
    required this.onMainMenu,
    this.gameMode = GameMode.unoX,
    this.cumulativeScores = const {},
    this.classicGoalPoints,
  });

  final AppTableTheme tableTheme;
  final List<PlayerSummary> players;
  final List<String> finishedOrder;
  final VoidCallback onPlayAgain;
  final VoidCallback onMainMenu;
  final GameMode gameMode;
  final Map<String, int> cumulativeScores;
  final int? classicGoalPoints;

  @override
  Widget build(BuildContext context) {
    final panel = UnoXTheme.surfacePanel(tableTheme);

    final ranked = <PlayerSummary>[
      for (final id in finishedOrder) ...players.where((p) => p.id == id),
    ];

    String rankLabel(int index) => switch (index) {
      0 => 'Winner',
      1 => '2nd Place',
      2 => '3rd Place',
      3 => '4th Place',
      _ => '${index + 1}th Place',
    };

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) onMainMenu();
      },
      child: Scaffold(
        body: TableBackdrop(
          tableTheme: tableTheme,
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        gameMode == GameMode.classic
                            ? 'Classic Match Results'
                            : 'Match Results',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(
                              fontSize: 26,
                              color: UnoXTheme.accentGold,
                            ),
                      ),
                      if (gameMode == GameMode.classic &&
                          classicGoalPoints != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Target Score: $classicGoalPoints pts',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: UnoXTheme.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                      const SizedBox(height: 14),
                      for (var i = 0; i < ranked.length; i++)
                        Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: panel,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: i == 0
                                  ? UnoXTheme.accentGold
                                  : Colors.white12,
                              width: i == 0 ? 1.8 : 1.0,
                            ),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 16,
                                backgroundColor: i == 0
                                    ? UnoXTheme.accentGold
                                    : Colors.white12,
                                child: Text(
                                  '#${i + 1}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 12,
                                    color: i == 0 ? Colors.black : Colors.white,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  ranked[i].name,
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: i == 0
                                        ? FontWeight.w800
                                        : FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              Text(
                                gameMode == GameMode.classic
                                    ? '${cumulativeScores[ranked[i].id] ?? 0} pts • ${rankLabel(i)}'
                                    : rankLabel(i),
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: i == 0
                                      ? UnoXTheme.accentGold
                                      : UnoXTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              key: const ValueKey('results_main_menu_button'),
                              onPressed: onMainMenu,
                              icon: const Icon(Icons.home_rounded),
                              label: const Text('Main Menu'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton.icon(
                              key: const ValueKey('results_play_again_button'),
                              onPressed: onPlayAgain,
                              icon: const Icon(Icons.replay_rounded),
                              label: const Text('Play Again'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
