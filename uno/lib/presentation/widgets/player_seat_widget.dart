import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/constants/game_constants.dart';
import '../../core/theme/uno_theme.dart';
import '../../engine/models/player_state.dart';

/// Renders per-seat HUD (`item_player_line`, name/score, UNO call/called, skip/aim/target/eliminated, direction arrow).
class PlayerSeatChrome extends StatefulWidget {
  const PlayerSeatChrome({
    super.key,
    required this.player,
    required this.seatCenter,
    required this.direction,
    required this.isCurrentTurn,
    required this.isReversed,
    required this.hudVisible,
    required this.showCallButton,
    required this.showAimButton,
    required this.showTargetBadge,
    required this.showSkipBadge,
    this.statsPosOverride,
    this.badgePosOverride,
    this.arrowPosOverride,
    this.barLength = 376,
    this.cpuIntelligencePercent,
    this.hintsEnabled = true,
    this.isPaused = false,
    this.showDirectionArrow = true,
    this.onCallUno,
    this.onTapAim,
  });

  final PlayerState player;
  final Offset seatCenter;
  final SeatDirection direction;
  final bool isCurrentTurn;
  final bool isReversed;
  final bool hudVisible;
  final bool showCallButton;
  final bool showAimButton;
  final bool showTargetBadge;
  final bool showSkipBadge;
  final Offset? statsPosOverride;
  final Offset? badgePosOverride;
  final Offset? arrowPosOverride;
  final double barLength;
  final int? cpuIntelligencePercent;
  final bool hintsEnabled;
  final bool isPaused;
  final bool showDirectionArrow;
  final VoidCallback? onCallUno;
  final VoidCallback? onTapAim;

  @override
  State<PlayerSeatChrome> createState() => _PlayerSeatChromeState();
}

