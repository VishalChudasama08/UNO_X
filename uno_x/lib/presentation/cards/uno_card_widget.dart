import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../engine/uno_x_engine.dart';
import '../theme/uno_x_theme.dart';
import 'card_symbols.dart';

/// Dynamic vector UNO card renderer driven directly by [UnoCard] data.
///
/// Renders glossy white-framed cards with rotated inner diamond centerpieces,
/// crisp corner indices, and dark diagonal-striped backs with zero raster sprites.
class UnoCardWidget extends StatelessWidget {
  const UnoCardWidget({
    super.key,
    required this.card,
    this.width = 68,
    this.height = 100,
    this.faceUp = true,
    this.isSelected = false,
    this.isPlayable = true,
    this.dimWhenUnplayable = false,
  });

  const UnoCardWidget.back({super.key, this.width = 68, this.height = 100})
    : card = null,
      faceUp = false,
      isSelected = false,
      isPlayable = true,
      dimWhenUnplayable = false;

  final UnoCard? card;
  final double width;
  final double height;
  final bool faceUp;
  final bool isSelected;
  final bool isPlayable;
  final bool dimWhenUnplayable;

  String get _cornerText {
    final c = card!;
    return switch (c.type) {
      CardType.number => '${c.number}',
      CardType.skip => '⊘',
      CardType.reverse => '⇄',
      CardType.drawTwo => '+2',
      CardType.wild => 'W',
      CardType.wildDrawFour => '+4',
      CardType.skipEveryone => 'ALL',
    };
  }

  @override
  Widget build(BuildContext context) {
    if (!faceUp || card == null) {
      return Semantics(
        label: 'Card back',
        child: ExcludeSemantics(child: _buildBack()),
      );
    }

    final c = card!;
    final isWild = c.type.isWild;
    final primaryColor = isWild
        ? UnoXTheme.cardWildSurface
        : UnoXTheme.suitColor(c.colour!);
    final darkColor = isWild
        ? UnoXTheme.cardWildEdge
        : UnoXTheme.suitDarkColor(c.colour!);
    final symbolColor = isWild
        ? Colors.white
        : UnoXTheme.suitDarkColor(c.colour!);

    final cornerFontSize = (width * 0.19).clamp(9.0, 16.0);
    final symbolSize = (width * 0.56).clamp(24.0, 48.0);
    final radius = width * 0.13;
    final frameThickness = (width * 0.058).clamp(2.2, 4.2);

    return Semantics(
      label: c.label,
      selected: isSelected,
      child: ExcludeSemantics(
        child: Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            color: Colors.white,
            border: Border.all(
              color: isSelected
                  ? UnoXTheme.accentGold
                  : isPlayable
                  ? Colors.white
                  : Colors.white.withValues(alpha: 0.72),
              width: isSelected ? 2.4 : 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: isSelected
                    ? UnoXTheme.accentGold.withValues(alpha: 0.55)
                    : Colors.black.withValues(alpha: 0.44),
                blurRadius: isSelected ? 12 : 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          padding: EdgeInsets.all(frameThickness),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(radius - frameThickness * 0.7),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Suit gradient fill + upper glossy sheen + tilted diamond emblem
                CustomPaint(
                  painter: _CardFacePainter(
                    topColor: primaryColor,
                    bottomColor: darkColor,
                    isWild: isWild,
                    showLightDiamond: !isWild,
                  ),
                ),

                // Top-left corner index
                Positioned(
                  left: width * 0.065,
                  top: height * 0.035,
                  child: _CornerIndex(
                    text: _cornerText,
                    fontSize: cornerFontSize,
                  ),
                ),

                // Upside-down bottom-right corner index
                Positioned(
                  right: width * 0.065,
                  bottom: height * 0.035,
                  child: Transform.rotate(
                    angle: math.pi,
                    child: _CornerIndex(
                      text: _cornerText,
                      fontSize: cornerFontSize,
                    ),
                  ),
                ),

                // Center bold glyph/emblem
                Center(
                  child: UnoCardCenterSymbol(
                    card: c,
                    size: symbolSize,
                    foregroundColor: symbolColor,
                  ),
                ),

                // Subtle dim only for non-selected unplayable hand cards
                if (dimWhenUnplayable && !isPlayable)
                  Container(
                    color: Colors.black.withValues(alpha: 0.34),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBack() {
    final radius = width * 0.13;
    final frameThickness = (width * 0.058).clamp(2.2, 4.2);

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.42),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: EdgeInsets.all(frameThickness),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius - frameThickness * 0.7),
        child: CustomPaint(
          painter: const _CardBackPainter(),
          child: width >= 28
              ? Center(
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: width * 0.09,
                      vertical: height * 0.03,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0E1420).withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(width * 0.09),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.85),
                        width: 1.2,
                      ),
                    ),
                    child: Text(
                      'UNO X',
                      style: TextStyle(
                        fontSize: (width * 0.17).clamp(6.5, 13.0),
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.4,
                        color: UnoXTheme.accentGold,
                      ),
                    ),
                  ),
                )
              : null,
        ),
      ),
    );
  }
}

