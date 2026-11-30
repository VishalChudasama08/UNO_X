import 'package:flutter/material.dart';

import '../../engine/uno_x_engine.dart';
import '../cards/human_hand_widget.dart';
import '../controllers/game_session_controller.dart';
import '../overlays/classic_round_summary_overlay.dart';
import '../overlays/last_chance_decision_overlay.dart';
import '../overlays/normal_draw_decision_overlay.dart';
import '../overlays/pause_menu_overlay.dart';
import '../overlays/plus_two_challenge_overlay.dart';
import '../overlays/spectator_choice_overlay.dart';
import '../overlays/wild_colour_overlay.dart';
import '../settings/app_settings.dart';
import '../settings/settings_controller.dart';
import '../table/action_effect_banner.dart';
import '../table/center_table_piles.dart';
import '../table/player_seat_widget.dart';
import '../theme/table_backdrop.dart';
import '../theme/uno_x_theme.dart';

/// Core responsive landscape UNO X gameplay table.
///
/// Renders only safe [PlayerPerspectiveSnapshot] state from [GameSessionController],
/// never duplicates game rules, never exposes CPU difficulty, and keeps all
/// animations lightweight and lifecycle-safe.
class GameplayScreen extends StatefulWidget {
  const GameplayScreen({
    super.key,
    required this.sessionController,
    required this.settingsController,
    required this.onMatchCompleted,
    required this.onExitToMainMenu,
  });

  final GameSessionController sessionController;
  final SettingsController settingsController;
  final void Function(List<PlayerSummary> players, List<String> finishedOrder)
  onMatchCompleted;
  final VoidCallback onExitToMainMenu;

  @override
  State<GameplayScreen> createState() => _GameplayScreenState();
}

