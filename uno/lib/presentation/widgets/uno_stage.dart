import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../audio/audio_service.dart';
import '../../core/constants/game_constants.dart';
import 'settings_hud.dart';

/// Shared virtual-stage wrapper reproducing `uno_vertical`'s `resizeGameFunc()`
/// (`stageW = 768, stageH = 1024, contentW = 576, contentH = 900`).
class UnoStage extends StatelessWidget {
  const UnoStage({
    super.key,
    required this.audioService,
    required this.child,
    this.inGame = false,
    this.showPopScrim = false,
    this.onExitPressed,
  });

  final AudioService audioService;
  final Widget child;
  final bool inGame;
  final bool showPopScrim;
  final VoidCallback? onExitPressed;

  static StageGeometry computeGeometry(Size available) {
    const stageW = GameConstants.portraitStageW; // 768
    const stageH = GameConstants.portraitStageH; // 1024
    const contentW = GameConstants.portraitContentW; // 576
    const contentH = GameConstants.portraitContentH; // 900

    var scale = math.min(available.width / contentW, available.height / contentH);
    if (available.width > stageW && available.height > stageH) {
      scale = math.min(available.width / stageW, available.height / stageH);
    }
    if (scale <= 0 || !scale.isFinite) {
      scale = 1.0;
    }

    final scaledW = stageW * scale;
    final scaledH = stageH * scale;
    final left = (available.width - scaledW) / 2;
    final top = (available.height - scaledH) / 2;

    return StageGeometry(
      scale: scale,
      rect: Rect.fromLTWH(left, top, scaledW, scaledH),
    );
  }

  @override
  Widget build(BuildContext context) {
    final safePadding = MediaQuery.paddingOf(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/images/background_p.png',
              fit: BoxFit.cover,
              gaplessPlayback: true,
            ),
            if (showPopScrim) _OuterPopScrim(safePadding: safePadding),
            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final geom = computeGeometry(constraints.biggest);
                  return Stack(
                    fit: StackFit.expand,
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        left: geom.rect.left,
                        top: geom.rect.top,
                        width: geom.rect.width,
                        height: geom.rect.height,
                        child: FittedBox(
                          fit: BoxFit.fill,
                          child: SizedBox(
                            width: GameConstants.portraitStageW,
                            height: GameConstants.portraitStageH,
                            child: child,
                          ),
                        ),
                      ),
                      Positioned(
                        top: 8,
                        right: 10,
                        child: SettingsHud(
                          audioService: audioService,
                          inGame: inGame,
                          onExitPressed: onExitPressed,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class StageGeometry {
  const StageGeometry({required this.scale, required this.rect});
  final double scale;
  final Rect rect;
}

/// Extends `item_pop_p.png`'s `ARGB(77, 0, 0, 0)` scrim seamlessly into taller-screen margins.
class _OuterPopScrim extends StatelessWidget {
  const _OuterPopScrim({required this.safePadding});

  final EdgeInsets safePadding;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final safeW = (constraints.maxWidth - safePadding.horizontal)
              .clamp(0.0, double.infinity);
          final safeH = (constraints.maxHeight - safePadding.vertical)
              .clamp(0.0, double.infinity);
          final geom = UnoStage.computeGeometry(Size(safeW, safeH));
          final globalRect = geom.rect.shift(
            Offset(safePadding.left, safePadding.top),
          );
          return ClipPath(
            clipper: _InverseRectClipper(globalRect),
            child: const ColoredBox(color: Color.fromARGB(77, 0, 0, 0)),
          );
        },
      ),
    );
  }
}

class _InverseRectClipper extends CustomClipper<Path> {
  const _InverseRectClipper(this.hole);
  final Rect hole;

  @override
  Path getClip(Size size) {
    return Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size)
      ..addRect(hole);
  }

  @override
  bool shouldReclip(covariant _InverseRectClipper oldClipper) =>
      oldClipper.hole != hole;
}
