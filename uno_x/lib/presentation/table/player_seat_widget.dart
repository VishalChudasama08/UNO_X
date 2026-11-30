import 'package:flutter/material.dart';

import '../../engine/uno_x_engine.dart';
import '../cards/uno_card_widget.dart';
import '../theme/uno_x_theme.dart';

/// Displays an opponent on the table with Candidate A seat line/card-fan cues,
/// turn halo, dimmed inactive styling, and optional Classic score pill.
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
    this.verticalCompact = false,
    this.classicScore,
  });

  final PlayerSummary player;
  final bool isActiveTurn;
  final bool isSkipHighlighted;
  final bool animationsEnabled;
  final bool compact;
  final bool verticalCompact;
  final int? classicScore;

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
        : Colors.white24;

    final bgColor = isFinished
        ? const Color(0xFF0A1424).withValues(alpha: 0.65)
        : isActiveTurn
        ? const Color(0xFF0B3F7D).withValues(alpha: 0.94)
        : const Color(0xFF0B2952).withValues(alpha: 0.80);

    final fanCount = player.cardCount.clamp(0, 4);

    return Semantics(
      label: isFinished
          ? '${player.name}, finished position ${player.finishingPosition}'
          : '${player.name}, ${player.cardCount} cards${isActiveTurn ? ', current turn' : ''}',
      child: Opacity(
        opacity: (isActiveTurn || isSkipHighlighted || isFinished) ? 1.0 : 0.78,
        child: AnimatedContainer(
          duration: duration,
          padding: EdgeInsets.symmetric(
            horizontal: verticalCompact ? 7 : (compact ? 8 : 11),
            vertical: verticalCompact ? 6 : (compact ? 5 : 7),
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
                  color: UnoXTheme.accentGold.withValues(alpha: 0.34),
                  blurRadius: 12,
                  spreadRadius: 1,
                )
              else if (isSkipHighlighted)
                BoxShadow(
                  color: const Color(0xFFFF7043).withValues(alpha: 0.42),
                  blurRadius: 12,
                  spreadRadius: 1,
                ),
            ],
          ),
          child: verticalCompact
              ? _buildVerticalSeat(isFinished, fanCount)
              : _buildHorizontalSeat(isFinished, fanCount),
        ),
      ),
    );
  }

  Widget _buildMiniFan(int fanCount) {
    if (fanCount <= 0) return const SizedBox.shrink();
    final cardW = verticalCompact ? 13.0 : 14.0;
    final cardH = cardW * 1.45;
    final width = cardW + (fanCount - 1) * 5.0;
    return SizedBox(
      width: width,
      height: cardH,
      child: Stack(
        children: [
          for (var i = 0; i < fanCount; i++)
            Positioned(
              left: i * 5.0,
              child: UnoCardWidget.back(width: cardW, height: cardH),
            ),
        ],
      ),
    );
  }

  Widget _buildVerticalSeat(bool isFinished, int fanCount) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildAvatar(isFinished, radius: 13),
        const SizedBox(height: 4),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 74),
          child: Text(
            player.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: isFinished ? Colors.white54 : Colors.white,
            ),
          ),
        ),
        const SizedBox(height: 3),
        if (isFinished)
          Text(
            '#${player.finishingPosition}',
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              color: UnoXTheme.accentTeal,
            ),
          )
        else ...[
          _buildMiniFan(fanCount),
          const SizedBox(height: 3),
          _buildCountAndBadges(),
        ],
      ],
    );
  }

  Widget _buildHorizontalSeat(bool isFinished, int fanCount) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildAvatar(isFinished, radius: compact ? 13 : 15),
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
                      fontWeight: FontWeight.w800,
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
                  _buildMiniFan(fanCount),
                  const SizedBox(width: 6),
                  _buildCountAndBadges(),
                ],
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildAvatar(bool isFinished, {required double radius}) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: isFinished
          ? Colors.white12
          : isActiveTurn
          ? UnoXTheme.accentGold
          : const Color(0xFF1A4B88),
      child: Text(
        _initials,
        style: TextStyle(
          fontSize: radius * 0.72,
          fontWeight: FontWeight.w900,
          color: isActiveTurn && !isFinished ? Colors.black : Colors.white,
        ),
      ),
    );
  }

  Widget _buildCountAndBadges() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '${player.cardCount}c',
          style: const TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w800,
            color: UnoXTheme.textSecondary,
          ),
        ),
        if (classicScore != null) ...[
          const SizedBox(width: 4),
          Text(
            '• ${classicScore}p',
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              color: UnoXTheme.accentGold,
            ),
          ),
        ],
        if (player.hasDeclaredUno && player.cardCount == 1) ...[
          const SizedBox(width: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
            decoration: BoxDecoration(
              color: UnoXTheme.cardRed,
              borderRadius: BorderRadius.circular(5),
            ),
            child: const Text(
              'UNO',
              style: TextStyle(
                fontSize: 8,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