class _CornerIndex extends StatelessWidget {
  const _CornerIndex({required this.text, required this.fontSize});

  final String text;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: FontWeight.w900,
        color: Colors.white,
        height: 1.0,
        letterSpacing: -0.3,
        shadows: const [
          Shadow(color: Colors.black54, offset: Offset(0.8, 1.0), blurRadius: 1.5),
        ],
      ),
    );
  }
}

class _CardFacePainter extends CustomPainter {
  const _CardFacePainter({
    required this.topColor,
    required this.bottomColor,
    required this.isWild,
    required this.showLightDiamond,
  });

  final Color topColor;
  final Color bottomColor;
  final bool isWild;
  final bool showLightDiamond;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final bgPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [topColor, bottomColor],
      ).createShader(rect);
    canvas.drawRect(rect, bgPaint);

    // Glossy upper-left card highlight
    final sheenPath = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height * 0.28)
      ..quadraticBezierTo(
        size.width * 0.5,
        size.height * 0.42,
        0,
        size.height * 0.46,
      )
      ..close();
    canvas.drawPath(
      sheenPath,
      Paint()..color = Colors.white.withValues(alpha: isWild ? 0.09 : 0.16),
    );

    // Candidate A signature centered rotated rounded diamond
    final center = Offset(size.width / 2, size.height / 2);
    final dSize = size.width * 0.66;
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(math.pi / 4);
    final rrect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: dSize, height: dSize),
      Radius.circular(dSize * 0.22),
    );
    if (showLightDiamond) {
      canvas.drawRRect(
        rrect,
        Paint()..color = Colors.white.withValues(alpha: 0.94),
      );
      canvas.drawRRect(
        rrect,
        Paint()
          ..color = bottomColor.withValues(alpha: 0.32)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
    } else {
      canvas.drawRRect(
        rrect,
        Paint()..color = Colors.white.withValues(alpha: 0.11),
      );
      canvas.drawRRect(
        rrect,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.28)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CardFacePainter oldDelegate) =>
      oldDelegate.topColor != topColor ||
      oldDelegate.bottomColor != bottomColor ||
      oldDelegate.showLightDiamond != showLightDiamond;
}

class _CardBackPainter extends CustomPainter {
  const _CardBackPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF1F2736), Color(0xFF0E131C)],
      ).createShader(rect);
    canvas.drawRect(rect, bgPaint);

    // Subtle carbon diagonal weave lines
    final stripePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.05)
      ..strokeWidth = 4.0;
    for (double i = -size.height; i < size.width + size.height; i += 10.0) {
      canvas.drawLine(
        Offset(i, 0),
        Offset(i - size.height * 0.7, size.height),
        stripePaint,
      );
    }

    // 4-colour central rotated diamond emblem
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.34;
    final colors = [
      UnoXTheme.cardRed,
      UnoXTheme.cardBlue,
      UnoXTheme.cardYellow,
      UnoXTheme.cardGreen,
    ];
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(math.pi / 4);
    final half = radius * 0.88;
    final quads = [
      Rect.fromLTRB(-half, -half, 0, 0),
      Rect.fromLTRB(0, -half, half, 0),
      Rect.fromLTRB(0, 0, half, half),
      Rect.fromLTRB(-half, 0, 0, half),
    ];
    for (var i = 0; i < 4; i++) {
      canvas.drawRect(quads[i], Paint()..color = colors[i]);
    }
    canvas.drawRect(
      Rect.fromLTRB(-half, -half, half, half),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
