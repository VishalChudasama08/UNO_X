import 'package:flutter/material.dart';

import '../../engine/uno_x_engine.dart';
import '../cards/uno_card_widget.dart';
import '../theme/uno_x_theme.dart';

/// Centre table area rendering:
/// - Draw pile (tappable only when engine allows drawing)
/// - Discard pile (ONLY top card and immediately previous card underneath)
/// - Active colour indicator (explicit even when top card is Wild)
/// - Turn direction & pending +2/+4 badges
class CenterTablePiles extends StatelessWidget {
  const CenterTablePiles({
    super.key,
    required this.snapshot,
    required this.canDraw,
    required this.animationsEnabled,
    required this.onDrawTap,
    this.cardWidth = 66,
    this.cardHeight = 96,
  });

  final PlayerPerspectiveSnapshot snapshot;
  final bool canDraw;
  final bool animationsEnabled;
  final VoidCallback onDrawTap;
  final double cardWidth;
  final double cardHeight;

  @override
  Widget build(BuildContext context) {
    final activeColour = snapshot.activeColour;
    final activeUiColor = UnoXTheme.suitColor(activeColour);
    final animDuration = animationsEnabled
        ? const Duration(milliseconds: 220)
        : Duration.zero;

    return RepaintBoundary(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.center,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Draw pile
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
                    onTap: canDraw ? onDrawTap : null,
                    child: AnimatedContainer(
                      duration: animDuration,
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(cardWidth * 0.18),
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
                                alpha: 0.30,
                              ),
                              blurRadius: 12,
                            ),
                        ],
                      ),
                      child: Opacity(
                        opacity: canDraw ? 1.0 : 0.72,
                        child: ExcludeSemantics(
                          child: UnoCardWidget.back(
                            width: cardWidth,
                            height: cardHeight,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  canDraw
                      ? 'DRAW (${snapshot.drawPileCount})'
                      : 'DECK ${snapshot.drawPileCount}',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                    color: canDraw
                        ? UnoXTheme.accentGold
                        : UnoXTheme.textSecondary,
                  ),
                ),
              ],
            ),

            const SizedBox(width: 20),

            // Active colour & direction centre status column
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Semantics(
                  label: 'Active colour: ${UnoXTheme.suitLabel(activeColour)}',
                  child: ExcludeSemantics(
                    child: Container(
                      key: const ValueKey('active_colour_indicator'),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF121822),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: activeUiColor, width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: activeUiColor.withValues(alpha: 0.35),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: activeUiColor,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white,
                                width: 1.2,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            UnoXTheme.suitLabel(activeColour).toUpperCase(),
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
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
                          color: Colors.white.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              snapshot.direction == TurnDirection.clockwise
                                  ? Icons.rotate_right_rounded
                                  : Icons.rotate_left_rounded,
                              size: 16,
                              color: UnoXTheme.textPrimary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              snapshot.direction == TurnDirection.clockwise
                                  ? 'CW'
                                  : 'CCW',
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: UnoXTheme.textSecondary,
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
                      border: Border.all(color: Colors.white, width: 1.2),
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

            const SizedBox(width: 20),

            // Discard pile: ONLY previous discard (rotated under) and top discard!
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: cardWidth + 16,
                  height: cardHeight + 8,
                  child: Stack(
                    alignment: Alignment.center,
                    clipBehavior: Clip.none,
                    children: [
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
                          return FadeTransition(
                            opacity: anim,
                            child: ScaleTransition(
                              scale: Tween<double>(
                                begin: 0.90,
                                end: 1.0,
                              ).animate(anim),
                              child: child,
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
