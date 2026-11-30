import 'package:flutter/material.dart';

/// Renders a single frame from a horizontal sprite sheet (e.g. `item_colors.png`, `800×100`, 8 frames of `100×100`).
class HorizontalSpriteFrame extends StatelessWidget {
  const HorizontalSpriteFrame({
    super.key,
    required this.assetPath,
    required this.frameIndex,
    required this.frameCount,
    required this.width,
    required this.height,
  });

  final String assetPath;
  final int frameIndex;
  final int frameCount;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final safeIndex = frameIndex.clamp(0, frameCount - 1);
    return SizedBox(
      width: width,
      height: height,
      child: ClipRect(
        child: OverflowBox(
          minWidth: width * frameCount,
          maxWidth: width * frameCount,
          minHeight: height,
          maxHeight: height,
          alignment: Alignment.topLeft,
          child: Transform.translate(
            offset: Offset(-safeIndex * width, 0),
            child: Image.asset(
              assetPath,
              width: width * frameCount,
              height: height,
              fit: BoxFit.fill,
              filterQuality: FilterQuality.medium,
            ),
          ),
        ),
      ),
    );
  }
}
