import 'package:flutter/material.dart';

import '../../core/constants/game_constants.dart';
import '../../core/theme/uno_theme.dart';

/// Faithful recreation of `uno_vertical` `'result'` (`GAME OVER`) screen (`canvas.js:318-346, 615-636`).
class ResultScreen extends StatefulWidget {
  const ResultScreen({
    super.key,
    required this.humanScore,
    required this.onContinuePressed,
  });

  final int humanScore;
  final VoidCallback onContinuePressed;

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _scoreController;

  @override
  void initState() {
    super.initState();
    _scoreController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..forward();
  }

  @override
  void dispose() {
    _scoreController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const w = GameConstants.portraitStageW;
    const h = GameConstants.portraitStageH;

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
          Positioned(
            left: 0,
            right: 0,
            top: h * 0.40 - 54,
            child: Center(
              child: Text(
                'GAME OVER',
                style: UnoTheme.textStyle(fontSize: 60),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: h * 0.48 - 55,
            child: Center(
              child: AnimatedBuilder(
                animation: _scoreController,
                builder: (context, _) {
                  final animatedScore =
                      (widget.humanScore * _scoreController.value).round();
                  return Text(
                    '${animatedScore}PTS',
                    style: UnoTheme.textStyle(
                      fontSize: 75,
                      color: UnoTheme.highlightOrange,
                    ),
                  );
                },
              ),
            ),
          ),
          Positioned(
            left: (w - 253) / 2,
            top: h * 0.64 - 39,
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
}
