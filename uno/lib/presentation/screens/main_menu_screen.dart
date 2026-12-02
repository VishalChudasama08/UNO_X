import 'package:flutter/material.dart';

import '../../core/constants/game_constants.dart';

/// Faithful recreation of `uno_vertical` `'main'` page (`logo_p.png` + `button_play.png`).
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
          Positioned.fill(
            child: Image.asset(
              'assets/images/logo_p.png',
              fit: BoxFit.contain,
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
