import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../audio/audio_service.dart';
import '../../core/constants/game_constants.dart';
import 'settings_hud.dart';

/// Shared virtual-stage wrapper reproducing `uno_vertical`'s `background_p.png` + `768×1024` portrait stage.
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

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/images/background_p.png',
              fit: BoxFit.cover,
            ),
            if (showPopScrim)
              _OuterPopScrim(safePadding: MediaQuery.paddingOf(context)),
            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      Center(
                        child: FittedBox(
                          fit: BoxFit.contain,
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
          final fitted = applyBoxFit(
            BoxFit.contain,
            const Size(
              GameConstants.portraitStageW,
              GameConstants.portraitStageH,
            ),
            Size(safeW, safeH),
          ).destination;
          final stageRect = Rect.fromCenter(
            center: Offset(
              safePadding.left + safeW / 2,
              safePadding.top + safeH / 2,
            ),
            width: fitted.width,
            height: fitted.height,
          );
          return ClipPath(
            clipper: _InverseRectClipper(stageRect),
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
