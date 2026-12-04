import 'package:flutter/material.dart';

import '../../core/constants/game_constants.dart';
import '../../core/theme/uno_theme.dart';
import '../../engine/events/game_event.dart';
import '../../engine/models/card_model.dart';

/// Faithful recreation of `statusContainer` (`canvas.js:263-284`, `game.js:2933-3000`).
class ActionStatusBanner extends StatefulWidget {
  const ActionStatusBanner({
    super.key,
    required this.event,
    this.stageWidth = GameConstants.portraitStageW,
    this.stageHeight = GameConstants.portraitStageH,
  });

  final StatusBannerEvent event;
  final double stageWidth;
  final double stageHeight;

  @override
  State<ActionStatusBanner> createState() => _ActionStatusBannerState();
}

class _ActionStatusBannerState extends State<ActionStatusBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fadeController;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(
        milliseconds: GameConstants.statusFadeMs * 2 + GameConstants.statusHoldMs,
      ),
    )..forward();
  }

  @override
  void didUpdateWidget(covariant ActionStatusBanner oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.event != oldWidget.event) {
      _fadeController
        ..reset()
        ..forward();
    }
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cx = widget.stageWidth / 2;
    final cy = widget.stageHeight / 2;
    final useLong = widget.event.subtitle.length > 16;
    final iconAsset = widget.event.cardType?.statusIconAsset;

    return Positioned(
      left: cx - (useLong ? 194 : 144),
      top: cy - 110,
      width: useLong ? 388 : 288,
      height: 200,
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: _fadeController,
          builder: (context, child) {
            final t = _fadeController.value;
            // 0.5s fade in (0..0.25), 1.0s hold (0.25..0.75), 0.5s fade out (0.75..1.0)
            final double opacity;
            if (t < 0.25) {
              opacity = t / 0.25;
            } else if (t < 0.75) {
              opacity = 1.0;
            } else {
              opacity = (1.0 - t) / 0.25;
            }
            return Opacity(opacity: opacity.clamp(0.0, 1.0), child: child);
          },
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned(
                top: 60,
                child: Image.asset(
                  useLong
                      ? 'assets/images/item_status_long.png'
                      : 'assets/images/item_status.png',
                  width: useLong ? 388 : 288,
                  height: useLong ? 99 : 100,
                ),
              ),
              if (iconAsset != null)
                Positioned(
                  top: 0,
                  child: Image.asset(
                    iconAsset,
                    height: 92,
                    fit: BoxFit.contain,
                  ),
                ),
              if (widget.event.title.isNotEmpty)
                Positioned(
                  top: 72,
                  left: 16,
                  right: 16,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      widget.event.title,
                      textAlign: TextAlign.center,
                      style: UnoTheme.textStyle(fontSize: 26),
                    ),
                  ),
                ),
              Positioned(
                top: widget.event.title.isNotEmpty ? 106 : 94,
                left: 18,
                right: 18,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    widget.event.subtitle,
                    textAlign: TextAlign.center,
                    style: UnoTheme.textStyle(fontSize: 23),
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
