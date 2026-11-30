import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../engine/uno_x_engine.dart';
import '../cards/uno_card_widget.dart';
import '../theme/uno_x_theme.dart';

/// Centre table area rendering:
/// - Stacked Draw pile with pulse halo when draw is required
/// - Discard pile with animated card-landing snap + expanding colour ripple ring
/// - Candidate A 4-quadrant Active Colour Wheel + Turn Direction indicator
/// - UNO-X pending +2 stack badge
class CenterTablePiles extends StatefulWidget {
  const CenterTablePiles({
    super.key,
    required this.snapshot,
    required this.canDraw,
    required this.animationsEnabled,
    required this.onDrawTap,
    this.onBlockedDrawTap,
    this.cardWidth = 68,
    this.cardHeight = 100,
  });

  final PlayerPerspectiveSnapshot snapshot;
  final bool canDraw;
  final bool animationsEnabled;
  final VoidCallback onDrawTap;
  final VoidCallback? onBlockedDrawTap;
  final double cardWidth;
  final double cardHeight;

  @override
  State<CenterTablePiles> createState() => _CenterTablePilesState();
}

class _CenterTablePilesState extends State<CenterTablePiles>
    with TickerProviderStateMixin {
  late final AnimationController _rippleController;
  late final AnimationController _drawPulseController;

  @override
  void initState() {
    super.initState();
    _rippleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _drawPulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    if (widget.canDraw && widget.animationsEnabled) {
      _drawPulseController.forward(from: 0.0);
    }
  }

  @override
  void didUpdateWidget(covariant CenterTablePiles oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.snapshot.topDiscard.id != oldWidget.snapshot.topDiscard.id &&
        widget.animationsEnabled) {
      _rippleController.forward(from: 0.0);
    }

    if (widget.canDraw && !oldWidget.canDraw && widget.animationsEnabled) {
      _drawPulseController.forward(from: 0.0);
    } else if (!widget.canDraw && _drawPulseController.isAnimating) {
      _drawPulseController.stop();
      _drawPulseController.value = 0.0;
    }
  }

  @override
  void dispose() {
    _rippleController.dispose();
    _drawPulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final snapshot = widget.snapshot;
    final canDraw = widget.canDraw;
    final animationsEnabled = widget.animationsEnabled;
    final cardWidth = widget.cardWidth;
    final cardHeight = widget.cardHeight;

    final activeColour = snapshot.activeColour;
    final activeUiColor = UnoXTheme.suitColor(activeColour);
    final animDuration = animationsEnabled
        ? const Duration(milliseconds: 260)
        : Duration.zero;

    return RepaintBoundary(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.center,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Draw pile with subtle card-stack depth + animated draw cue
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Semantics(
                  button: true,
                  enabled: canDraw,
                  label: canDraw
                      ? 'Draw pile, ${snapshot.drawPileCount} cards, tap to draw'
                      : 'Draw pile, ${snapshot.drawPileCount} cards',
                  child: GestureDetector(
                    key: const ValueKey('draw_pile_button'),
                    onTap: canDraw ? widget.onDrawTap : widget.onBlockedDrawTap,
                    child: AnimatedBuilder(
                      animation: _drawPulseController,
                      builder: (context, child) {
                        final pulse = canDraw && animationsEnabled
                            ? math.sin(_drawPulseController.value * math.pi * 2).abs()
                            : 0.0;
                        return Transform.scale(
                          scale: 1.0 + pulse * 0.04,
                          child: Container(
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(
                                cardWidth * 0.18,
                              ),
                              border: Border.all(
                                color: canDraw
                                    ? UnoXTheme.accentGold
                                    : Colors.transparent,
                                width: 2.2,
                              ),
                              boxShadow: [
                                if (canDraw)
                                  BoxShadow(
                                    color: UnoXTheme.accentGold.withValues(
                                      alpha: 0.25 + pulse * 0.28,
                                    ),
                                    blurRadius: 12 + pulse * 8,
                                  ),
                              ],
                            ),
                            child: child,
                          ),
                        );
                      },
                      child: Opacity(
                        opacity: canDraw ? 1.0 : 0.82,
                        child: ExcludeSemantics(
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              if (snapshot.drawPileCount > 2)
                                Transform.translate(
                                  offset: const Offset(-3, 3),
                                  child: UnoCardWidget.back(
                                    width: cardWidth,
                                    height: cardHeight,
                                  ),
                                ),
                              UnoCardWidget.back(
                                width: cardWidth,
                                height: cardHeight,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  canDraw
                      ? 'TAP TO DRAW (${snapshot.drawPileCount})'
                      : 'DECK ${snapshot.drawPileCount}',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.4,
                    color: canDraw
                        ? UnoXTheme.accentGold
                        : UnoXTheme.textSecondary,
                  ),
                ),
              ],
            ),

            const SizedBox(width: 14),

            // Candidate A 4-quadrant Active Colour Wheel & Turn Direction
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Semantics(
                  label: 'Active colour: ${UnoXTheme.suitLabel(activeColour)}',
                  child: ExcludeSemantics(
                    child: AnimatedContainer(
                      duration: animDuration,
                      key: const ValueKey('active_colour_indicator'),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0A1B36).withValues(alpha: 0.92),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: activeUiColor, width: 2.0),
                        boxShadow: [
                          BoxShadow(
                            color: activeUiColor.withValues(alpha: 0.36),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CustomPaint(
                            size: const Size.square(18),
                            painter: _ActiveColourRingPainter(
                              activeColour: activeColour,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            UnoXTheme.suitLabel(activeColour).toUpperCase(),
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Semantics(
                  label: snapshot.direction == TurnDirection.clockwise
                      ? 'Turn direction: Clockwise'
                      : 'Turn direction: Counter-Clockwise',
                  child: ExcludeSemantics(
                    child: AnimatedRotation(
                      duration: animDuration,
                      turns: snapshot.direction == TurnDirection.clockwise
                          ? 0.0
                          : 0.5,
                      child: Container(
                        key: const ValueKey('turn_direction_indicator'),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.white24),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              snapshot.direction == TurnDirection.clockwise
                                  ? Icons.rotate_right_rounded
                                  : Icons.rotate_left_rounded,
                              size: 16,
                              color: UnoXTheme.accentGold,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              snapshot.direction == TurnDirection.clockwise
                                  ? 'CW'
                                  : 'CCW',
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                if (snapshot.pendingPlusTwoPenalty > 0) ...[
                  const SizedBox(height: 8),
                  Container(
                    key: const ValueKey('pending_plus_two_badge'),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: UnoXTheme.cardRed,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.white, width: 1.4),
                    ),
                    child: Text(
                      '+${snapshot.pendingPlusTwoPenalty} STACK',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ],
            ),

            const SizedBox(width: 14),

            // Discard pile: ONLY previous discard + top discard with slide+scale snap & ripple
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: cardWidth + 18,
                  height: cardHeight + 10,
                  child: Stack(
                    alignment: Alignment.center,
                    clipBehavior: Clip.none,
                    children: [
                      if (animationsEnabled)
                        AnimatedBuilder(
                          animation: _rippleController,
                          builder: (context, _) {
                            final v = _rippleController.value;
                            if (v <= 0.0 || v >= 1.0) {
                              return const SizedBox.shrink();
                            }
                            return Container(
                              width: cardWidth + 24 * v,
                              height: cardHeight + 24 * v,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(
                                  cardWidth * 0.16,
                                ),
                                border: Border.all(
                                  color: activeUiColor.withValues(
                                    alpha: (1.0 - v) * 0.85,
                                  ),
                                  width: 3.0 * (1.0 - v * 0.5),
                                ),
                              ),
                            );
                          },
                        ),
                      if (snapshot.previousDiscard != null)
                        Transform.translate(
                          offset: const Offset(-7, 2),
                          child: Transform.rotate(
                            angle: -0.14,
                            child: Opacity(
                              opacity: 0.85,
                              child: UnoCardWidget(
                                key: ValueKey(
                                  'prev_discard_${snapshot.previousDiscard!.id}',
                                ),
                                card: snapshot.previousDiscard,
                                width: cardWidth,
                                height: cardHeight,
                              ),
                            ),
                          ),
                        ),
                      AnimatedSwitcher(
                        duration: animDuration,
                        transitionBuilder: (child, anim) {
                          final slide = Tween<Offset>(
                            begin: const Offset(0, 0.22),
                            end: Offset.zero,
                          ).animate(
                            CurvedAnimation(
                              parent: anim,
                              curve: Curves.easeOutCubic,
                            ),
                          );
                          final scale = Tween<double>(
                            begin: 0.84,
                            end: 1.0,
                          ).animate(
                            CurvedAnimation(
                              parent: anim,
                              curve: Curves.easeOutBack,
                            ),
                          );
                          return FadeTransition(
                            opacity: anim,
                            child: SlideTransition(
                              position: slide,
                              child: ScaleTransition(scale: scale, child: child),
                            ),
                          );
                        },
                        child: UnoCardWidget(
                          key: ValueKey(
                            'top_discard_${snapshot.topDiscard.id}',
                          ),
                          card: snapshot.topDiscard,
                          width: cardWidth,
                          height: cardHeight,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'DISCARD',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                    color: UnoXTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ActiveColourRingPainter extends CustomPainter {
  const _ActiveColourRingPainter({required this.activeColour});

  final CardColour activeColour;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.44;
    final rect = Rect.fromCircle(center: center, radius: radius);

    const order = [
      CardColour.red,
      CardColour.blue,
      CardColour.yellow,
      CardColour.green,
    ];
    for (var i = 0; i < 4; i++) {
      final colour = order[i];
      final isActive = colour == activeColour;
      final paint = Paint()
        ..color = isActive
            ? UnoXTheme.suitColor(colour)
            : UnoXTheme.suitColor(colour).withValues(alpha: 0.25)
        ..style = PaintingStyle.fill;
      canvas.drawArc(
        rect,
        -math.pi / 2 + i * (math.pi / 2),
        math.pi / 2,
        true,
        paint,
      );
    }
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
  }

  @override
  bool shouldRepaint(covariant _ActiveColourRingPainter oldDelegate) =>
      oldDelegate.activeColour != activeColour;
}
