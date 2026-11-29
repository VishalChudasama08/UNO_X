import 'package:flutter/material.dart';

import '../../engine/uno_x_engine.dart';
import '../theme/uno_x_theme.dart';

/// Displays an opponent (or human status badge in spectator mode) on the table.
///
/// Intentionally never receives or displays CPU difficulty.
class PlayerSeatWidget extends StatelessWidget {
  const PlayerSeatWidget({
    super.key,
    required this.player,
    required this.isActiveTurn,
    required this.isSkipHighlighted,
    required this.animationsEnabled,
    this.compact = false,
  });

  final PlayerSummary player;
  final bool isActiveTurn;
  final bool isSkipHighlighted;
  final bool animationsEnabled;
  final bool compact;

  String get _initials {
    final parts = player.name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return player.name.length >= 2
        ? player.name.substring(0, 2).toUpperCase()
        : player.name.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final isFinished = player.isFinished;
    final duration = animationsEnabled
        ? const Duration(milliseconds: 180)
        : Duration.zero;

    final borderColor = isSkipHighlighted
        ? const Color(0xFFFF7043)
        : isActiveTurn && !isFinished
        ? UnoXTheme.accentGold
        : isFinished
        ? Colors.white24
        : Colors.white12;

    final bgColor = isFinished
        ? const Color(0xFF141820).withValues(alpha: 0.72)
        : const Color(0xFF1B2331).withValues(alpha: 0.94);

    return Semantics(
      label: isFinished
          ? '${player.name}, finished position ${player.finishingPosition}'
          : '${player.name}, ${player.cardCount} cards${isActiveTurn ? ', current turn' : ''}',
      child: AnimatedContainer(
        duration: duration,
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 8 : 11,
          vertical: compact ? 5 : 7,
        ),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: borderColor,
            width: isActiveTurn || isSkipHighlighted ? 2.2 : 1.1,
          ),
          boxShadow: [
            if (isActiveTurn && !isFinished)
              BoxShadow(
                color: UnoXTheme.accentGold.withValues(alpha: 0.28),
                blurRadius: 12,
                spreadRadius: 1,
              )
            else if (isSkipHighlighted)
              BoxShadow(
                color: const Color(0xFFFF7043).withValues(alpha: 0.40),
                blurRadius: 12,
                spreadRadius: 1,
              ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: compact ? 13 : 16,
              backgroundColor: isFinished
                  ? Colors.white12
                  : isActiveTurn
                  ? UnoXTheme.accentGold
                  : const Color(0xFF2D3A4F),
              child: Text(
                _initials,
                style: TextStyle(
                  fontSize: compact ? 10 : 11,
                  fontWeight: FontWeight.w800,
                  color: isActiveTurn && !isFinished
                      ? Colors.black
                      : Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: compact ? 74 : 92),
                      child: Text(
                        player.name,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: compact ? 11.5 : 12.5,
                          fontWeight: FontWeight.w700,
                          color: isFinished ? Colors.white54 : Colors.white,
                        ),
                      ),
                    ),
                    if (isActiveTurn && !isFinished) ...[
                      const SizedBox(width: 5),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: UnoXTheme.accentGold,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'TURN',
                          style: TextStyle(
                            fontSize: 8.5,
                            fontWeight: FontWeight.w900,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ],
                    if (isSkipHighlighted) ...[
                      const SizedBox(width: 5),
                      const Icon(
                        Icons.block,
                        size: 14,
                        color: Color(0xFFFF7043),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                if (isFinished)
                  Text(
                    'Finished #${player.finishingPosition}',
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: UnoXTheme.accentTeal,
                    ),
                  )
                else
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.style_rounded,
                        size: 12,
                        color: UnoXTheme.textSecondary,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        '${player.cardCount} card${player.cardCount == 1 ? '' : 's'}',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: UnoXTheme.textSecondary,
                        ),
                      ),
                      if (player.hasDeclaredUno && player.cardCount == 1) ...[
                        const SizedBox(width: 5),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: UnoXTheme.cardRed,
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: const Text(
                            'UNO',
                            style: TextStyle(
                              fontSize: 8.5,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
