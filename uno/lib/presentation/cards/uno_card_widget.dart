import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/constants/game_constants.dart';
import '../../engine/models/card_model.dart';

/// Faithful native recreation of `createCard()`, `flipCard()`, and `highlightCard()` from `uno_vertical`.
class UnoCardWidget extends StatefulWidget {
  const UnoCardWidget({
    super.key,
    required this.card,
    this.faceUp = false,
    this.highlighted = false,
    this.eliminated = false,
    this.showShadow = true,
    this.width = GameConstants.cardWidth,
    this.height = GameConstants.cardHeight,
    this.onTap,
  });

  final CardModel card;
  final bool faceUp;
  final bool highlighted;
  final bool eliminated;
  final bool showShadow;
  final double width;
  final double height;
  final VoidCallback? onTap;

  @override
  State<UnoCardWidget> createState() => _UnoCardWidgetState();
}

class _UnoCardWidgetState extends State<UnoCardWidget>
    with TickerProviderStateMixin {
  late final AnimationController _flipController;
  late final AnimationController _blinkController;
  late bool _renderedFaceUp;

  @override
  void initState() {
    super.initState();
    _renderedFaceUp = widget.faceUp;
    _flipController = AnimationController(
      vsync: this,
      duration: const Duration(
        milliseconds: GameConstants.cardFlipHalfMs * 2,
      ),
      value: widget.faceUp ? 1.0 : 0.0,
    )..addListener(_onFlipTick);

    _blinkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: GameConstants.blinkHalfMs),
      lowerBound: 0.5,
      upperBound: 1.0,
    );
    if (widget.highlighted) {
      _blinkController.repeat(reverse: true);
    }
  }

  void _onFlipTick() {
    final shouldShowFrontFace = _flipController.value >= 0.5;
    if (shouldShowFrontFace != _renderedFaceUp && mounted) {
      setState(() {
        _renderedFaceUp = shouldShowFrontFace;
      });
    }
  }

  @override
  void didUpdateWidget(covariant UnoCardWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.card.id != oldWidget.card.id) {
      _renderedFaceUp = widget.faceUp;
      _flipController.value = widget.faceUp ? 1.0 : 0.0;
    } else if (widget.faceUp != oldWidget.faceUp) {
      if (widget.faceUp) {
        _flipController.forward();
      } else {
        _flipController.reverse();
      }
    }

    if (widget.highlighted != oldWidget.highlighted) {
      if (widget.highlighted) {
        _blinkController.repeat(reverse: true);
      } else {
        _blinkController.stop();
      }
    }
  }

  @override
  void dispose() {
    _flipController.removeListener(_onFlipTick);
    _flipController.dispose();
    _blinkController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scaleFactorX = widget.width / GameConstants.cardWidth;
    final shadowOffsetX = GameConstants.cardShadowX * scaleFactorX;
    final shadowOffsetY = GameConstants.cardShadowY * scaleFactorX;

    Widget cardVisual = AnimatedBuilder(
      animation: _flipController,
      builder: (context, _) {
        // Mirrors TweenMax `scaleX: 1 -> 0 -> 1` flip in `flipCard()` (`game.js:2069`).
        final t = _flipController.value;
        final scaleX = math.max(0.001, (t <= 0.5 ? 1.0 - t * 2 : (t - 0.5) * 2));

        return Stack(
          clipBehavior: Clip.none,
          children: [
            if (widget.showShadow)
              Transform.translate(
                offset: Offset(shadowOffsetX, shadowOffsetY),
                child: Transform.scale(
                  scaleX: scaleX,
                  child: Image.asset(
                    'assets/cards/theme_shadow.png',
                    width: widget.width,
                    height: widget.height,
                    fit: BoxFit.fill,
                    gaplessPlayback: true,
                  ),
                ),
              ),
            Transform.scale(
              scaleX: scaleX,
              child: SizedBox(
                width: widget.width,
                height: widget.height,
                child: _renderedFaceUp ? _buildFace() : _buildBack(),
              ),
            ),
            if (widget.highlighted)
              FadeTransition(
                opacity: _blinkController,
                child: Image.asset(
                  'assets/cards/theme_highlight.png',
                  width: widget.width,
                  height: widget.height,
                  fit: BoxFit.fill,
                  gaplessPlayback: true,
                ),
              ),
            if (widget.eliminated)
              Image.asset(
                'assets/cards/theme_eliminated.png',
                width: widget.width,
                height: widget.height,
                fit: BoxFit.fill,
                gaplessPlayback: true,
              ),
          ],
        );
      },
    );

    if (widget.onTap != null) {
      cardVisual = GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: cardVisual,
      );
    }

    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: cardVisual,
    );
  }

  Widget _buildBack() {
    return Image.asset(
      widget.card.backAsset,
      width: widget.width,
      height: widget.height,
      fit: BoxFit.fill,
      gaplessPlayback: true,
    );
  }

  Widget _buildFace() {
    final bgAsset = widget.card.colorBackgroundAsset;
    return Stack(
      fit: StackFit.expand,
      children: [
        if (bgAsset != null)
          Image.asset(
            bgAsset,
            width: widget.width,
            height: widget.height,
            fit: BoxFit.fill,
            gaplessPlayback: true,
          ),
        Image.asset(
          widget.card.faceAsset,
          width: widget.width,
          height: widget.height,
          fit: BoxFit.fill,
          gaplessPlayback: true,
        ),
      ],
    );
  }
}
