import 'package:flutter/material.dart';

import '../../core/constants/game_constants.dart';
import '../../core/theme/uno_theme.dart';

/// Faithful recreation of `guideContainer` (`canvas.js:306-316`, `game.js:941-942, 3050-3060`).
class GuidePill extends StatelessWidget {
  const GuidePill({
    super.key,
    required this.text,
    this.stageWidth = GameConstants.portraitStageW,
    this.stageHeight = GameConstants.portraitStageH,
  });

  final String? text;
  final double stageWidth;
  final double stageHeight;

  @override
  Widget build(BuildContext context) {
    final cx = stageWidth / 2;
    final cy = stageHeight * 0.60;

    return Positioned(
      left: cx - 136.5,
      top: cy - 21,
      width: 273,
      height: 42,
      child: IgnorePointer(
        child: AnimatedOpacity(
          opacity: text == null ? 0.0 : 1.0,
          duration: const Duration(milliseconds: 500),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Image.asset(
                'assets/images/item_instruction.png',
                width: 273,
                height: 42,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    text ?? '',
                    style: UnoTheme.textStyle(fontSize: 20),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