class _PlayerSeatChromeState extends State<PlayerSeatChrome>
    with TickerProviderStateMixin {
  late final AnimationController _blinkController;
  late final AnimationController _focusController;
  late final AnimationController _targetController;
  bool _disableAnimations = false;
  int _namePulseCycles = 0;

  bool get _shouldBlinkName =>
      widget.isCurrentTurn && !widget.isPaused && !_disableAnimations;

  @override
  void initState() {
    super.initState();
    _blinkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
      lowerBound: 0.5,
      upperBound: 1.0,
      value: 1.0,
    )..addStatusListener(_onNameBlinkStatus);
    _focusController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _targetController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
      value: widget.showTargetBadge ? 1.0 : 0.0,
    );
  }

  void _onNameBlinkStatus(AnimationStatus status) {
    if (!_shouldBlinkName) return;
    if (status == AnimationStatus.dismissed) {
      _blinkController.forward();
    } else if (status == AnimationStatus.completed && _namePulseCycles > 0) {
      _namePulseCycles--;
      _blinkController.reverse();
    }
  }

  void _triggerNamePulse() {
    if (_shouldBlinkName) {
      _namePulseCycles = 0;
      _blinkController.reverse(from: 1.0);
    } else {
      _namePulseCycles = 0;
      _blinkController
        ..stop()
        ..value = 1.0;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disabled = MediaQuery.disableAnimationsOf(context);
    if (disabled != _disableAnimations) {
      _disableAnimations = disabled;
      _triggerNamePulse();
    } else if (_shouldBlinkName &&
        !_blinkController.isAnimating &&
        _namePulseCycles == 0 &&
        widget.isCurrentTurn) {
      _triggerNamePulse();
    }
  }

  @override
  void didUpdateWidget(covariant PlayerSeatChrome oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isCurrentTurn && !oldWidget.isCurrentTurn && !_disableAnimations) {
      _focusController
        ..reset()
        ..forward();
    }
    final wasBlinking =
        oldWidget.isCurrentTurn && !oldWidget.isPaused && !_disableAnimations;
    if (_shouldBlinkName != wasBlinking) {
      _triggerNamePulse();
    }
    if (widget.showTargetBadge && !oldWidget.showTargetBadge) {
      if (_disableAnimations) {
        _targetController.value = 1.0;
      } else {
        _targetController
          ..reset()
          ..forward();
      }
    }
  }

  @override
  void dispose() {
    _blinkController
      ..removeStatusListener(_onNameBlinkStatus)
      ..dispose();
    _focusController.dispose();
    _targetController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.hudVisible) return const SizedBox.shrink();

    const gapY = GameConstants.cardHeight / 2 + 15; // 90
    const buttonSpace = 20.0;

    final Offset defaultStatsPos;
    final Offset defaultBadgePos;
    final Offset defaultArrowPos;
    final double statsRotationRad;
    final double arrowClockwiseTurns;

    switch (widget.direction) {
      case SeatDirection.bottom:
        defaultStatsPos = widget.seatCenter + const Offset(0, -gapY);
        defaultBadgePos = widget.seatCenter + const Offset(0, -(gapY + buttonSpace));
        defaultArrowPos = widget.seatCenter + const Offset(-126, -140);
        statsRotationRad = 0;
        arrowClockwiseTurns = -0.25; // up-left
      case SeatDirection.top:
        defaultStatsPos = widget.seatCenter + const Offset(0, gapY);
        defaultBadgePos = widget.seatCenter + const Offset(0, gapY + buttonSpace);
        defaultArrowPos = widget.seatCenter + const Offset(126, 140);
        statsRotationRad = 0;
        arrowClockwiseTurns = 0.25; // down-right
      case SeatDirection.left:
        defaultStatsPos = widget.seatCenter + const Offset(gapY, 0);
        defaultBadgePos = widget.seatCenter + const Offset(gapY + buttonSpace, 0);
        defaultArrowPos = widget.seatCenter + const Offset(127, -208);
        statsRotationRad = math.pi / 2;
        arrowClockwiseTurns = 0.0; // up-right (native asset direction)
      case SeatDirection.right:
        defaultStatsPos = widget.seatCenter + const Offset(-gapY, 0);
        defaultBadgePos = widget.seatCenter + const Offset(-(gapY + buttonSpace), 0);
        defaultArrowPos = widget.seatCenter + const Offset(-127, 208);
        statsRotationRad = -math.pi / 2;
        arrowClockwiseTurns = 0.5; // down-left
    }

    final statsPos = widget.statsPosOverride ?? defaultStatsPos;
    final badgePos = widget.badgePosOverride ?? defaultBadgePos;
    final arrowPos = widget.arrowPosOverride ?? defaultArrowPos;
    final barW = widget.barLength;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Stats bar (`item_player_line`, name, live card count & score)
        Positioned(
          left: statsPos.dx - barW / 2,
          top: statsPos.dy - 24,
          width: barW,
          height: 48,
          child: IgnorePointer(
            child: Transform.rotate(
              angle: statsRotationRad,
              child: AnimatedBuilder(
                animation: _focusController,
                builder: (context, child) {
                  // 0.5s delay, then 0.2s up to 1.3x, 0.2s back to 1.0x
                  final t = _focusController.value;
                  double scale = 1.0;
                  if (_focusController.isAnimating && t > 5 / 9) {
                    final u = (t - 5 / 9) / (4 / 9);
                    scale = u < 0.5
                        ? 1.0 + 0.3 * (u * 2)
                        : 1.3 - 0.3 * ((u - 0.5) * 2);
                  }
                  return Transform.scale(scale: scale, child: child);
                },
                child: _buildStatsContents(),
              ),
            ),
          ),
        ),

        // Turn direction arrow (`item_arrow_sigle_small.png`) at inner corners
        if (widget.showDirectionArrow)
          Positioned(
            left: arrowPos.dx - 17,
            top: arrowPos.dy - 17,
            width: 34,
            height: 34,
            child: IgnorePointer(
              child: AnimatedRotation(
                turns: arrowClockwiseTurns + (widget.isReversed ? 0.5 : 0.0),
                duration: _disableAnimations
                    ? Duration.zero
                    : const Duration(milliseconds: 350),
                curve: Curves.easeOutCubic,
                child: Image.asset(
                  'assets/images/item_arrow_sigle_small.png',
                  width: 34,
                  height: 34,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),

        // Badge slot: UNO Call / Called / Aim / Target / Skip / Eliminated
        ..._buildBadgeSlot(badgePos),
      ],
    );
  }

  static const _dimmedAlpha = AlwaysStoppedAnimation<double>(0.5);

  Widget _buildStatsContents() {
    final isFlippedTop = widget.direction == SeatDirection.top;
    final seatAlpha = widget.isCurrentTurn ? 1.0 : 0.5;
    final baseWhite = UnoTheme.white.withValues(alpha: seatAlpha);
    final sepGreen = const Color(0xFF45D957).withValues(alpha: seatAlpha);
    final displayName =
        !widget.player.isHuman && widget.cpuIntelligencePercent != null
            ? '${widget.player.name} (${widget.cpuIntelligencePercent}%)'
            : widget.player.name;

    final Widget nameWidget = _shouldBlinkName
        ? AnimatedBuilder(
            animation: _blinkController,
            builder: (context, _) => Text(
              displayName,
              style: UnoTheme.textStyle(
                fontSize: 18,
                color: UnoTheme.white.withValues(alpha: _blinkController.value),
              ),
            ),
          )
        : Text(
            displayName,
            style: UnoTheme.textStyle(fontSize: 18, color: baseWhite),
          );
    final cardCountText = Text(
      '${widget.player.hand.length}C',
      style: UnoTheme.textStyle(fontSize: 20, color: baseWhite),
    );
    final separatorText = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5),
      child: Text(
        '|',
        style: UnoTheme.textStyle(
          fontSize: 20,
          color: sepGreen,
        ),
      ),
    );
    final pointsText = Text(
      '${widget.player.score}P',
      style: UnoTheme.textStyle(fontSize: 20, color: baseWhite),
    );
    final statsWidget = Row(
      mainAxisSize: MainAxisSize.min,
      children: isFlippedTop
          ? [pointsText, separatorText, cardCountText]
          : [cardCountText, separatorText, pointsText],
    );

    final barW = widget.barLength;
    return SizedBox(
      width: barW,
      height: 48,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Image.asset(
            'assets/images/item_player_line.png',
            width: barW,
            height: 6,
            fit: BoxFit.fill,
            opacity: widget.isCurrentTurn ? null : _dimmedAlpha,
          ),
          Positioned(
            top: isFlippedTop ? 26 : 0,
            left: 16,
            right: 16,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.center,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth: math.max(0.0, barW - 32),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: isFlippedTop
                      ? [statsWidget, const SizedBox(width: 8), nameWidget]
                      : [nameWidget, const SizedBox(width: 8), statsWidget],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildBadgeSlot(Offset pos) {
    final suppressCall = widget.showSkipBadge ||
        widget.showAimButton ||
        widget.showTargetBadge ||
        !widget.player.active;

    final shouldPulseUno =
        widget.hintsEnabled &&
        !widget.isPaused &&
        widget.player.isHuman &&
        widget.player.hand.length == 1 &&
        !widget.player.unoCalled;

    return [
      if (widget.showCallButton && !suppressCall && !widget.player.unoCalled)
        Positioned(
          left: pos.dx - 37.5,
          top: pos.dy - 38,
          child: GestureDetector(
            onTap: widget.onCallUno,
            child: shouldPulseUno
                ? _UnoPulseBadge(
                    child: Image.asset(
                      'assets/images/button_call.png',
                      width: 75,
                      height: 76,
                    ),
                  )
                : Image.asset(
                    'assets/images/button_call.png',
                    width: 75,
                    height: 76,
                  ),
          ),
        ),
      if (widget.player.unoCalled && !suppressCall)
        Positioned(
          left: pos.dx - 37.5,
          top: pos.dy - 38,
          child: IgnorePointer(
            child: Image.asset(
              'assets/images/button_called.png',
              width: 75,
              height: 76,
            ),
          ),
        ),
      if (widget.showAimButton && widget.player.active)
        Positioned(
          left: pos.dx - 26.5,
          top: pos.dy - 25,
          child: GestureDetector(
            onTap: widget.onTapAim,
            child: _BlinkingBadge(
              assetPath: 'assets/images/button_aim.png',
              width: 53,
              height: 50,
              animate: !widget.isPaused,
            ),
          ),
        ),
      if (widget.showTargetBadge)
        Positioned(
          left: pos.dx - 34.5,
          top: pos.dy - 35,
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: _targetController,
              builder: (context, child) {
                final t = _targetController.value;
                return Opacity(
                  opacity: t,
                  child: Transform.scale(
                    scale: 3.0 - 2.0 * t,
                    child: child,
                  ),
                );
              },
              child: Image.asset(
                'assets/images/item_target.png',
                width: 69,
                height: 70,
              ),
            ),
          ),
        ),
      if (widget.showSkipBadge)
        Positioned(
          left: pos.dx - 26.5,
          top: pos.dy - 25,
          child: IgnorePointer(
            child: Image.asset(
              'assets/images/item_skip.png',
              width: 53,
              height: 50,
            ),
          ),
        ),
      if (!widget.player.active)
        Positioned(
          left: pos.dx - 26.5,
          top: pos.dy - 25,
          child: IgnorePointer(
            child: Image.asset(
              'assets/images/item_eliminated.png',
              width: 53,
              height: 50,
            ),
          ),
        ),
    ];
  }
}

