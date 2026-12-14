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
    this.blinkEnabled = true,
    this.eliminated = false,
    this.showShadow = true,
    this.width = GameConstants.cardWidth,
    this.height = GameConstants.cardHeight,
    this.onTap,
  });

  final CardModel card;
  final bool faceUp;
  final bool highlighted;
  final bool blinkEnabled;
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
  AnimationController? _flipController;
  AnimationController? _blinkController;
  late bool _renderedFaceUp;

  bool _disableAnimations = false;
  int _pulseCyclesRemaining = 0;

  bool get _shouldBlink =>
      widget.highlighted && widget.blinkEnabled && !_disableAnimations;

  @override
  void initState() {
    super.initState();
    _renderedFaceUp = widget.faceUp;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disabled = MediaQuery.disableAnimationsOf(context);
    if (disabled != _disableAnimations) {
      _disableAnimations = disabled;
      _syncHighlightPulse();
    } else if (_shouldBlink && _blinkController == null && _pulseCyclesRemaining == 0) {
      _syncHighlightPulse();
    }
  }

  AnimationController _ensureBlinkController() {
    return _blinkController ??= AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: GameConstants.blinkHalfMs),
      lowerBound: 0.55,
      upperBound: 1.0,
      value: 1.0,
    )..addStatusListener(_onBlinkStatus);
  }

  void _onBlinkStatus(AnimationStatus status) {
    final controller = _blinkController;
    if (controller == null || !_shouldBlink) return;
    if (status == AnimationStatus.dismissed) {
      controller.forward();
    } else if (status == AnimationStatus.completed) {
      if (_pulseCyclesRemaining > 0) {
        _pulseCyclesRemaining--;
        controller.reverse();
      }
      // Stops cleanly at 1.0 (full crisp highlight, zero idle frames).
    }
  }

  void _syncHighlightPulse() {
    if (_shouldBlink) {
      _pulseCyclesRemaining = 0;
      _ensureBlinkController().reverse(from: 1.0);
    } else {
      _pulseCyclesRemaining = 0;
      _disposeBlinkController();
    }
  }

  void _startFlipAnimation({required bool toFaceUp}) {
    if (_disableAnimations) {
      _disposeFlipController();
      _renderedFaceUp = toFaceUp;
      return;
    }
    final controller = _flipController ??= AnimationController(
      vsync: this,
      duration: const Duration(
        milliseconds: GameConstants.cardFlipHalfMs * 2,
      ),
      value: toFaceUp ? 0.0 : 1.0,
    )
      ..addListener(_onFlipTick)
      ..addStatusListener(_onFlipStatus);

    if (toFaceUp) {
      controller.forward();
    } else {
      controller.reverse();
    }
  }

  void _onFlipTick() {
    final controller = _flipController;
    if (controller == null) return;
    final shouldShowFrontFace = controller.value >= 0.5;
    if (shouldShowFrontFace != _renderedFaceUp && mounted) {
      setState(() {
        _renderedFaceUp = shouldShowFrontFace;
      });
    }
  }

  void _onFlipStatus(AnimationStatus status) {
    if ((status == AnimationStatus.completed && widget.faceUp) ||
        (status == AnimationStatus.dismissed && !widget.faceUp)) {
      _disposeFlipController();
      if (mounted) {
        setState(() {
          _renderedFaceUp = widget.faceUp;
        });
      }
    }
  }

  void _disposeFlipController() {
    final controller = _flipController;
    if (controller != null) {
      _flipController = null;
      controller.removeListener(_onFlipTick);
      controller.removeStatusListener(_onFlipStatus);
      controller.dispose();
    }
  }

  void _disposeBlinkController() {
    final controller = _blinkController;
    if (controller != null) {
      _blinkController = null;
      controller.removeStatusListener(_onBlinkStatus);
      controller.dispose();
    }
  }

  @override
  void didUpdateWidget(covariant UnoCardWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.card.id != oldWidget.card.id) {
      _disposeFlipController();
      _renderedFaceUp = widget.faceUp;
    } else if (widget.faceUp != oldWidget.faceUp) {
      _startFlipAnimation(toFaceUp: widget.faceUp);
    }

    final wasHighlightedActive =
        oldWidget.highlighted && oldWidget.blinkEnabled && !_disableAnimations;
    if (_shouldBlink != wasHighlightedActive) {
      _syncHighlightPulse();
    }
  }

  @override
  void dispose() {
    _disposeFlipController();
    _disposeBlinkController();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scaleFactorX = widget.width / GameConstants.cardWidth;
    final shadowOffsetX = GameConstants.cardShadowX * scaleFactorX;
    final shadowOffsetY = GameConstants.cardShadowY * scaleFactorX;

    Widget buildStack(double scaleX) {
      final faceWidget = _renderedFaceUp ? _buildFace() : _buildBack();
      final scaledFace = scaleX == 1.0
          ? SizedBox(
              width: widget.width,
              height: widget.height,
              child: faceWidget,
            )
          : Transform.scale(
              scaleX: scaleX,
              child: SizedBox(
                width: widget.width,
                height: widget.height,
                child: faceWidget,
              ),
            );

      Widget? shadowWidget;
      if (widget.showShadow) {
        final shadowImg = Image.asset(
          'assets/cards/theme_shadow.png',
          width: widget.width,
          height: widget.height,
          fit: BoxFit.fill,
          gaplessPlayback: true,
        );
        shadowWidget = Transform.translate(
          offset: Offset(shadowOffsetX, shadowOffsetY),
          child: scaleX == 1.0
              ? shadowImg
              : Transform.scale(scaleX: scaleX, child: shadowImg),
        );
      }

      return Stack(
        clipBehavior: Clip.none,
        children: [
          if (shadowWidget != null) shadowWidget,
          scaledFace,
          if (widget.highlighted)
            Image.asset(
              'assets/cards/theme_highlight.png',
              width: widget.width,
              height: widget.height,
              fit: BoxFit.fill,
              gaplessPlayback: true,
              opacity: _blinkController,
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
    }

    final flipController = _flipController;
    Widget cardVisual = flipController == null
        ? buildStack(1.0)
        : AnimatedBuilder(
            animation: flipController,
            builder: (context, _) {
              // Mirrors TweenMax `scaleX: 1 -> 0 -> 1` flip in `flipCard()` (`game.js:2069`).
              final t = flipController.value;
              final scaleX =
                  math.max(0.001, t <= 0.5 ? 1.0 - t * 2 : (t - 0.5) * 2);
              return buildStack(scaleX);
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