class _GameplayScreenState extends State<GameplayScreen>
    with WidgetsBindingObserver {
  bool _navigatedToResults = false;

  GameSessionController get _session => widget.sessionController;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _session.addListener(_onSessionChanged);
    widget.settingsController.addListener(_onSettingsChanged);
    _checkCompletionNavigation();
  }

  @override
  void didUpdateWidget(covariant GameplayScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.sessionController != widget.sessionController) {
      oldWidget.sessionController.removeListener(_onSessionChanged);
      widget.sessionController.addListener(_onSessionChanged);
      _navigatedToResults = false;
      _checkCompletionNavigation();
    }
    if (oldWidget.settingsController != widget.settingsController) {
      oldWidget.settingsController.removeListener(_onSettingsChanged);
      widget.settingsController.addListener(_onSettingsChanged);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      if (!_session.isPaused && !_session.isGameComplete) {
        _session.pauseGame();
      }
    }
  }

  void _onSettingsChanged() {
    _session.updateSettings(widget.settingsController.settings);
  }

  void _onSessionChanged() {
    _checkCompletionNavigation();
  }

  void _checkCompletionNavigation() {
    if (_navigatedToResults || !_session.isGameComplete) return;
    _navigatedToResults = true;
    final players = _session.snapshot.players;
    final order = _session.snapshot.finishedOrder;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      widget.onMatchCompleted(players, order);
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _session.removeListener(_onSessionChanged);
    widget.settingsController.removeListener(_onSettingsChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (_session.isGameComplete) return;
        if (_session.isPaused) {
          _session.resumeGame();
        } else {
          _session.pauseGame();
        }
      },
      child: ListenableBuilder(
        listenable: Listenable.merge([_session, widget.settingsController]),
        builder: (context, _) {
          final settings = widget.settingsController.settings;
          final snap = _session.snapshot;

          final opponents = snap.players
              .where((p) => p.id != snap.viewerPlayerId)
              .toList(growable: false);
          final human = snap.playerSummaryById(snap.viewerPlayerId)!;

          return Scaffold(
            body: TableBackdrop(
              tableTheme: settings.tableTheme,
              child: SafeArea(
                child: Stack(
                  children: [
                    _buildTableBody(
                      context: context,
                      snap: snap,
                      human: human,
                      opponents: opponents,
                      settings: settings,
                    ),

                    // Pulsing UNO / CALL action button (ONLY while open, NO countdown)
                    if (_session.showTemporaryUnoButton)
                      Positioned(
                        right: 18,
                        bottom: 132,
                        child: _PulsingUnoButton(
                          animationsEnabled: settings.animationsEnabled,
                          onPressed: _session.declareUno,
                        ),
                      ),

                    // Center non-blocking special action effect badge (Skip/Reverse/+2/+4/UNO)
                    Positioned(
                      top: 64,
                      left: 24,
                      right: 24,
                      child: Center(
                        child: ActionEffectBanner(
                          feedback: _session.feedback,
                          animationsEnabled: settings.animationsEnabled,
                          speedMultiplier: _session.activeSpeedMultiplier,
                        ),
                      ),
                    ),

                    // Mandatory contextual overlays for human decisions
                    ..._buildDecisionOverlays(snap),

                    if (_session.awaitingSpectatorChoice && !human.isActive)
                      SpectatorChoiceOverlay(
                        humanPosition: human.finishingPosition ?? 1,
                        onWatch: _session.enterSpectatorMode,
                        onLeave: widget.onExitToMainMenu,
                      ),

                    if (_session.isRoundComplete &&
                        _session.lastRoundSummary != null)
                      ClassicRoundSummaryOverlay(
                        summary: _session.lastRoundSummary!,
                        players: snap.players,
                        onNextRound: _session.startNextClassicRound,
                        onMainMenu: widget.onExitToMainMenu,
                      ),

                    if (_session.isPaused)
                      PauseMenuOverlay(
                        onResume: _session.resumeGame,
                        onRestartConfirmed: _session.restartMatch,
                        onMainMenuConfirmed: widget.onExitToMainMenu,
                      ),

                    if (_session.unresolvedRuleMessage != null)
                      _buildUnresolvedRuleDialog(),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTableBody({
    required BuildContext context,
    required PlayerPerspectiveSnapshot snap,
    required PlayerSummary human,
    required List<PlayerSummary> opponents,
    required AppSettings settings,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isPortrait = constraints.maxHeight >= constraints.maxWidth;
        final isCompactHeight = constraints.maxHeight < 380;
        final pileCardHeight = isPortrait
            ? (opponents.length >= 3 ? 96.0 : 108.0)
            : (isCompactHeight ? 78.0 : 94.0);
        final pileCardWidth = pileCardHeight * 0.68;

        return Column(
          children: [
            // Top bar: Pause + Feedback Banner + Mode/Score or Spectator controls
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 2),
              child: Row(
                children: [
                  IconButton(
                    key: const ValueKey('pause_button'),
                    tooltip: 'Pause',
                    onPressed: _session.pauseGame,
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.black.withValues(alpha: 0.28),
                      side: const BorderSide(color: Colors.white24),
                    ),
                    icon: const Icon(Icons.pause_rounded, color: Colors.white),
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: Center(child: _buildFeedbackPill(snap))),
                  if (_session.isSpectatorMode) ...[
                    const SizedBox(width: 8),
                    _buildSpectatorTopBar(),
                  ] else if (_session.isClassicMode) ...[
                    const SizedBox(width: 8),
                    Container(
                      key: const ValueKey('classic_round_score_badge'),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0A1D3B).withValues(alpha: 0.88),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: UnoXTheme.accentGold.withValues(alpha: 0.72),
                        ),
                      ),
                      child: Text(
                        'R${_session.roundNumber} • You: ${_session.cumulativeScores[snap.viewerPlayerId] ?? 0}/${_session.classicGoalPoints ?? 100}',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: UnoXTheme.accentGold,
                        ),
                      ),
                    ),
                  ] else ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0A1D3B).withValues(alpha: 0.75),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.white24),
                      ),
                      child: const Text(
                        'UNO X',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: UnoXTheme.accentTeal,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // Middle table: Opponent seats + Center Draw/Discard piles
            Expanded(
              flex: isPortrait ? 6 : 5,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: isPortrait ? 8 : 14),
                child: _buildArenaLayout(
                  snap: snap,
                  opponents: opponents,
                  animationsEnabled: settings.animationsEnabled,
                  compact: isCompactHeight,
                  isPortrait: isPortrait,
                  pileCardWidth: pileCardWidth,
                  pileCardHeight: pileCardHeight,
                ),
              ),
            ),

            // Error / Invalid move feedback toast (subtle, non-blocking)
            if (_session.errorToast != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Container(
                  key: const ValueKey('error_toast_banner'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: UnoXTheme.cardRedDark.withValues(alpha: 0.92),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _session.errorToast!,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),

            // Bottom area: Spectator speed bar + Human hand or Finished banner
            if (_session.isSpectatorMode)
              _buildSpectatorBottomBar(human)
            else
              Expanded(
                flex: 4,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      _buildHumanStatusRow(snap, human),
                      const SizedBox(height: 4),
                      Expanded(
                        child: HumanHandWidget(
                          key: const ValueKey('human_hand_widget'),
                          cards: snap.viewerHand,
                          selectedCardId: _session.selectedCardId,
                          playableCardIds: _session.playableCardIdsInHand,
                          isHumanTurn: _session.isHumanTurn,
                          animationsEnabled: settings.animationsEnabled,
                          highlightedCardId: _session.lastDrawnAnimationCardId,
                          onSelectCard: _session.selectCard,
                          onPlayCard: _session.playSelectedOrCard,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildArenaLayout({
    required PlayerPerspectiveSnapshot snap,
    required List<PlayerSummary> opponents,
    required bool animationsEnabled,
    required bool compact,
    required bool isPortrait,
    required double pileCardWidth,
    required double pileCardHeight,
  }) {
    final scores = _session.isClassicMode ? _session.cumulativeScores : null;

    Widget seatFor(PlayerSummary p, {bool vertical = false}) => PlayerSeatWidget(
      key: ValueKey('player_seat_${p.id}'),
      player: p,
      isActiveTurn: snap.currentPlayerId == p.id,
      isSkipHighlighted: _session.highlightedSkippedPlayerId == p.id,
      animationsEnabled: animationsEnabled,
      compact: compact,
      verticalCompact: vertical,
      classicScore: scores != null ? (scores[p.id] ?? 0) : null,
    );

    final piles = CenterTablePiles(
      snapshot: snap,
      canDraw: _session.canHumanDraw,
      animationsEnabled: animationsEnabled,
      onDrawTap: _session.drawFromPile,
      onBlockedDrawTap: _session.isHumanTurn
          ? _session.notifyInvalidDrawAttempt
          : null,
      cardWidth: pileCardWidth,
      cardHeight: pileCardHeight,
    );

    if (opponents.length == 1) {
      return Column(
        children: [
          if (isPortrait) const SizedBox(height: 8),
          seatFor(opponents[0]),
          Expanded(child: Center(child: piles)),
        ],
      );
    }

    if (opponents.length == 2) {
      return Column(
        children: [
          if (isPortrait) const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Flexible(child: seatFor(opponents[0])),
              const SizedBox(width: 8),
              Flexible(child: seatFor(opponents[1])),
            ],
          ),
          Expanded(child: Center(child: piles)),
        ],
      );
    }

    // 4-player layout: opponents[0] left, opponents[1] top-center, opponents[2] right
    return Column(
      children: [
        if (isPortrait) const SizedBox(height: 4),
        seatFor(opponents[1]),
        Expanded(
          child: isPortrait
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(child: seatFor(opponents[0], vertical: true)),
                        const SizedBox(width: 6),
                        Flexible(child: seatFor(opponents[2], vertical: true)),
                      ],
                    ),
                    Expanded(child: Center(child: piles)),
                  ],
                )
              : Row(
                  children: [
                    seatFor(opponents[0]),
                    Expanded(child: Center(child: piles)),
                    seatFor(opponents[2]),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _buildFeedbackPill(PlayerPerspectiveSnapshot snap) {
    final fb = _session.feedback;
    final current = snap.currentPlayerId != null
        ? snap.playerSummaryById(snap.currentPlayerId!)
        : null;
    final text =
        fb?.message ??
        (current != null
            ? (current.id == snap.viewerPlayerId
                  ? 'Your Turn'
                  : '${current.name}\'s Turn')
            : '');

    final bgColor = fb?.isPenaltyAlert == true
        ? UnoXTheme.cardRedDark.withValues(alpha: 0.9)
        : fb?.isUnoAlert == true
        ? UnoXTheme.cardRed.withValues(alpha: 0.95)
        : Colors.black.withValues(alpha: 0.35);

    return AnimatedSwitcher(
      duration: _session.activeSpeedMultiplier > 1
          ? const Duration(milliseconds: 100)
          : const Duration(milliseconds: 180),
      child: Container(
        key: ValueKey('feedback_$text'),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white12),
        ),
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _buildHumanStatusRow(
    PlayerPerspectiveSnapshot snap,
    PlayerSummary human,
  ) {
    final isMyTurn = _session.isHumanTurn;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(
          child: Container(
            key: const ValueKey('human_turn_indicator'),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color: isMyTurn
                  ? UnoXTheme.accentGold.withValues(alpha: 0.18)
                  : Colors.white.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isMyTurn ? UnoXTheme.accentGold : Colors.white12,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isMyTurn
                      ? Icons.touch_app_rounded
                      : Icons.hourglass_top_rounded,
                  size: 13,
                  color: isMyTurn
                      ? UnoXTheme.accentGold
                      : UnoXTheme.textSecondary,
                ),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    isMyTurn
                        ? 'Your Turn • Tap a highlighted card to play'
                        : '${snap.playerSummaryById(snap.currentPlayerId ?? '')?.name ?? 'CPU'} thinking...',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: isMyTurn
                          ? UnoXTheme.accentGold
                          : UnoXTheme.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (human.hasDeclaredUno && human.cardCount == 1) ...[
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(
              color: UnoXTheme.cardRed,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              'UNO',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildSpectatorTopBar() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          key: const ValueKey('spectator_badge'),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: UnoXTheme.accentTeal.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: UnoXTheme.accentTeal),
          ),
          child: const Text(
            'SPECTATOR',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w900,
              color: UnoXTheme.accentTeal,
            ),
          ),
        ),
        const SizedBox(width: 8),
        OutlinedButton(
          key: const ValueKey('exit_spectator_button'),
          onPressed: widget.onExitToMainMenu,
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            minimumSize: const Size(48, 40),
            tapTargetSize: MaterialTapTargetSize.padded,
          ),
          child: const Text('EXIT SPECTATOR', style: TextStyle(fontSize: 11)),
        ),
      ],
    );
  }

  Widget _buildSpectatorBottomBar(PlayerSummary human) {
    const speeds = [1.0, 2.0, 3.0, 4.0];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Container(
        key: const ValueKey('spectator_speed_bar'),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFF171E2B),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: UnoXTheme.accentTeal.withValues(alpha: 0.5),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'You finished #${human.finishingPosition ?? 1} • Watching remaining CPUs',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Wrap(
              spacing: 6,
              children: [
                for (final s in speeds)
                  ChoiceChip(
                    key: ValueKey('spectator_speed_${s.toInt()}x'),
                    label: Text('${s.toInt()}×'),
                    selected: _session.spectatorSpeed == s,
                    onSelected: (_) => _session.setSpectatorSpeed(s),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildDecisionOverlays(PlayerPerspectiveSnapshot snap) {
    if (!_session.isHumanTurn) return const [];

    switch (snap.phase) {
      case GamePhase.awaitingWildColour:
        return [
          WildColourOverlay(
            isWildDrawFour: snap.pendingWildDrawFour,
            onSelectColour: _session.chooseWildColour,
          ),
        ];

      case GamePhase.awaitingNormalDrawDecision:
        final drawnId = snap.pendingNormalDrawnCardId;
        if (drawnId == null) return const [];
        final drawnCard = snap.viewerHand.firstWhere((c) => c.id == drawnId);
        return [
          NormalDrawDecisionOverlay(
            drawnCard: drawnCard,
            allowKeep: !_session.isClassicMode,
            onPlayDrawnCard: _session.playNewlyDrawnCard,
            onKeepDrawnCard: _session.keepNewlyDrawnCard,
          ),
        ];

      case GamePhase.awaitingPlusTwoDecision:
        final heldPlusTwos = snap.viewerHand
            .where((c) => c.type == CardType.drawTwo)
            .toList(growable: false);
        return [
          PlusTwoChallengeOverlay(
            accumulatedPenalty: snap.pendingPlusTwoPenalty,
            heldPlusTwoCards: heldPlusTwos,
            onPlayHeldPlusTwo: _session.playSelectedOrCard,
            onAcceptPenalty: _session.acceptPlusTwoPenalty,
            onLastChanceDraw: _session.takeLastChanceDraw,
          ),
        ];

      case GamePhase.awaitingLastChancePlusTwoDecision:
        final drawnPlusTwo = snap.pendingLastChanceCard;
        if (drawnPlusTwo == null) return const [];
        return [
          LastChanceDecisionOverlay(
            drawnPlusTwo: drawnPlusTwo,
            accumulatedPenalty: snap.pendingPlusTwoPenalty,
            onPlayDrawnPlusTwo: _session.playLastChancePlusTwo,
            onKeepDrawnPlusTwo: _session.keepLastChancePlusTwo,
          ),
        ];

      case GamePhase.awaitingPlayerAction:
      case GamePhase.roundComplete:
      case GamePhase.gameComplete:
        return const [];
    }
  }

  Widget _buildUnresolvedRuleDialog() {
    return Positioned.fill(
      child: Container(
        color: Colors.black.withValues(alpha: 0.72),
        alignment: Alignment.center,
        padding: const EdgeInsets.all(20),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Material(
            color: const Color(0xFF19212E),
            borderRadius: BorderRadius.circular(18),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Insufficient Cards for Penalty',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: UnoXTheme.accentGold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _session.unresolvedRuleMessage!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: UnoXTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: widget.onExitToMainMenu,
                          child: const Text('Main Menu'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _session.restartMatch,
                          child: const Text('Restart'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PulsingUnoButton extends StatefulWidget {
  const _PulsingUnoButton({
    required this.animationsEnabled,
    required this.onPressed,
  });

  final bool animationsEnabled;
  final VoidCallback onPressed;

  @override
  State<_PulsingUnoButton> createState() => _PulsingUnoButtonState();
}

class _PulsingUnoButtonState extends State<_PulsingUnoButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    if (widget.animationsEnabled) {
      _controller.forward(from: 0.0);
    }
  }

  @override
  void didUpdateWidget(covariant _PulsingUnoButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animationsEnabled &&
        !oldWidget.animationsEnabled &&
        !_controller.isAnimating) {
      _controller.forward(from: 0.0);
    } else if (!widget.animationsEnabled && _controller.isAnimating) {
      _controller.stop();
      _controller.value = 0.0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final wave = widget.animationsEnabled
            ? (1.0 - (2 * (_controller.value * 3 % 1.0) - 1.0).abs())
            : 0.0;
        final scale = widget.animationsEnabled ? 1.0 + wave * 0.08 : 1.0;
        return Transform.scale(scale: scale, child: child);
      },
      child: ElevatedButton.icon(
        key: const ValueKey('uno_declare_button'),
        onPressed: widget.onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: UnoXTheme.cardRed,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
            side: const BorderSide(color: UnoXTheme.accentGold, width: 2.0),
          ),
          elevation: 10,
        ),
        icon: const Icon(Icons.campaign_rounded),
        label: const Text(
          'UNO!',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.0,
          ),
        ),
      ),
    );
  }
}