class _BlinkingBadge extends StatefulWidget {
  const _BlinkingBadge({
    required this.assetPath,
    required this.width,
    required this.height,
    this.animate = true,
  });

  final String assetPath;
  final double width;
  final double height;
  final bool animate;

  @override
  State<_BlinkingBadge> createState() => _BlinkingBadgeState();
}

class _UnoPulseBadge extends StatefulWidget {
  const _UnoPulseBadge({required this.child});
  final Widget child;

  @override
  State<_UnoPulseBadge> createState() => _UnoPulseBadgeState();
}

class _UnoPulseBadgeState extends State<_UnoPulseBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _disableAnimations = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
      lowerBound: 0.95,
      upperBound: 1.25,
      value: 1.0,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disabled = MediaQuery.disableAnimationsOf(context);
    if (disabled != _disableAnimations) {
      _disableAnimations = disabled;
    }
    if (_disableAnimations) {
      _controller
        ..stop()
        ..value = 1.0;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(scale: _controller, child: widget.child);
  }
}

class _BlinkingBadgeState extends State<_BlinkingBadge>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  bool _disableAnimations = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disabled = MediaQuery.disableAnimationsOf(context);
    if (disabled != _disableAnimations) {
      _disableAnimations = disabled;
    }
    if (widget.animate && !_disableAnimations) {
      _startBlink();
    } else {
      _controller?.dispose();
      _controller = null;
    }
  }

  void _startBlink() {
    _controller ??= AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
      lowerBound: 0.5,
      upperBound: 1.0,
    );
    if (!_controller!.isAnimating) {
      _controller!.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant _BlinkingBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    final shouldAnimate = widget.animate && !_disableAnimations;
    final wasAnimating = oldWidget.animate && !_disableAnimations;
    if (shouldAnimate != wasAnimating) {
      if (shouldAnimate) {
        _startBlink();
      } else {
        _controller?.dispose();
        _controller = null;
      }
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      widget.assetPath,
      width: widget.width,
      height: widget.height,
      opacity: _controller,
    );
  }
}
