import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../engine/uno_x_engine.dart';
import '../theme/uno_x_theme.dart';

/// Renders crisp vector/CustomPainter central symbols for UNO X cards so symbols
/// stay sharp at every size and remain recognizable without relying on colour alone.
class UnoCardCenterSymbol extends StatelessWidget {
  const UnoCardCenterSymbol({
    super.key,
    required this.card,
    required this.size,
    this.foregroundColor = Colors.white,
  });

  final UnoCard card;
  final double size;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    return switch (card.type) {
      CardType.number => _NumberSymbol(
        number: card.number!,
        size: size,
        color: foregroundColor,
      ),
      CardType.skip => CustomPaint(
        size: Size.square(size),
        painter: _SkipPainter(color: foregroundColor),
      ),
      CardType.reverse => CustomPaint(
        size: Size.square(size),
        painter: _ReversePainter(color: foregroundColor),
      ),
      CardType.skipEveryone => CustomPaint(
        size: Size.square(size),
        painter: _SkipEveryonePainter(color: foregroundColor),
      ),
      CardType.drawTwo => _DrawTwoSymbol(
        size: size,
        cardColor: foregroundColor,
      ),
      CardType.wild => CustomPaint(
        size: Size.square(size),
        painter: _WildQuadPainter(),
      ),
      CardType.wildDrawFour => _WildDrawFourSymbol(size: size),
    };
  }
}

class _NumberSymbol extends StatelessWidget {
  const _NumberSymbol({
    required this.number,
    required this.size,
    required this.color,
  });

  final int number;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final underline = number == 6 || number == 9;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$number',
          style: TextStyle(
            fontSize: size * 0.86,
            fontWeight: FontWeight.w900,
            color: color,
            height: 0.94,
            shadows: const [
              Shadow(
                color: Color(0x55000000),
                offset: Offset(1.0, 1.8),
                blurRadius: 2.5,
              ),
            ],
          ),
        ),
        if (underline)
          Container(
            width: size * 0.42,
            height: math.max(2.0, size * 0.08),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
      ],
    );
  }
}

class _SkipPainter extends CustomPainter {
  const _SkipPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.35;
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(3.0, size.width * 0.125)
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, stroke);
    final offset = radius * 0.7;
    canvas.drawLine(
      Offset(center.dx - offset, center.dy + offset),
      Offset(center.dx + offset, center.dy - offset),
      stroke,
    );
  }

  @override
  bool shouldRepaint(covariant _SkipPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Classic two-arrow Reverse symbol.
class _ReversePainter extends CustomPainter {
  const _ReversePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(2.6, size.width * 0.105)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final w = size.width;
    final h = size.height;

    final topY = h * 0.34;
    canvas.drawLine(Offset(w * 0.22, topY), Offset(w * 0.72, topY), paint);
    final topHead = Path()
      ..moveTo(w * 0.84, topY)
      ..lineTo(w * 0.62, topY - h * 0.14)
      ..lineTo(w * 0.62, topY + h * 0.14)
      ..close();
    canvas.drawPath(topHead, fill);

    final botY = h * 0.66;
    canvas.drawLine(Offset(w * 0.78, botY), Offset(w * 0.28, botY), paint);
    final botHead = Path()
      ..moveTo(w * 0.16, botY)
      ..lineTo(w * 0.38, botY - h * 0.14)
      ..lineTo(w * 0.38, botY + h * 0.14)
      ..close();
    canvas.drawPath(botHead, fill);
  }

  @override
  bool shouldRepaint(covariant _ReversePainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Custom UNO-X Skip Everyone symbol: circular loop with ONE bold arrow head.
class _SkipEveryonePainter extends CustomPainter {
  const _SkipEveryonePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.33;
    final strokeWidth = math.max(3.0, size.width * 0.115);

    final arcPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    const startAngle = -math.pi * 0.35;
    const sweepAngle = math.pi * 1.55;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      arcPaint,
    );

    final tipAngle = startAngle + sweepAngle;
    final tip = Offset(
      center.dx + radius * math.cos(tipAngle),
      center.dy + radius * math.sin(tipAngle),
    );
    final tangentAngle = tipAngle + math.pi / 2;
    final headLen = size.width * 0.22;

    final p1 = Offset(
      tip.dx + headLen * 0.6 * math.cos(tangentAngle),
      tip.dy + headLen * 0.6 * math.sin(tangentAngle),
    );
    final p2 = Offset(
      tip.dx - headLen * 0.85 * math.cos(tangentAngle - 0.65),
      tip.dy - headLen * 0.85 * math.sin(tangentAngle - 0.65),
    );
    final p3 = Offset(
      tip.dx - headLen * 0.85 * math.cos(tangentAngle + 0.65),
      tip.dy - headLen * 0.85 * math.sin(tangentAngle + 0.65),
    );

    final headPath = Path()
      ..moveTo(p1.dx, p1.dy)
      ..lineTo(p2.dx, p2.dy)
      ..lineTo(p3.dx, p3.dy)
      ..close();
    canvas.drawPath(headPath, Paint()..color = color);
    canvas.drawCircle(center, size.width * 0.09, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _SkipEveryonePainter oldDelegate) =>
      oldDelegate.color != color;
}

class _DrawTwoSymbol extends StatelessWidget {
  const _DrawTwoSymbol({required this.size, required this.cardColor});

  final double size;
  final Color cardColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Transform.translate(
            offset: Offset(-size * 0.11, -size * 0.08),
            child: _miniCard(cardColor.withValues(alpha: 0.88)),
          ),
          Transform.translate(
            offset: Offset(size * 0.11, size * 0.08),
            child: _miniCard(cardColor),
          ),
        ],
      ),
    );
  }

  Widget _miniCard(Color color) {
    return Container(
      width: size * 0.42,
      height: size * 0.58,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: Colors.white, width: 1.4),
        boxShadow: const [
          BoxShadow(color: Colors.black38, blurRadius: 2.5, offset: Offset(1, 1)),
        ],
      ),
    );
  }
}

class _WildQuadPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(
      size.width * 0.08,
      size.height * 0.08,
      size.width * 0.84,
      size.height * 0.84,
    );
    final colors = [
      UnoXTheme.cardRed,
      UnoXTheme.cardBlue,
      UnoXTheme.cardYellow,
      UnoXTheme.cardGreen,
    ];
    for (var i = 0; i < 4; i++) {
      final paint = Paint()..color = colors[i];
      canvas.drawArc(
        rect,
        -math.pi / 2 + i * (math.pi / 2),
        math.pi / 2,
        true,
        paint,
      );
    }
    canvas.drawOval(
      rect,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.8, size.width * 0.06),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _WildDrawFourSymbol extends StatelessWidget {
  const _WildDrawFourSymbol({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    final w = size * 0.34;
    final h = size * 0.48;
    Widget mini(Color c, double dx, double dy) => Transform.translate(
      offset: Offset(dx, dy),
      child: Container(
        width: w,
        height: h,
        decoration: BoxDecoration(
          color: c,
          borderRadius: BorderRadius.circular(3.5),
          border: Border.all(color: Colors.white, width: 1.4),
          boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 2)],
        ),
      ),
    );

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          mini(UnoXTheme.cardRed, -size * 0.18, -size * 0.12),
          mini(UnoXTheme.cardBlue, size * 0.02, -size * 0.16),
          mini(UnoXTheme.cardYellow, -size * 0.02, size * 0.10),
          mini(UnoXTheme.cardGreen, size * 0.18, size * 0.04),
        ],
      ),
    );
  }
}
