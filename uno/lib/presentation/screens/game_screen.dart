import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/constants/game_constants.dart';
import '../../core/theme/uno_theme.dart';
import '../../engine/events/game_event.dart';
import '../../engine/game_controller.dart';
import '../../engine/models/card_model.dart';
import '../../engine/models/player_state.dart';
import '../cards/uno_card_widget.dart';
import '../overlays/action_status_banner.dart';
import '../overlays/color_picker_overlay.dart';
import '../overlays/exit_dialog.dart';
import '../overlays/guide_pill.dart';
import '../overlays/score_board_overlay.dart';
import '../widgets/horizontal_sprite_frame.dart';
import '../widgets/player_seat_widget.dart';

/// Responsive native gameplay table with dynamic safe-area hand fitting.
class GameScreen extends StatefulWidget {
  const GameScreen({
    super.key,
    required this.controller,
    this.activeStatusBanner,
    this.statusBannerListenable,
    required this.showExitDialog,
    required this.onConfirmExit,
    required this.onCancelExit,
    this.hintsEnabled = true,
  });

  final GameController controller;
  final StatusBannerEvent? activeStatusBanner;
  final ValueListenable<StatusBannerEvent?>? statusBannerListenable;
  final bool showExitDialog;
  final VoidCallback onConfirmExit;
  final VoidCallback onCancelExit;
  final bool hintsEnabled;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  double? _cachedW;
  double? _cachedH;
  List<int> _cachedHandCounts = const [];
  _TableGeometry? _cachedGeometry;

