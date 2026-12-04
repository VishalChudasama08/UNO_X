import 'dart:math' as math;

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

/// Faithful recreation of `uno_vertical` `'game'` table, seats, cards, and overlays.
class GameScreen extends StatelessWidget {
  const GameScreen({
    super.key,
    required this.controller,
    required this.activeStatusBanner,
    required this.showExitDialog,
    required this.onConfirmExit,
    required this.onCancelExit,
  });

  final GameController controller;
  final StatusBannerEvent? activeStatusBanner;
  final bool showExitDialog;
  final VoidCallback onConfirmExit;
  final VoidCallback onCancelExit;

  @override
  Widget build(BuildContext context) {
    const w = GameConstants.portraitStageW; // 768
    const h = GameConstants.portraitStageH; // 1024
    const cx = w / 2;
    const cy = h / 2;

    final players = controller.players;
    final seatLayouts = _seatLayoutsFor(players.length, w, h);
    final playableIds = {
      for (final c in controller.humanPlayableCards) c.id,
    };
    final isCharityHumanSelecting =
        controller.phase == GamePhase.selectingCharityCards &&
            controller.turn.currentPlayer == 0;

    return SizedBox.expand(
      child: Stack(
        fit: StackFit.expand,
        clipBehavior: Clip.none,
        children: [
          // 1. Player seat HUDs (only mounted once hudVisible, never returning unpositioned shrink)
          if (controller.hudVisible)
            for (var i = 0; i < players.length; i++)
              Positioned.fill(
                child: PlayerSeatChrome(
                  player: players[i],
                  seatCenter: seatLayouts[i].center,
                  direction: seatLayouts[i].direction,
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

          // 2. Active Color Indicator (`itemColors` + `itemFrozen` below central piles)
          if (controller.hudVisible && controller.match.color != null)
            Positioned(
              left: cx - 35,
              top: cy + 125 - 35,
              width: 70,
              height: 70,
              child: IgnorePointer(
                child: _ColorIndicatorPulse(
                  color: controller.match.lastColor ?? controller.match.color!,
                  isFrozen: controller.turn.frozenColor,
                ),
              ),
            ),

          // 2a. Live Draw Pile and Discard Pile card counts above each pile
          if (controller.hudVisible) ...[
            _PileCountBadge(
              centerX: cx - GameConstants.cardWidth / 2,
              bottomY: cy - GameConstants.cardHeight / 2 - 8,
              count: controller.drawPile.length,
            ),
            _PileCountBadge(
              centerX: cx + GameConstants.cardWidth / 2,
              bottomY: cy - GameConstants.cardHeight / 2 - 8,
              count: controller.discardPile.length,
            ),
          ],

          // 2b. Stationary deck backing card while dealing/playing so center stack stays visible
          if (controller.drawPile.length > 1)
            Positioned(
              left: (controller.hudVisible ? cx - GameConstants.cardWidth / 2 : cx) -
                  GameConstants.cardWidth / 2,
              top: cy - GameConstants.cardHeight / 2,
              child: IgnorePointer(
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Transform.translate(
                      offset: const Offset(
                        GameConstants.cardShadowX,
                        GameConstants.cardShadowY,
                      ),
                      child: Image.asset(
                        'assets/cards/theme_shadow.png',
                        width: GameConstants.cardWidth,
                        height: GameConstants.cardHeight,
                        fit: BoxFit.fill,
                        gaplessPlayback: true,
                      ),
                    ),
                    Image.asset(
                      'assets/cards/uno_card_back_side.png',
                      width: GameConstants.cardWidth,
                      height: GameConstants.cardHeight,
                      fit: BoxFit.fill,
                      gaplessPlayback: true,
                    ),
                  ],
                ),
              ),
            ),

          // 3. Draw Pile top card (at `(cx - 50, cy)` after deal, or `(cx, cy)` during deal)
          if (controller.topDrawCard != null)
            _buildTableCard(
              card: controller.topDrawCard!,
              center: Offset(
                controller.hudVisible ? cx - GameConstants.cardWidth / 2 : cx,
                cy,
              ),
              rotationTurns: 0,
              faceUp: false,
              highlighted: controller.canHumanTapDrawPile,
              eliminated: false,
              onTap:
                  controller.canHumanTapDrawPile ? controller.drawHumanCard : null,
            ),

        // 4. All players' hand cards (keyed by card ID for smooth dealing & hand fan motion)
        for (var pIdx = 0; pIdx < players.length; pIdx++)
          ..._buildHandCards(
            player: players[pIdx],
            layout: seatLayouts[pIdx],
            playableIds: playableIds,
            isCharityHumanSelecting: isCharityHumanSelecting,
          ),

        // 5. Discard Pile top card (kept above hands while animating in)
        if (controller.discardPile.length >= 2)
          _buildTableCard(
            card: controller.discardPile[controller.discardPile.length - 2],
            center: Offset(cx + GameConstants.cardWidth / 2, cy),
            rotationTurns: 0,
            faceUp: true,
            highlighted: false,
            eliminated: false,
          ),
        if (controller.topDiscardCard != null)
          _buildTableCard(
            card: controller.topDiscardCard!,
            center: Offset(cx + GameConstants.cardWidth / 2, cy),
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
          ),

        // 7. Guide Pill (`TARGET A PLAYER`, `SELECT TWO CARDS`, etc.)
        GuidePill(text: controller.guidePrompt),

        // 8. Action Status Banner
        if (activeStatusBanner != null)
          ActionStatusBanner(
            key: ValueKey(
              '${activeStatusBanner!.statusKey}_${controller.match.count}_${controller.turn.currentPlayer}',
            ),
            event: activeStatusBanner!,
          ),

        // 9. Round Score Panel
        if (controller.phase == GamePhase.roundSummary &&
            controller.lastRoundResult != null)
          ScoreBoardOverlay(
            players: controller.players,
            goalPoints: controller.config.goalPoints,
            roundResult: controller.lastRoundResult!,
          ),

        // 10. Exit Confirmation Dialog
        if (showExitDialog)
          ExitDialog(
            onConfirm: onConfirmExit,
            onCancel: onCancelExit,
          ),
      ],
    ),
    );
  }

