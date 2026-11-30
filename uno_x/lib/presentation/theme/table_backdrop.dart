import 'package:flutter/material.dart';

import '../settings/app_settings.dart';
import 'uno_x_theme.dart';

/// Native Flutter geometric felt/cobalt table backdrop recreated purely via
/// [CustomPainter] gradients and diamond lattice geometry (zero raster assets).
class TableBackdrop extends StatelessWidget {
  const TableBackdrop({
    super.key,
    required this.tableTheme,
    required this.child,
  });

  final AppTableTheme tableTheme;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bg = UnoXTheme.tableBackground(tableTheme);
    final glow = UnoXTheme.tableCenterGlow(tableTheme);

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: const Alignment(0, -0.08),
          radius: 1.08,
          colors: [glow, bg],
        ),
      ),
      child: CustomPaint(
        painter: _GeometricDiamondLatticePainter(
          patternColor: tableTheme == AppTableTheme.royalCobalt
              ? Colors.white.withValues(alpha: 0.055)
              : Colors.white.withValues(alpha: 0.032),
          ringColor: tableTheme == AppTableTheme.royalCobalt
              ? const Color(0xFF4CA8FF).withValues(alpha: 0.14)
              : Colors.white.withValues(alpha: 0.05),
        ),
        child: child,
      ),
    );
  }
}

class _GeometricDiamondLatticePainter extends CustomPainter {
  const _GeometricDiamondLatticePainter({
    required this.patternColor,
    required this.ringColor,
  });

  final Color patternColor;
  final Color ringColor;

  @override
  void paint(Canvas canvas, Size size) {
    final tilePaint = Paint()
      ..color = patternColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    const spacing = 54.0;
    const half = 17.0;

    for (double y = 0; y <= size.height + spacing; y += spacing) {
      final rowIndex = (y / spacing).round();
      final offsetX = (rowIndex.isOdd ? spacing * 0.5 : 0.0);
      for (double x = -spacing; x <= size.width + spacing; x += spacing) {
        final cx = x + offsetX;
        final path = Path()
          ..moveTo(cx, y - half)
          ..lineTo(cx + half, y)
          ..lineTo(cx, y + half)
          ..lineTo(cx - half, y)
          ..close();
        canvas.drawPath(path, tilePaint);
      }
    }

    // Subtle center arena oval halo framing piles
    final ringPaint = Paint()
      ..color = ringColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    final ovalWidth = (size.width * 0.72).clamp(220.0, 520.0);
    final ovalHeight = (size.height * 0.36).clamp(150.0, 340.0);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width / 2, size.height * 0.45),
        width: ovalWidth,
        height: ovalHeight,
      ),
      ringPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _GeometricDiamondLatticePainter oldDelegate) =>
      oldDelegate.patternColor != patternColor ||
      oldDelegate.ringColor != ringColor;
}