  _TableGeometry _resolveGeometry(double w, double h, List<PlayerState> players) {
    final countsChanged = _cachedHandCounts.length != players.length ||
        (() {
          for (var i = 0; i < players.length; i++) {
            if (_cachedHandCounts[i] != players[i].hand.length) return true;
          }
          return false;
        })();

    if (_cachedGeometry == null ||
        _cachedW != w ||
        _cachedH != h ||
        countsChanged) {
      _cachedW = w;
      _cachedH = h;
      _cachedHandCounts = [for (final p in players) p.hand.length];
      _cachedGeometry = _TableGeometry.compute(
        w: w,
        h: h,
        players: players,
      );
    }
    return _cachedGeometry!;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final rawW = constraints.maxWidth > 0
            ? constraints.maxWidth
            : GameConstants.portraitContentW;
        final rawH = constraints.maxHeight > 0
            ? constraints.maxHeight
            : GameConstants.portraitStageH;

        final scale = math.min(rawW / 576.0, rawH / 760.0);
        final w = rawW / scale;
        final h = rawH / scale;

        return FittedBox(
          fit: BoxFit.fill,
          child: SizedBox(
            width: w,
            height: h,
            child: Stack(
              fit: StackFit.expand,
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: RepaintBoundary(
                    child: ListenableBuilder(
                      listenable: widget.controller,
                      builder: (context, _) {
                        final tickerEnabled = !widget.showExitDialog &&
                            !widget.controller.isPaused;
                        return TickerMode(
                          enabled: tickerEnabled,
                          child: _buildTable(w, h),
                        );
                      },
                    ),
                  ),
                ),
                // Action Status Banner isolated so banner show/hide doesn't rebuild table cards.
                if (widget.statusBannerListenable != null)
                  ValueListenableBuilder<StatusBannerEvent?>(
                    valueListenable: widget.statusBannerListenable!,
                    builder: (context, banner, _) {
                      if (banner == null) return const SizedBox.shrink();
                      final tableH = math.min(h, 800.0);
                      return ActionStatusBanner(
                        key: ValueKey(
                          '${banner.statusKey}_${widget.controller.match.count}_${widget.controller.turn.currentPlayer}',
                        ),
                        event: banner,
                        stageWidth: w,
                        stageHeight: tableH,
                      );
                    },
                  )
                else if (widget.activeStatusBanner != null)
                  ActionStatusBanner(
                    key: ValueKey(
                      '${widget.activeStatusBanner!.statusKey}_${widget.controller.match.count}_${widget.controller.turn.currentPlayer}',
                    ),
                    event: widget.activeStatusBanner!,
                    stageWidth: w,
                    stageHeight: math.min(h, 800.0),
                  ),
                // Pause / Exit Confirmation Dialog sits above TickerMode so it stays interactive.
                if (widget.showExitDialog)
                  ExitDialog(
                    onConfirm: widget.onConfirmExit,
                    onCancel: widget.onCancelExit,
                    stageWidth: w,
                    stageHeight: h,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTable(double w, double h) {
    final controller = widget.controller;
    final hintsEnabled = widget.hintsEnabled;
    final players = controller.players;
    final geometry = _resolveGeometry(w, h, players);
    final cx = geometry.tableCenter.dx;
    final cy = geometry.tableCenter.dy;
    final pileCardW = geometry.pileCardWidth;
    final pileCardH = geometry.pileCardHeight;

    final playableCards = controller.humanPlayableCards;
    final playableIds = playableCards.isEmpty
        ? const <int>{}
        : {for (final c in playableCards) c.id};
    final isCharityHumanSelecting =
        controller.phase == GamePhase.selectingCharityCards &&
            controller.turn.currentPlayer == 0;

    return Stack(
      fit: StackFit.expand,
      clipBehavior: Clip.none,
      children: [
        // 1. Player seat HUDs (stats bar, UNO badge, direction arrow)
        if (controller.hudVisible)
          for (var i = 0; i < players.length; i++)
            Positioned.fill(
              child: PlayerSeatChrome(
                player: players[i],
                seatCenter: geometry.seats[i].center,
                direction: geometry.seats[i].direction,
                statsPosOverride: geometry.seats[i].statsPos,
                badgePosOverride: geometry.seats[i].badgePos,
                arrowPosOverride: geometry.seats[i].arrowPos,
                barLength: geometry.seats[i].barLength,
                cpuIntelligencePercent: players[i].isHuman
                    ? null
                    : controller.config.intelligenceForSeat(i),
                hintsEnabled: hintsEnabled,
                isPaused: widget.showExitDialog || controller.isPaused,
                isCurrentTurn: controller.turn.currentPlayer == i &&
                    controller.phase != GamePhase.dealing &&
                    controller.phase != GamePhase.roundSummary,
                isReversed: controller.turn.reverse,
                hudVisible: controller.hudVisible,
                showCallButton: i == 0 && controller.hudVisible,
                showAimButton: controller.phase == GamePhase.targetingPlayer &&
                    controller.turn.currentPlayer == 0 &&
                    i != 0 &&
                    players[i].active,
                showTargetBadge: controller.lockedTargetPlayerBadge == i,
                showSkipBadge: controller.skippedPlayerBadge == i,
                onCallUno: i == 0 ? controller.callHumanUno : null,
                onTapAim: i != 0 ? () => controller.selectHumanTarget(i) : null,
              ),
            ),

        // 2. Active Color Indicator below central piles
        if (controller.hudVisible && controller.match.color != null)
          Positioned(
            left: cx - 32,
            top: cy + pileCardH / 2 + 16,
            width: 64,
            height: 64,
            child: IgnorePointer(
              child: _ColorIndicatorPulse(
                color: controller.match.lastColor ?? controller.match.color!,
                isFrozen: controller.turn.frozenColor,
              ),
            ),
          ),

        // 2a. Live Draw Pile and Discard Pile counts directly above each pile
        if (controller.hudVisible) ...[
          _PileCountBadge(
            centerX: cx - pileCardW / 2 - 4,
            bottomY: cy - pileCardH / 2 - 8,
            count: controller.drawPile.length,
          ),
          _PileCountBadge(
            centerX: cx + pileCardW / 2 + 4,
            bottomY: cy - pileCardH / 2 - 8,
            count: controller.discardPile.length,
          ),
        ],

        // 2b. Stationary deck backing card (`uno_card_back_side.png`)
        if (controller.drawPile.length > 1)
          Positioned(
            left: (controller.hudVisible ? cx - pileCardW / 2 - 4 : cx) -
                pileCardW / 2,
            top: cy - pileCardH / 2,
            child: IgnorePointer(
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Transform.translate(
                    offset: Offset(
                      GameConstants.cardShadowX * (pileCardW / GameConstants.cardWidth),
                      GameConstants.cardShadowY * (pileCardW / GameConstants.cardWidth),
                    ),
                    child: Image.asset(
                      'assets/cards/theme_shadow.png',
                      width: pileCardW,
                      height: pileCardH,
                      fit: BoxFit.fill,
                      gaplessPlayback: true,
                    ),
                  ),
                  Image.asset(
                    'assets/cards/uno_card_back_side.png',
                    width: pileCardW,
                    height: pileCardH,
                    fit: BoxFit.fill,
                    gaplessPlayback: true,
                  ),
                ],
              ),
            ),
          ),

          // 3. Draw Pile top card (stable key because it is always face-down)
        if (controller.topDrawCard != null)
          _buildTableCard(
            widgetKey: const ValueKey('draw_pile_top'),
            card: controller.topDrawCard!,
            center: Offset(
              controller.hudVisible ? cx - pileCardW / 2 - 4 : cx,
              cy,
            ),
            cardWidth: pileCardW,
            cardHeight: pileCardH,
            rotationTurns: 0,
            faceUp: false,
            highlighted: hintsEnabled && controller.canHumanTapDrawPile,
            blinkEnabled: !widget.showExitDialog && !controller.isPaused,
            eliminated: false,
            onTap: controller.canHumanTapDrawPile
                ? controller.drawHumanCard
                : null,
          ),

        // 4. All players' hand cards (dynamic responsive safe-area fit)
        for (var pIdx = 0; pIdx < players.length; pIdx++)
          ..._buildHandCards(
            controller: controller,
            hintsEnabled: hintsEnabled,
            isPaused: widget.showExitDialog || controller.isPaused,
            player: players[pIdx],
            seat: geometry.seats[pIdx],
            playableIds: playableIds,
            isCharityHumanSelecting: isCharityHumanSelecting,
          ),

        // 5. Discard Pile top card(s)
        if (controller.discardPile.length >= 2)
          _buildTableCard(
            card: controller.discardPile[controller.discardPile.length - 2],
            center: Offset(cx + pileCardW / 2 + 4, cy),
            cardWidth: pileCardW,
            cardHeight: pileCardH,
            rotationTurns: 0,
            faceUp: true,
            highlighted: false,
            eliminated: false,
          ),
        if (controller.topDiscardCard != null)
          _buildTableCard(
            card: controller.topDiscardCard!,
            center: Offset(cx + pileCardW / 2 + 4, cy),
            cardWidth: pileCardW,
            cardHeight: pileCardH,
            rotationTurns: 0,
            faceUp: true,
            highlighted: false,
            eliminated: false,
          ),

        // 6. Wild / Frozen Color Picker Overlay
        if (controller.phase == GamePhase.pickingColor)
          ColorPickerOverlay(
            isHumanPicking: controller.turn.currentPlayer == 0,
            rouletteHighlightedIndex: controller.rouletteHighlightedColorIndex,
            onColorSelected: controller.selectHumanColor,
            stageWidth: w,
            stageHeight: geometry.tableHeight,
          ),

        // 7. Guide Pill
        GuidePill(
          text: controller.guidePrompt,
          stageWidth: w,
          stageHeight: geometry.tableHeight,
        ),

        // 8. Round Score Panel (zero gap above status ribbon)
        if (controller.phase == GamePhase.roundSummary &&
            controller.lastRoundResult != null)
          ScoreBoardOverlay(
            players: controller.players,
            goalPoints: controller.config.goalPoints,
            roundResult: controller.lastRoundResult!,
            stageWidth: w,
            stageHeight: geometry.tableHeight,
          ),
      ],
    );
  }

  List<Widget> _buildHandCards({
    required GameController controller,
    required bool hintsEnabled,
    required bool isPaused,
    required PlayerState player,
    required _SeatGeometry seat,
    required Set<int> playableIds,
    required bool isCharityHumanSelecting,
  }) {
    final total = player.hand.length;
    if (total == 0) return const [];

    final handFit = seat.handFit;
    final isHorizontal = seat.direction == SeatDirection.bottom ||
        seat.direction == SeatDirection.top;
    final steps = math.max(0, total - 1);
    final actualSpan = steps * handFit.step;

    final double rotationTurns = switch (seat.direction) {
      SeatDirection.bottom => 0.0,
      SeatDirection.top => 0.5,
      SeatDirection.left => 0.25,
      SeatDirection.right => -0.25,
    };

    final revealFaceUp = player.isHuman ||
        controller.revealedOpponentIndex == player.index ||
        controller.phase == GamePhase.roundSummary ||
        controller.phase == GamePhase.matchComplete;

    final widgets = <Widget>[];
    for (var i = 0; i < total; i++) {
      final card = player.hand[i];
      final offsetAlong = -actualSpan / 2 + i * handFit.step;
      final center = isHorizontal
          ? Offset(seat.center.dx + offsetAlong, seat.center.dy)
          : Offset(seat.center.dx, seat.center.dy + offsetAlong);

      final isHumanInteractive = player.isHuman &&
          (playableIds.contains(card.id) || isCharityHumanSelecting);

      widgets.add(
        _buildTableCard(
          card: card,
          center: center,
          cardWidth: handFit.cardWidth,
          cardHeight: handFit.cardHeight,
          rotationTurns: rotationTurns,
          faceUp: revealFaceUp,
          highlighted: hintsEnabled && isHumanInteractive,
          blinkEnabled: !isPaused,
          eliminated: !player.active &&
              controller.phase != GamePhase.roundSummary &&
              controller.phase != GamePhase.matchComplete,
          onTap: isHumanInteractive
              ? () => controller.playHumanCard(card)
              : null,
        ),
      );
    }
    return widgets;
  }

  Widget _buildTableCard({
    Key? widgetKey,
    required CardModel card,
    required Offset center,
    required double cardWidth,
    required double cardHeight,
    required double rotationTurns,
    required bool faceUp,
    required bool highlighted,
    bool blinkEnabled = true,
    required bool eliminated,
    VoidCallback? onTap,
  }) {
    Widget cardChild = UnoCardWidget(
      card: card,
      faceUp: faceUp,
      highlighted: highlighted,
      blinkEnabled: blinkEnabled,
      eliminated: eliminated,
      width: cardWidth,
      height: cardHeight,
      onTap: onTap,
    );

    if (rotationTurns != 0.0) {
      cardChild = AnimatedRotation(
        turns: rotationTurns,
        duration: const Duration(milliseconds: GameConstants.cardMoveMs),
        curve: Curves.easeOutCubic,
        child: cardChild,
      );
    }

    // Isolate GPU repaint layers selectively to actively blinking cards instead of all 40+ static cards.
    if (highlighted && blinkEnabled) {
      cardChild = RepaintBoundary(child: cardChild);
    }

    return AnimatedPositioned(
      key: widgetKey ?? ValueKey('card_${card.id}'),
      duration: const Duration(milliseconds: GameConstants.cardMoveMs),
      curve: Curves.easeOutCubic,
      left: center.dx - cardWidth / 2,
      top: center.dy - cardHeight / 2,
      child: cardChild,
    );
  }
}

class _HandFit {
  const _HandFit({
    required this.cardWidth,
    required this.cardHeight,
    required this.step,
  });

  final double cardWidth;
  final double cardHeight;
  final double step;

  /// Dynamically fits [count] cards strictly within [maxSpan] (preserving 1:1.5
  /// card ratio) by shrinking overlap spacing first and card size if needed.
  static _HandFit compute({
    required int count,
    required double maxSpan,
    required double baseCardW,
    required double minCardW,
    required double preferredStepRatio,
    required double minStepRatio,
  }) {
    final safeBaseW = math.min(baseCardW, maxSpan);
    if (count <= 1) {
      return _HandFit(
        cardWidth: safeBaseW,
        cardHeight: safeBaseW * 1.5,
        step: 0,
      );
    }

    final preferredStep = safeBaseW * preferredStepRatio;
    final minStep = safeBaseW * minStepRatio;
    final maxAllowedStep = math.max(0.0, (maxSpan - safeBaseW) / (count - 1));

    if (maxAllowedStep >= minStep) {
      final step = maxAllowedStep.clamp(minStep, preferredStep);
      return _HandFit(
        cardWidth: safeBaseW,
        cardHeight: safeBaseW * 1.5,
        step: step,
      );
    }

    final fittedW = (maxSpan / (1 + (count - 1) * minStepRatio))
        .clamp(minCardW, safeBaseW);
    final fittedStep =
        math.max(6.0, (maxSpan - fittedW) / (count - 1)).clamp(
              6.0,
              fittedW * preferredStepRatio,
            );
    return _HandFit(
      cardWidth: fittedW,
      cardHeight: fittedW * 1.5,
      step: fittedStep,
    );
  }
}

class _SeatGeometry {
  const _SeatGeometry({
    required this.direction,
    required this.center,
    required this.statsPos,
    required this.badgePos,
    required this.arrowPos,
    required this.barLength,
    required this.handFit,
  });

  final SeatDirection direction;
  final Offset center;
  final Offset statsPos;
  final Offset badgePos;
  final Offset arrowPos;
  final double barLength;
  final _HandFit handFit;
}

class _TableGeometry {
  const _TableGeometry({
    required this.seats,
    required this.tableCenter,
    required this.tableHeight,
    required this.pileCardWidth,
    required this.pileCardHeight,
  });

  final List<_SeatGeometry> seats;
  final Offset tableCenter;
  final double tableHeight;
  final double pileCardWidth;
  final double pileCardHeight;

  static _TableGeometry compute({
    required double w,
    required double h,
    required List<PlayerState> players,
  }) {
    final count = players.length;
    final cx = w / 2;
    // Keep the gameplay table compact rather than stretching vertically across
    // tall phone screens, preserving open bottom space below Player 1's hand.
    final tableH = math.min(h, 800.0);
    final heightFactor = (tableH / 840.0).clamp(0.76, 0.98);

    // Side seats (P2 left, P4 right) keep cards completely on-screen inside
    // edge margins, and expose exact vertical safe boundaries below top hand
    // and above bottom hand.
    const edgePad = 8.0;
    final topBaseW = (90.0 * heightFactor).clamp(70.0, 96.0);
    final bottomBaseW = (98.0 * heightFactor).clamp(76.0, 102.0);
    final sideBaseW = (68.0 * heightFactor).clamp(50.0, 74.0);

    final topFit = _HandFit.compute(
      count: count == 2
          ? players[1].hand.length
          : (count >= 3 ? players[2].hand.length : 0),
      maxSpan: w - 36.0,
      baseCardW: topBaseW,
      minCardW: 46.0,
      preferredStepRatio: 0.50,
      minStepRatio: 0.22,
    );

    const topPad = 10.0;
    const bottomPad = 8.0;
    final topCenterY = topPad + topFit.cardHeight / 2;
    final topBottomY = topCenterY + topFit.cardHeight / 2;

    // Reserve conservative vertical clear band for bottom cards so side safe
    // height never shifts below bottom cards even as bottom hand scales down.
    final bottomReserveH = bottomBaseW * 1.5;
    final bottomTopBoundary = tableH - bottomPad - bottomReserveH;

    final sideSafeTop = topBottomY + 14.0;
    final sideSafeBottom = bottomTopBoundary - 14.0;
    final sideSafeHeight = math.max(120.0, sideSafeBottom - sideSafeTop);
    final sideMidY = (sideSafeTop + sideSafeBottom) / 2;

    final hasLeft = count >= 3;
    final hasRight = count >= 4;

    final leftFit = hasLeft
        ? _HandFit.compute(
            count: players[1].hand.length,
            maxSpan: sideSafeHeight,
            baseCardW: sideBaseW,
            minCardW: 36.0,
            preferredStepRatio: 0.50,
            minStepRatio: 0.20,
          )
        : const _HandFit(cardWidth: 0, cardHeight: 0, step: 0);

    final rightFit = hasRight
        ? _HandFit.compute(
            count: players[3].hand.length,
            maxSpan: sideSafeHeight,
            baseCardW: sideBaseW,
            minCardW: 36.0,
            preferredStepRatio: 0.50,
            minStepRatio: 0.20,
          )
        : const _HandFit(cardWidth: 0, cardHeight: 0, step: 0);

    // Rotated 90 deg -> horizontal extent equals cardHeight.
    final leftInnerBoundary =
        hasLeft ? (edgePad + leftFit.cardHeight + 10.0) : 16.0;
    final rightInnerBoundary =
        hasRight ? (w - edgePad - rightFit.cardHeight - 10.0) : (w - 16.0);

    // Bottom human hand uses the full horizontal screen span identically to
    // Top player (PLAYER 3) across 2P/3P/4P because side hands are strictly
    // bounded vertically above bottomTopBoundary.
    final bottomFit = _HandFit.compute(
      count: players.isNotEmpty ? players[0].hand.length : 0,
      maxSpan: w - 36.0,
      baseCardW: bottomBaseW,
      minCardW: 46.0,
      preferredStepRatio: 0.52,
      minStepRatio: 0.22,
    );
    final bottomCenterY = tableH - bottomPad - bottomFit.cardHeight / 2;
    final bottomTopY = bottomCenterY - bottomFit.cardHeight / 2;

    // Inner HUD frame geometry relative to actual top/bottom/side boundaries.
    final topStatsY = topBottomY + 18.0;
    final bottomStatsY = bottomTopY - 22.0;
    final leftStatsX = leftInnerBoundary + 16.0;
    final rightStatsX = rightInnerBoundary - 16.0;

    final horizBarLen =
        (rightInnerBoundary - leftInnerBoundary - 12.0).clamp(220.0, 360.0);
    final arrowLeftX = hasLeft ? (leftStatsX + 38.0) : (cx - horizBarLen / 2 + 24.0);
    final arrowRightX =
        hasRight ? (rightStatsX - 38.0) : (cx + horizBarLen / 2 - 24.0);
    final arrowTopY = topStatsY + 40.0;
    final arrowBottomY = bottomStatsY - 40.0;
    final vertBarLen = (arrowBottomY - arrowTopY - 46.0).clamp(190.0, 310.0);

    final bottomGeom = _SeatGeometry(
      direction: SeatDirection.bottom,
      center: Offset(cx, bottomCenterY),
      statsPos: Offset(cx, bottomStatsY),
      badgePos: Offset(cx, bottomStatsY - 24.0),
      arrowPos: Offset(arrowLeftX, arrowBottomY),
      barLength: horizBarLen,
      handFit: bottomFit,
    );

    final topGeom = _SeatGeometry(
      direction: SeatDirection.top,
      center: Offset(cx, topCenterY),
      statsPos: Offset(cx, topStatsY),
      badgePos: Offset(cx, topStatsY + 24.0),
      arrowPos: Offset(arrowRightX, arrowTopY),
      barLength: horizBarLen,
      handFit: topFit,
    );

    final leftGeom = _SeatGeometry(
      direction: SeatDirection.left,
      center: Offset(edgePad + leftFit.cardHeight / 2, sideMidY),
      statsPos: Offset(leftStatsX, sideMidY),
      badgePos: Offset(leftStatsX + 24.0, sideMidY),
      arrowPos: Offset(arrowLeftX, arrowTopY),
      barLength: vertBarLen,
      handFit: leftFit,
    );

    final rightGeom = _SeatGeometry(
      direction: SeatDirection.right,
      center: Offset(w - edgePad - rightFit.cardHeight / 2, sideMidY),
      statsPos: Offset(rightStatsX, sideMidY),
      badgePos: Offset(rightStatsX - 24.0, sideMidY),
      arrowPos: Offset(arrowRightX, arrowBottomY),
      barLength: vertBarLen,
      handFit: rightFit,
    );

    final List<_SeatGeometry> orderedSeats;
    if (count == 2) {
      orderedSeats = [bottomGeom, topGeom];
    } else if (count == 3) {
      orderedSeats = [bottomGeom, leftGeom, topGeom];
    } else {
      orderedSeats = [bottomGeom, leftGeom, topGeom, rightGeom];
    }

    final pileW = (88.0 * heightFactor).clamp(70.0, 98.0);
    final pileH = pileW * 1.5;
    final tableCy = (topStatsY + bottomStatsY) / 2 - 14.0;

    return _TableGeometry(
      seats: orderedSeats,
      tableCenter: Offset(cx, tableCy),
      tableHeight: tableH,
      pileCardWidth: pileW,
      pileCardHeight: pileH,
    );
  }
}

class _ColorIndicatorPulse extends StatefulWidget {
  const _ColorIndicatorPulse({
    required this.color,
    required this.isFrozen,
  });

  final CardColor color;
  final bool isFrozen;

  @override
  State<_ColorIndicatorPulse> createState() => _ColorIndicatorPulseState();
}

class _ColorIndicatorPulseState extends State<_ColorIndicatorPulse>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
  }

