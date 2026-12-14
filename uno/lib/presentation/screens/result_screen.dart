import 'package:flutter/material.dart';

import '../../core/constants/game_constants.dart';
import '../../core/theme/uno_theme.dart';
import '../../engine/models/player_state.dart';

/// Multi-player match results leaderboard keeping original `item_pop_p.png` styling.
class ResultScreen extends StatefulWidget {
  const ResultScreen({
    super.key,
    required this.players,
    this.winnerIndex,
    required this.onContinuePressed,
  });

  final List<PlayerState> players;
  final int? winnerIndex;
  final VoidCallback onContinuePressed;

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _scoreController;
  late List<PlayerState> _rankedPlayers;

  @override
  void initState() {
    super.initState();
    _rankedPlayers = _computeRankedPlayers();
    _scoreController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    )..forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _scoreController.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(covariant ResultScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.players != oldWidget.players ||
        widget.winnerIndex != oldWidget.winnerIndex) {
      _rankedPlayers = _computeRankedPlayers();
    }
  }

  @override
  void dispose() {
    _scoreController.dispose();
    super.dispose();
  }

  List<PlayerState> _computeRankedPlayers() {
    final sorted = List<PlayerState>.from(widget.players);
    sorted.sort((a, b) {
      final scoreCmp = b.score.compareTo(a.score);
      if (scoreCmp != 0) return scoreCmp;
      if (widget.winnerIndex != null) {
        if (a.index == widget.winnerIndex) return -1;
        if (b.index == widget.winnerIndex) return 1;
      }
      return a.index.compareTo(b.index);
    });
    return sorted;
  }

  @override
  Widget build(BuildContext context) {
    const w = GameConstants.portraitStageW;
    final ranked = _rankedPlayers;
    final effectiveWinnerIdx = widget.winnerIndex ??
        (ranked.isNotEmpty ? ranked.first.index : null);

    final rowHeight = ranked.length >= 4 ? 36.0 : 44.0;
    final rowFont = ranked.length >= 4 ? 22.0 : 25.0;

    return SizedBox.expand(
      child: Stack(
        fit: StackFit.expand,
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/item_pop_p.png',
              fit: BoxFit.contain,
            ),
          ),
          // Header inside item_pop_p top light-blue band (y = 308..412)
          Positioned(
            left: 0,
            right: 0,
            top: 326,
            child: Center(
              child: Text(
                'GAME OVER',
                style: UnoTheme.textStyle(fontSize: 56),
              ),
            ),
          ),
          // Ranked leaderboard inside item_pop_p dark-blue body (y = 418..614)
          Positioned(
            left: 96,
            right: 96,
            top: 422,
            height: 192,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'PLAYER',
                        style: UnoTheme.textStyle(
                          fontSize: 16,
                          color: Colors.white70,
                        ),
                      ),
                      Text(
                        'FINAL POINTS',
                        style: UnoTheme.textStyle(
                          fontSize: 16,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                for (var i = 0; i < ranked.length; i++) ...[
                  _buildPlayerRow(
                    player: ranked[i],
                    rank: i + 1,
                    isWinner: ranked[i].index == effectiveWinnerIdx,
                    height: rowHeight,
                    fontSize: rowFont,
                  ),
                  if (i < ranked.length - 1) const SizedBox(height: 4),
                ],
              ],
            ),
          ),
          // Continue button anchored cleanly near bottom of dark-blue panel
          Positioned(
            left: (w - 253) / 2,
            top: 622,
            child: GestureDetector(
              onTap: widget.onContinuePressed,
              child: Image.asset(
                'assets/images/button_continue.png',
                width: 253,
                height: 78,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlayerRow({
    required PlayerState player,
    required int rank,
    required bool isWinner,
    required double height,
    required double fontSize,
  }) {
    final rowColor = isWinner
        ? UnoTheme.highlightOrange.withValues(alpha: 0.24)
        : Colors.white.withValues(alpha: 0.06);
    final scoreStyle = UnoTheme.textStyle(
      fontSize: fontSize,
      color: isWinner ? UnoTheme.highlightOrange : UnoTheme.white,
    );

    return Container(
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: rowColor,
        borderRadius: BorderRadius.circular(10),
        border: isWinner
            ? Border.all(color: UnoTheme.highlightOrange, width: 1.8)
            : null,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 28,
                child: isWinner
                    ? const Icon(
                        Icons.emoji_events_rounded,
                        color: Color(0xFFFFD54F),
                        size: 22,
                      )
                    : Text(
                        '#$rank',
                        style: UnoTheme.textStyle(
                          fontSize: fontSize - 4,
                          color: Colors.white70,
                        ),
                      ),
              ),
              const SizedBox(width: 6),
              Text(
                player.name,
                style: UnoTheme.textStyle(
                  fontSize: fontSize,
                  color: isWinner ? const Color(0xFFFFF1D6) : UnoTheme.white,
                ),
              ),
            ],
          ),
          FadeTransition(
            opacity: _scoreController,
            child: Text('${player.score} PTS', style: scoreStyle),
          ),
        ],
      ),
    );
  }
}
