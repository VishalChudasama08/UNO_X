import 'package:flutter/material.dart';

import '../../core/constants/game_constants.dart';
import '../../core/theme/uno_theme.dart';

/// Faithful recreation of `confirmContainer` (`canvas.js:432-462, 638-651`).
class ExitDialog extends StatelessWidget {
  const ExitDialog({
    super.key,
    required this.onConfirm,
    required this.onCancel,
  });

  final VoidCallback onConfirm;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    const w = GameConstants.portraitStageW;
    const h = GameConstants.portraitStageH;

    return Stack(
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
              'EXIT GAME',
              style: UnoTheme.textStyle(fontSize: 60),
            ),
          ),
        ),
        Positioned(
          left: 100,
          right: 100,
          top: h * 0.48 - 30,
          child: Center(
            child: Text(
              'Are you sure you want\nto quit game?',
              textAlign: TextAlign.center,
              style: UnoTheme.textStyle(fontSize: 38, height: 1.25),
            ),
          ),
        ),
        Positioned(
          left: w / 2 - 130 - 126.5,
          top: h * 0.64 - 38.5,
          child: GestureDetector(
            onTap: onConfirm,
            child: Image.asset(
              'assets/images/button_confirm.png',
              width: 253,
              height: 77,
            ),
          ),
        ),
        Positioned(
          left: w / 2 + 130 - 126.5,
          top: h * 0.64 - 39,
          child: GestureDetector(
            onTap: onCancel,
            child: Image.asset(
              'assets/images/button_cancel.png',
              width: 253,
              height: 78,
            ),
          ),
        ),
      ],
    );
  }
}
