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
  final VoidCallback? onCallUno;
  final VoidCallback? onTapAim;

  @override
  State<PlayerSeatChrome> createState() => _PlayerSeatChromeState();
}

class _PlayerSeatChromeState extends State<PlayerSeatChrome>
    with TickerProviderStateMixin {
  late final AnimationController _blinkController;
  late final AnimationController _focusController;
  late final AnimationController _arrowController;
  late final AnimationController _targetController;

  @override
  void initState() {
    super.initState();
    _blinkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
      lowerBound: 0.5,
      upperBound: 1.0,
    );
    _focusController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _arrowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
      value: 1.0,
    );
    _targetController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
      value: widget.showTargetBadge ? 1.0 : 0.0,
    );

    if (widget.isCurrentTurn) {
      _blinkController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant PlayerSeatChrome oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isCurrentTurn != oldWidget.isCurrentTurn) {
      if (widget.isCurrentTurn) {
        _blinkController.repeat(reverse: true);
        _focusController
          ..reset()
          ..forward();
      } else {
        _blinkController.stop();
        _blinkController.value = 1.0;
      }
    }
    if (widget.isReversed != oldWidget.isReversed ||
        (widget.hudVisible && !oldWidget.hudVisible)) {
      _arrowController
        ..reset()
        ..forward();
    }
    if (widget.showTargetBadge && !oldWidget.showTargetBadge) {
      _targetController
        ..reset()
        ..forward();
    }
  }

  @override
  void dispose() {
    _blinkController.dispose();
    _focusController.dispose();
    _arrowController.dispose();
    _targetController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.hudVisible) return const SizedBox.shrink();

    const gapY = GameConstants.cardHeight / 2 + 15; // 90
    const buttonSpace = 20.0;
    const arrowTopBottom = 250.0;
    const arrowLeftRight = 350.0;

    final Offset statsPos;
    final Offset badgePos;
    final Offset arrowPos;
    final double statsRotationRad;
    final double arrowBaseRotRad;

    switch (widget.direction) {
      case SeatDirection.bottom:
        statsPos = widget.seatCenter + const Offset(0, -gapY);
        badgePos = widget.seatCenter + const Offset(0, -(gapY + buttonSpace));
        arrowPos = widget.seatCenter + const Offset(-arrowTopBottom, 0);
        statsRotationRad = 0;
        arrowBaseRotRad = 0;
      case SeatDirection.top:
        statsPos = widget.seatCenter + const Offset(0, gapY);
        badgePos = widget.seatCenter + const Offset(0, gapY + buttonSpace);
        arrowPos = widget.seatCenter + const Offset(arrowTopBottom, 0);
        statsRotationRad = 0;
        arrowBaseRotRad = math.pi;
      case SeatDirection.left:
        statsPos = widget.seatCenter + const Offset(gapY, 0);
        badgePos = widget.seatCenter + const Offset(gapY + buttonSpace, 0);
        arrowPos = widget.seatCenter + const Offset(0, -arrowLeftRight);
        statsRotationRad = math.pi / 2;
        arrowBaseRotRad = math.pi / 2;
      case SeatDirection.right:
        statsPos = widget.seatCenter + const Offset(-gapY, 0);
        badgePos = widget.seatCenter + const Offset(-(gapY + buttonSpace), 0);
        arrowPos = widget.seatCenter + const Offset(0, arrowLeftRight);
        statsRotationRad = -math.pi / 2;
        arrowBaseRotRad = -math.pi / 2;
    }

    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Stats bar (`item_player_line`, name, score)
        Positioned(
          left: statsPos.dx - 188,
          top: statsPos.dy - 24,
          width: 376,
          height: 48,
          child: IgnorePointer(
            child: Transform.rotate(
              angle: statsRotationRad,
              child: Opacity(
                opacity: widget.isCurrentTurn ? 1.0 : 0.5,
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
        ),

        // Turn direction arrow (`item_arrow.png`)
        Positioned(
          left: arrowPos.dx - 19,
          top: arrowPos.dy - 19,
          width: 38,
          height: 38,
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: _arrowController,
              builder: (context, _) {
                final t = _arrowController.value;
                final animDeg = widget.isReversed
                    ? 180.0 - 90.0 * t
                    : -90.0 + 90.0 * t;
                final animRad = animDeg * math.pi / 180.0;
                return Transform.rotate(
                  angle: arrowBaseRotRad + animRad,
                  child: Transform.scale(
                    scaleX: widget.isReversed ? -1.0 : 1.0,
                    child: Image.asset(
                      'assets/images/item_arrow.png',
                      width: 38,
                      height: 38,
                    ),
                  ),
                );
              },
            ),
          ),
        ),

        // Badge slot: UNO Call / Called / Aim / Target / Skip / Eliminated
        ..._buildBadgeSlot(badgePos),
      ],
    );
  }

  Widget _buildStatsContents() {
    final isFlippedTop = widget.direction == SeatDirection.top;

    final nameWidget = FadeTransition(
      opacity: widget.isCurrentTurn
          ? _blinkController
          : const AlwaysStoppedAnimation(1.0),
      child: Text(
        widget.player.name,
        style: UnoTheme.textStyle(fontSize: 18),
      ),
    );
    final scoreWidget = Text(
      '${widget.player.score}PTS',
      style: UnoTheme.textStyle(fontSize: 22),
    );

    return SizedBox(
      width: 376,
      height: 48,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Image.asset('assets/images/item_player_line.png', width: 376, height: 6),
          Positioned(
            top: isFlippedTop ? 26 : 0,
            left: 38,
            right: 38,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: isFlippedTop
                  ? [scoreWidget, nameWidget]
                  : [nameWidget, scoreWidget],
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
              child: Image.asset(
                'assets/images/button_aim.png',
                width: 53,
                height: 50,
              ),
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
  const _BlinkingBadge({required this.child});
  final Widget child;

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

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
      lowerBound: 0.95,
      upperBound: 1.25,
    )..repeat(reverse: true);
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
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
      lowerBound: 0.5,
      upperBound: 1.0,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(opacity: _controller, child: widget.child);
  }
}