  @override
  void didUpdateWidget(covariant _ColorIndicatorPulse oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.color != oldWidget.color ||
        widget.isFrozen != oldWidget.isFrozen) {
      _pulse
        ..reset()
        ..forward();
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulse,
      builder: (context, child) {
        final t = _pulse.value;
        final double scale;
        if (!_pulse.isAnimating) {
          scale = 1.0;
        } else {
          scale = t < 0.5 ? 1.0 + 0.4 * (t * 2) : 1.4 - 0.4 * ((t - 0.5) * 2);
        }
        return Transform.scale(scale: scale, child: child);
      },
      child: Stack(
        alignment: Alignment.center,
        children: [
          HorizontalSpriteFrame(
            assetPath: 'assets/sprites/item_colors.png',
            frameIndex: widget.color.index,
            frameCount: 8,
            width: 64,
            height: 64,
          ),
          if (widget.isFrozen)
            Image.asset(
              'assets/images/item_frozen.png',
              width: 32,
              height: 40,
            ),
        ],
      ),
    );
  }
}

class _PileCountBadge extends StatelessWidget {
  const _PileCountBadge({
    required this.centerX,
    required this.bottomY,
    required this.count,
  });

  final double centerX;
  final double bottomY;
  final int count;

  @override
  Widget build(BuildContext context) {
    const width = 54.0;
    const height = 26.0;
    return Positioned(
      left: centerX - width / 2,
      top: bottomY - height,
      width: width,
      height: height,
      child: IgnorePointer(
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0x88042A5E),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0x55FFFFFF), width: 1.2),
          ),
          child: Text(
            '$count',
            style: UnoTheme.textStyle(fontSize: 17),
          ),
        ),
      ),
    );
  }
}
