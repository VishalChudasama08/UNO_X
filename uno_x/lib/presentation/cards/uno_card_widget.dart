import 'package:flutter/material.dart';

import '../../engine/uno_x_engine.dart';
import '../theme/uno_x_theme.dart';
import 'card_symbols.dart';

/// Reusable UNO X playing card widget driven directly by [UnoCard].
///
/// Supports face-up cards, face-down card backs, selection/playability styling,
/// and semantic accessibility descriptions.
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
      CardType.skip => 'SKP',
      CardType.reverse => 'REV',
      CardType.drawTwo => '+2',
      CardType.wild => 'W',
      CardType.wildDrawFour => '+4',
      CardType.skipEveryone => 'ALL',
    };
  }

  String get _semanticDescription {
    if (!faceUp || card == null) return 'Face-down card';
    final c = card!;
    final prefix = c.colour != null ? '${UnoXTheme.suitLabel(c.colour!)} ' : '';
    final name = switch (c.type) {
      CardType.number => '${c.number}',
      CardType.skip => 'Skip',
      CardType.reverse => 'Reverse',
      CardType.drawTwo => 'Draw Two',
      CardType.wild => 'Wild',
      CardType.wildDrawFour => 'Wild Draw Four',
      CardType.skipEveryone => 'Skip Everyone',
    };
    return '$prefix$name card';
  }

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(width * 0.16);
    final borderWidth = (width * 0.055).clamp(2.0, 4.0);

    return Semantics(
      label: _semanticDescription,
      selected: isSelected,
      child: RepaintBoundary(
        child: SizedBox(
          width: width,
          height: height,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: borderRadius,
              boxShadow: [
                BoxShadow(
                  color: isSelected
                      ? UnoXTheme.accentGold.withValues(alpha: 0.45)
                      : Colors.black.withValues(alpha: 0.45),
                  blurRadius: isSelected ? 12 : 6,
                  offset: Offset(0, isSelected ? 6 : 3),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: borderRadius,
              child: faceUp && card != null
                  ? _buildFaceUp(borderRadius, borderWidth)
                  : _buildBack(borderRadius, borderWidth),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFaceUp(BorderRadius borderRadius, double borderWidth) {
    final c = card!;
    final isWild = c.type.isWild;
    final topColor = isWild
        ? UnoXTheme.wildBlack
        : UnoXTheme.suitColor(c.colour!);
    final bottomColor = isWild
        ? UnoXTheme.wildCharcoal
        : UnoXTheme.suitDarkColor(c.colour!);

    final shouldDim = dimWhenUnplayable && !isPlayable;

    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [topColor, bottomColor],
            ),
            border: Border.all(
              color: isSelected ? UnoXTheme.accentGold : Colors.white,
              width: isSelected ? borderWidth + 1.0 : borderWidth,
            ),
            borderRadius: borderRadius,
          ),
        ),
        // Subtle 2.5D tilted inner oval highlight
        Center(
          child: Transform.rotate(
            angle: -0.25,
            child: Container(
              width: width * 0.72,
              height: height * 0.54,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.all(
                  Radius.elliptical(width * 0.4, height * 0.3),
                ),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.28),
                  width: 1.5,
                ),
                color: Colors.white.withValues(alpha: 0.06),
              ),
            ),
          ),
        ),
        // Top-left corner badge
        Positioned(
          top: borderWidth + 3,
          left: borderWidth + 4,
          child: Text(
            _cornerText,
            style: TextStyle(
              color: Colors.white,
              fontSize: (width * 0.19).clamp(9.0, 16.0),
              fontWeight: FontWeight.w900,
              height: 1.0,
              shadows: const [
                Shadow(
                  color: Color(0xCC000000),
                  offset: Offset(0.8, 1.2),
                  blurRadius: 2.5,
                ),
              ],
            ),
          ),
        ),
        // Bottom-right corner badge
        Positioned(
          bottom: borderWidth + 3,
          right: borderWidth + 4,
          child: Transform.rotate(
            angle: 3.14159,
            child: Text(
              _cornerText,
              style: TextStyle(
                color: Colors.white,
                fontSize: (width * 0.19).clamp(9.0, 16.0),
                fontWeight: FontWeight.w900,
                height: 1.0,
                shadows: const [
                  Shadow(color: Colors.black54, offset: Offset(0.5, 1)),
                ],
              ),
            ),
          ),
        ),
        // Central symbol
        Center(
          child: UnoCardCenterSymbol(card: c, size: width * 0.56),
        ),
        if (shouldDim) ColoredBox(color: Colors.black.withValues(alpha: 0.38)),
      ],
    );
  }

  Widget _buildBack(BorderRadius borderRadius, double borderWidth) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1E2430), Color(0xFF0E121A)],
        ),
        border: Border.all(color: Colors.white, width: borderWidth),
        borderRadius: borderRadius,
      ),
      child: Center(
        child: Transform.rotate(
          angle: -0.25,
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: width * 0.10,
              vertical: height * 0.05,
            ),
            decoration: BoxDecoration(
              color: UnoXTheme.cardRedDark,
              borderRadius: BorderRadius.circular(width * 0.2),
              border: Border.all(color: UnoXTheme.accentGold, width: 1.5),
            ),
            child: Text(
              'UNO X',
              style: TextStyle(
                color: UnoXTheme.accentGold,
                fontSize: (width * 0.18).clamp(8.0, 15.0),
                fontWeight: FontWeight.w900,
                letterSpacing: 0.6,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
