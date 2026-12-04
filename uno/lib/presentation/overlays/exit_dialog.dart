import 'package:flutter/material.dart';

import '../../core/constants/game_constants.dart';
import '../../core/theme/uno_theme.dart';

/// Faithful recreation of `confirmContainer` (`canvas.js:432-462, 638-651`).
class ExitDialog extends StatelessWidget {
  const ExitDialog({
    super.key,
    required this.onConfirm,
    required this.onCancel,
    this.title = 'EXIT GAME',
    this.message = 'Are you sure you want\nto quit game?',
    this.stageWidth = GameConstants.portraitStageW,
    this.stageHeight = GameConstants.portraitStageH,
  });

  final VoidCallback onConfirm;
  final VoidCallback onCancel;
  final String title;
  final String message;
  final double stageWidth;
  final double stageHeight;

  @override
  Widget build(BuildContext context) {
    final w = stageWidth;
    final h = stageHeight;
    final cy = h / 2;
    const panelW = GameConstants.portraitStageW;

    return Stack(
      children: [
        const Positioned.fill(
          child: ColoredBox(color: Color.fromARGB(77, 0, 0, 0)),
        ),
        Positioned(
          left: (w - panelW) / 2,
          top: cy - GameConstants.portraitStageH / 2,
          width: panelW,
          height: GameConstants.portraitStageH,
          child: Image.asset(
            'assets/images/item_pop_p.png',
            fit: BoxFit.contain,
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: cy - 160,
          child: Center(
            child: Text(
              title,
              style: UnoTheme.textStyle(fontSize: 56),
            ),
          ),
        ),
        Positioned(
          left: (w - panelW) / 2 + 90,
          right: (w - panelW) / 2 + 90,
          top: cy - 55,
          child: Center(
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: UnoTheme.textStyle(fontSize: 36, height: 1.25),
            ),
          ),
        ),
        Positioned(
          left: w / 2 - 130 - 126.5,
          top: cy + 106,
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
          top: cy + 105,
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
