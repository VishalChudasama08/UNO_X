import 'package:flutter/material.dart';

import '../../engine/uno_x_engine.dart';
import '../theme/uno_x_theme.dart';

/// Modal breakdown shown between rounds in point-scoring [GameMode.classic]
/// matches when a round ends and no player has reached [summary.goalPoints] yet.
class ClassicRoundSummaryOverlay extends StatelessWidget {
  const ClassicRoundSummaryOverlay({
    super.key,
    required this.summary,
    required this.players,
    required this.onNextRound,
    required this.onMainMenu,
  });

  final ClassicRoundSummary summary;
  final List<PlayerSummary> players;
  final VoidCallback onNextRound;
  final VoidCallback onMainMenu;

  @override
  Widget build(BuildContext context) {
    final winnerName =
        players.where((p) => p.id == summary.winnerId).firstOrNull?.name ??
        summary.winnerId;

    return Positioned.fill(
      key: const ValueKey('classic_round_summary_overlay'),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {},
        child: Container(
          color: Colors.black.withValues(alpha: 0.72),
          alignment: Alignment.center,
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Material(
              color: const Color(0xFF22252C),
              borderRadius: BorderRadius.circular(UnoXTheme.panelRadius),
              elevation: 16,
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(UnoXTheme.panelRadius),
                  border: Border.all(
                    color: UnoXTheme.panelBorderLight.withValues(alpha: 0.7),
                    width: 1.8,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Round ${summary.roundNumber} Complete',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                        color: UnoXTheme.accentGold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$winnerName won the round (+${summary.pointsAwarded} pts • Goal: ${summary.goalPoints} pts)',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: UnoXTheme.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    for (final player in players) ...[
                      Container(
                        margin: const EdgeInsets.only(bottom: 6),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: player.id == summary.winnerId
                              ? UnoXTheme.accentGold.withValues(alpha: 0.14)
                              : Colors.white.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: player.id == summary.winnerId
                                ? UnoXTheme.accentGold
                                : Colors.white12,
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    player.name,
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                  Text(
                                    player.id == summary.winnerId
                                        ? 'Round Winner (+${summary.pointsAwarded} pts)'
                                        : 'Hand left: ${summary.remainingHandPoints[player.id] ?? 0} pts',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: UnoXTheme.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              '${summary.cumulativeScores[player.id] ?? 0} / ${summary.goalPoints}',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w900,
                                color: player.id == summary.winnerId
                                    ? UnoXTheme.accentGold
                                    : Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: onMainMenu,
                            child: const Text('Main Menu'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton.icon(
                            key: const ValueKey('classic_next_round_button'),
                            onPressed: onNextRound,
                            icon: const Icon(Icons.skip_next_rounded),
                            label: const Text('Next Round'),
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
    );
  }
}