  List<Widget> _buildHandCards({
    required PlayerState player,
    required _SeatLayout layout,
    required Set<int> playableIds,
    required bool isCharityHumanSelecting,
  }) {
    final total = player.hand.length;
    if (total == 0) return const [];

    final isHorizontal = layout.direction == SeatDirection.bottom ||
        layout.direction == SeatDirection.top;
    final maxSpan = isHorizontal
        ? GameConstants.portraitMaxHandW
        : GameConstants.portraitMaxHandH;
    final steps = math.max(0, total - 1);
    final rawSpan = steps * GameConstants.cardSpace;
    final gap = rawSpan > maxSpan && steps > 0
        ? maxSpan / steps
        : GameConstants.cardSpace;
    final actualSpan = steps * gap;

    final double rotationTurns = switch (layout.direction) {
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
      final offsetAlong = -actualSpan / 2 + i * gap;
      final center = isHorizontal
          ? Offset(layout.center.dx + offsetAlong, layout.center.dy)
          : Offset(layout.center.dx, layout.center.dy + offsetAlong);

      final isHumanInteractive = player.isHuman &&
          (playableIds.contains(card.id) || isCharityHumanSelecting);

      widgets.add(
        _buildTableCard(
          card: card,
          center: center,
          rotationTurns: rotationTurns,
          faceUp: revealFaceUp,
          highlighted: isHumanInteractive,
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
    required CardModel card,
    required Offset center,
    required double rotationTurns,
    required bool faceUp,
    required bool highlighted,
    required bool eliminated,
    VoidCallback? onTap,
  }) {
    return AnimatedPositioned(
      key: ValueKey('card_${card.id}'),
      duration: const Duration(milliseconds: GameConstants.cardMoveMs),
      curve: Curves.easeOutCubic,
      left: center.dx - GameConstants.cardWidth / 2,
      top: center.dy - GameConstants.cardHeight / 2,
      child: RepaintBoundary(
        child: AnimatedRotation(
          turns: rotationTurns,
          duration: const Duration(milliseconds: GameConstants.cardMoveMs),
          curve: Curves.easeOutCubic,
          child: UnoCardWidget(
            card: card,
            faceUp: faceUp,
            highlighted: highlighted,
            eliminated: eliminated,
            onTap: onTap,
          ),
        ),
      ),
    );
  }

  List<_SeatLayout> _seatLayoutsFor(int count, double w, double h) {
    final bottom = _SeatLayout(Offset(w / 2, h * 0.84), SeatDirection.bottom);
    final top = _SeatLayout(Offset(w / 2, h * 0.16), SeatDirection.top);
    final left = _SeatLayout(Offset(w * 0.17, h / 2), SeatDirection.left);
    final right = _SeatLayout(Offset(w * 0.83, h / 2), SeatDirection.right);
    if (count == 2) return [bottom, top];
    if (count == 3) return [bottom, left, top];
    return [bottom, left, top, right];
  }
}

class _SeatLayout {
  const _SeatLayout(this.center, this.direction);
  final Offset center;
  final SeatDirection direction;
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
            width: 70,
            height: 70,
          ),
          if (widget.isFrozen)
            Image.asset(
              'assets/images/item_frozen.png',
              width: 35,
              height: 44,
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
    const width = 56.0;
    const height = 28.0;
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
            style: UnoTheme.textStyle(fontSize: 18),
          ),
        ),
      ),
    );
  }
}
