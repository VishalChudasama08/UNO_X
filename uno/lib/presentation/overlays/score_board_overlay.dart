import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/constants/game_constants.dart';
import '../../core/theme/uno_theme.dart';
import '../../engine/models/player_state.dart';
import '../../engine/scoring/round_scorer.dart';

/// Faithful recreation of `cardScoreContainer` (`canvas.js:286-304`, `game.js:3067-3272`).
class ScoreBoardOverlay extends StatefulWidget {
  const ScoreBoardOverlay({
    super.key,
    required this.players,
    required this.goalPoints,
    required this.roundResult,
    this.stageWidth = GameConstants.portraitStageW,
    this.stageHeight = GameConstants.portraitStageH,
  });

  final List<PlayerState> players;
  final int goalPoints;
  final RoundScoreResult roundResult;
  final double stageWidth;
  final double stageHeight;

  @override
  State<ScoreBoardOverlay> createState() => _ScoreBoardOverlayState();
}

class _ScoreBoardOverlayState extends State<ScoreBoardOverlay>
    with TickerProviderStateMixin {
  late final AnimationController _fadeController;
  late final AnimationController _scoreController;
  late final AnimationController _blinkController;
  Timer? _scoreDelayTimer;
  int _winnerPulseRemaining = 2;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    )..forward();

    _scoreController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _scoreDelayTimer = Timer(const Duration(milliseconds: 700), () {
      if (mounted) _scoreController.forward();
    });

    _blinkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
      lowerBound: 0.65,
      upperBound: 1.0,
      value: 1.0,
    )..addStatusListener(_onBlinkStatus);
    _blinkController.reverse(from: 1.0);
  }

  void _onBlinkStatus(AnimationStatus status) {
    if (status == AnimationStatus.dismissed) {
      _blinkController.forward();
    } else if (status == AnimationStatus.completed &&
        _winnerPulseRemaining > 0) {
      _winnerPulseRemaining--;
      _blinkController.reverse();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _scoreDelayTimer?.cancel();
      _fadeController.value = 1.0;
      _scoreController.value = 1.0;
      _winnerPulseRemaining = 0;
      _blinkController
        ..stop()
        ..value = 1.0;
    }
  }

  @override
  void dispose() {
    _scoreDelayTimer?.cancel();
    _fadeController.dispose();
    _scoreController.dispose();
    _blinkController
      ..removeStatusListener(_onBlinkStatus)
      ..dispose();
    super.dispose();
  }

  String get _roundStatusText {
    final winner = widget.players[widget.roundResult.winnerIndex];
    if (widget.roundResult.matchEnded) {
      return winner.index == 0
          ? 'YOU WIN THE GAME'
          : '${winner.name} WINS THE GAME';
    }
    return winner.index == 0 ? 'YOU WIN THIS ROUND' : 'YOU LOSE THIS ROUND';
  }

  @override
  Widget build(BuildContext context) {
    final cx = widget.stageWidth / 2;
    final cy = widget.stageHeight / 2;

    return Positioned(
      left: cx - 194,
      top: cy - 180,
      width: 388,
      height: 350,
      child: FadeTransition(
        opacity: _fadeController,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              top: 0,
              child: Image.asset(
                'assets/images/item_score_top.png',
                width: 376,
                height: 287,
              ),
            ),
            // Positioned flush against bottom edge of item_score_top (y = 287) with zero gap
            Positioned(
              top: 90,
              child: Image.asset(
                'assets/images/item_score.png',
                width: 388,
                height: 249,
              ),
            ),
            Positioned(
              top: 22,
              left: 24,
              right: 24,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'GOAL POINT (${widget.goalPoints}PTS)',
                    style: UnoTheme.textStyle(fontSize: 23),
                  ),
                  const SizedBox(height: 10),
                  Image.asset(
                    'assets/images/item_score_divide.png',
                    width: 333,
                    height: 3,
                  ),
                  const SizedBox(height: 14),
                  for (var i = 0; i < widget.players.length; i++) ...[
                    _buildPlayerRow(widget.players[i]),
                    if (i < widget.players.length - 1) ...[
                      const SizedBox(height: 8),
                      Image.asset(
                        'assets/images/item_score_divide.png',
                        width: 333,
                        height: 3,
                      ),
                      const SizedBox(height: 8),
                    ],
                  ],
                ],
              ),
            ),
            Positioned(
              top: 286,
              left: 24,
              right: 24,
              height: 44,
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    _roundStatusText,
                    style: UnoTheme.textStyle(fontSize: 25),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlayerRow(PlayerState player) {
    final isWinner = player.index == widget.roundResult.winnerIndex;
    final startScore =
        isWinner ? player.score - widget.roundResult.pointsEarned : player.score;
    final color = isWinner ? UnoTheme.highlightOrange : UnoTheme.white;
    final style = UnoTheme.textStyle(fontSize: 21, color: color);

    final rowContent = Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            isWinner
                ? '${player.name} (+${widget.roundResult.pointsEarned}PTS)'
                : player.name,
            overflow: TextOverflow.ellipsis,
            style: style,
          ),
        ),
        if (isWinner)
          AnimatedBuilder(
            animation: _scoreController,
            builder: (context, _) {
              final shownScore = (startScore +
                      widget.roundResult.pointsEarned * _scoreController.value)
                  .round();
              return Text('${shownScore}PTS', style: style);
            },
          )
        else
          Text('${player.score}PTS', style: style),
      ],
    );

    if (!isWinner) return rowContent;
    return FadeTransition(opacity: _blinkController, child: rowContent);
  }
}
