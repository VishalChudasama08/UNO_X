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
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _fadeController.value = 0.5;
    }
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
    final showPenaltyIcon =
        iconAsset == null && widget.event.statusKey == 'penalty';

    return Positioned(
      left: cx - (useLong ? 194 : 144),
      top: cy + 8,
      width: useLong ? 388 : 288,
      height: 176,
      child: IgnorePointer(
        child: Transform.scale(
          scale: 0.88,
          alignment: Alignment.topCenter,
          child: AnimatedBuilder(
            animation: _fadeController,
            builder: (context, child) {
              final t = _fadeController.value;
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
                  top: 56,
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
                      height: 86,
                      fit: BoxFit.contain,
                    ),
                  )
                else if (showPenaltyIcon)
                  Positioned(
                    top: 6,
                    child: Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFFD93829),
                        border: Border.all(color: Colors.white, width: 3),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x66000000),
                            blurRadius: 6,
                            offset: Offset(0, 3),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.warning_amber_rounded,
                        color: Color(0xFFFFD54F),
                        size: 40,
                      ),
                    ),
                  ),
                if (widget.event.title.isNotEmpty)
                  Positioned(
                    top: 68,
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
                  top: widget.event.title.isNotEmpty ? 102 : 90,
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
      ),
    );
  }
}
