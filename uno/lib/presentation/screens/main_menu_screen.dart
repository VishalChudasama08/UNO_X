import 'package:flutter/material.dart';

import '../../core/constants/game_constants.dart';
import '../../core/theme/uno_theme.dart';

/// Home page keeping original `logo_p.png` ribbon & 4 color tiles with `UNO GAMES` title.
class MainMenuScreen extends StatelessWidget {
  const MainMenuScreen({
    super.key,
    required this.onPlayPressed,
  });

  final VoidCallback onPlayPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: Stack(
        fit: StackFit.expand,
        clipBehavior: Clip.none,
        children: [
          // Top yellow PLAY ribbon from original logo_p.png (y = 195..231)
          Positioned.fill(
            child: ClipRect(
              clipper: const _StageBandClipper(top: 0, bottom: 231),
              child: Image.asset(
                'assets/images/logo_p.png',
                fit: BoxFit.contain,
              ),
            ),
          ),
          // UNO GAMES title replacing baked-in FOUR COLORS text (y = 235..435)
          Positioned(
            left: 0,
            right: 0,
            top: 235,
            height: 205,
            child: Center(
              child: Text(
                'UNO\nGAMES',
                textAlign: TextAlign.center,
                style: UnoTheme.textStyle(
                  fontSize: 102,
                  height: 0.94,
                ).copyWith(
                  shadows: const [
                    Shadow(
                      offset: Offset(0, 6),
                      color: Color(0x45000000),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Bottom 4 glossy colored squares from original logo_p.png (y = 447..671)
          Positioned.fill(
            child: ClipRect(
              clipper: const _StageBandClipper(top: 440, bottom: 1024),
              child: Image.asset(
                'assets/images/logo_p.png',
                fit: BoxFit.contain,
              ),
            ),
          ),
          Positioned(
            left: (GameConstants.portraitStageW - 253) / 2,
            top: GameConstants.portraitStageH * 0.73 - 39,
            child: GestureDetector(
              onTap: onPlayPressed,
              child: Image.asset(
                'assets/images/button_play.png',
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

class _StageBandClipper extends CustomClipper<Rect> {
  const _StageBandClipper({required this.top, required this.bottom});

  final double top;
  final double bottom;

  @override
  Rect getClip(Size size) {
    final scaleY = size.height / GameConstants.portraitStageH;
    return Rect.fromLTRB(0, top * scaleY, size.width, bottom * scaleY);
  }

  @override
  bool shouldReclip(covariant _StageBandClipper oldClipper) =>
      oldClipper.top != top || oldClipper.bottom != bottom;
}
