import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../audio/audio_service.dart';
import '../../core/configuration/game_config.dart';
import '../../core/constants/game_constants.dart';
import '../../core/theme/uno_theme.dart';
import 'settings_hud.dart';

/// Shared responsive stage wrapper.
/// Menu screens use `uno_vertical`'s virtual stage (`768×1024`), while active
/// gameplay fills the entire SafeArea below a compact `UNO KING` header.
class UnoStage extends StatelessWidget {
  const UnoStage({
    super.key,
    required this.audioService,
    required this.child,
    this.inGame = false,
    this.showPopScrim = false,
    this.gameConfig,
    this.hintsEnabled = true,
    this.onToggleHints,
    this.onExitPressed,
    this.onSettingsOpenChanged,
  });

  final AudioService audioService;
  final Widget child;
  final bool inGame;
  final bool showPopScrim;
  final GameConfig? gameConfig;
  final bool hintsEnabled;
  final VoidCallback? onToggleHints;
  final VoidCallback? onExitPressed;
  final ValueChanged<bool>? onSettingsOpenChanged;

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
            RepaintBoundary(
              child: Image.asset(
                'assets/images/background_p.png',
                fit: BoxFit.cover,
                gaplessPlayback: true,
              ),
            ),
            if (showPopScrim && !inGame)
              _OuterPopScrim(safePadding: safePadding),
            SafeArea(
              child: inGame
                  ? Stack(
                      fit: StackFit.expand,
                      clipBehavior: Clip.none,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _GameplayHeader(config: gameConfig),
                            Expanded(child: child),
                          ],
                        ),
                        Positioned(
                          top: 6,
                          right: 10,
                          child: SettingsHud(
                            audioService: audioService,
                            inGame: true,
                            hintsEnabled: hintsEnabled,
                            onToggleHints: onToggleHints,
                            onExitPressed: onExitPressed,
                            onOpenChanged: onSettingsOpenChanged,
                          ),
                        ),
                      ],
                    )
                  : LayoutBuilder(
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
                                inGame: false,
                                hintsEnabled: hintsEnabled,
                                onToggleHints: onToggleHints,
                                onExitPressed: onExitPressed,
                                onOpenChanged: onSettingsOpenChanged,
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

class _GameplayHeader extends StatelessWidget {
  const _GameplayHeader({required this.config});

  final GameConfig? config;

  String _modeDisplay(GameMode mode) => switch (mode) {
        GameMode.classic => 'Classic',
        GameMode.special => 'Special',
        GameMode.unoX => 'UNO X',
      };

  @override
  Widget build(BuildContext context) {
    final cfg = config ?? const GameConfig();
    final infoText =
        '${cfg.playerCount} Players | ${_modeDisplay(cfg.mode)} | ${cfg.goalPoints} PTS';

    return Container(
      height: 56,
      padding: const EdgeInsets.only(left: 12, right: 60),
      decoration: const BoxDecoration(
        color: Color(0x38031A40),
        border: Border(
          bottom: BorderSide(color: Color(0x26FFFFFF), width: 1),
        ),
      ),
      child: Row(
        children: [
          // Small four-color square mark cropped cleanly from assets/images/logo_p.png
          const SizedBox(
            width: 36,
            height: 36,
            child: ClipRect(
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: -43.2,
                    top: -71.2,
                    width: 122.4,
                    height: 163.2,
                    child: Image(
                      image: AssetImage('assets/images/logo_p.png'),
                      fit: BoxFit.fill,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'UNO KING',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: UnoTheme.textStyle(
                    fontSize: 19,
                    color: const Color(0xFFFFD54F),
                    height: 1.05,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  infoText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: UnoTheme.textStyle(
                    fontSize: 12,
                    color: Colors.white70,
                    height: 1.05,
                  ),
                ),
              ],
            ),
          ),
        ],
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
