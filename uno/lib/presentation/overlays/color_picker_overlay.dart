import 'package:flutter/material.dart';

import '../../core/constants/game_constants.dart';
import '../../core/theme/uno_theme.dart';
import '../../engine/models/card_model.dart';
import '../widgets/horizontal_sprite_frame.dart';

/// Faithful recreation of `colorsContainer` (`canvas.js:235-261`, `game.js:1604-1685`).
class ColorPickerOverlay extends StatelessWidget {
  const ColorPickerOverlay({
    super.key,
    required this.isHumanPicking,
    required this.rouletteHighlightedIndex,
    required this.onColorSelected,
    this.stageWidth = GameConstants.portraitStageW,
    this.stageHeight = GameConstants.portraitStageH,
  });

  final bool isHumanPicking;
  final int? rouletteHighlightedIndex;
  final ValueChanged<CardColor> onColorSelected;
  final double stageWidth;
  final double stageHeight;

  @override
  Widget build(BuildContext context) {
    final cx = stageWidth / 2;
    final cy = stageHeight / 2;

    return Positioned(
      left: cx - 144,
      top: cy - 155,
      width: 288,
      height: 310,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Image.asset(
            'assets/images/item_color_bg.png',
            width: 288,
            height: 310,
          ),
          // colorsInnerContainer offset y = -20
          Transform.translate(
            offset: const Offset(0, -20),
            child: SizedBox(
              width: 220,
              height: 220,
              child: Stack(
                children: [
                  _tile(0, left: 5, top: 5), // Red: (-55, -55)
                  _tile(1, left: 115, top: 5), // Blue: (+55, -55)
                  _tile(2, left: 5, top: 115), // Yellow: (-55, +55)
                  _tile(3, left: 115, top: 115), // Green: (+55, +55)
                ],
              ),
            ),
          ),
          Positioned(
            bottom: 18,
            left: 0,
            right: 0,
            child: Center(
              child: Text(
                isHumanPicking ? 'PICK COLORS' : 'PICKING COLORS',
                style: UnoTheme.textStyle(fontSize: 26),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tile(
    int colorIndex, {
    required double left,
    required double top,
  }) {
    final color = CardColor.values[colorIndex];
    final int frameIndex;
    if (isHumanPicking || rouletteHighlightedIndex == null) {
      frameIndex = colorIndex;
    } else {
      frameIndex =
          rouletteHighlightedIndex == colorIndex ? colorIndex : colorIndex + 4;
    }

    return Positioned(
      left: left,
      top: top,
      child: GestureDetector(
        onTap: isHumanPicking ? () => onColorSelected(color) : null,
        child: HorizontalSpriteFrame(
          assetPath: 'assets/sprites/item_colors.png',
          frameIndex: frameIndex,
          frameCount: 8,
          width: 100,
          height: 100,
        ),
      ),
    );
  }
}
