import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/configuration/game_config.dart';
import '../../core/constants/game_constants.dart';
import '../../core/theme/uno_theme.dart';
import '../../engine/models/card_model.dart';
import '../cards/uno_card_widget.dart';

/// Faithful recreation of `uno_vertical` `'options'` page (Pages 1, 2, and Tutorial Page 3).
class OptionsScreen extends StatefulWidget {
  const OptionsScreen({
    super.key,
    required this.config,
    required this.onConfigChanged,
    required this.onButtonSound,
    required this.onFlipSound,
    required this.onStartGame,
  });

  final GameConfig config;
  final ValueChanged<GameConfig> onConfigChanged;
  final VoidCallback onButtonSound;
  final VoidCallback onFlipSound;
  final VoidCallback onStartGame;

  @override
  State<OptionsScreen> createState() => _OptionsScreenState();
}

class _OptionsScreenState extends State<OptionsScreen> {
  int _page = 1; // 1 = Settings, 2 = Theme preview, 3 = Tutorial
  int _lastOptionPage = 1;
  int _tutorialPage = 1;
  late CardModel _previewCard;
  bool _previewFaceUp = false;
  Timer? _previewFlipTimer;

  @override
  void initState() {
    super.initState();
    _pickRandomPreviewCard();
  }

  @override
  void dispose() {
    _previewFlipTimer?.cancel();
    super.dispose();
  }

  void _pickRandomPreviewCard() {
    final deck = CardModel.buildStandardDeck(widget.config.mode);
    _previewCard = deck[Random().nextInt(deck.length)];
  }

  void _goToPage(int page) {
    _previewFlipTimer?.cancel();
    setState(() {
      if (page == 1 || page == 2) {
        _lastOptionPage = page;
      }
      _page = page;
      if (page == 2) {
        _previewFaceUp = false;
        _pickRandomPreviewCard();
      }
    });
    if (page == 2) {
      _previewFlipTimer = Timer(const Duration(milliseconds: 200), () {
        if (!mounted || _page != 2) return;
        widget.onFlipSound();
        setState(() => _previewFaceUp = true);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    const cx = GameConstants.portraitStageW / 2;
    const cy = GameConstants.portraitStageH / 2;

    return SizedBox.expand(
      child: Stack(
        fit: StackFit.expand,
        clipBehavior: Clip.none,
        children: [
          // Centered item_options.png (562x484)
          Positioned(
            left: cx - 281,
            top: cy - 242,
            child: Image.asset(
              'assets/images/item_options.png',
              width: 562,
              height: 484,
            ),
          ),
          if (_page == 1) ..._buildPage1(cx, cy),
          if (_page == 2) ..._buildPage2(cx, cy),
          if (_page == 3) ..._buildPage3(cx, cy),
        ],
      ),
    );
  }

  List<Widget> _buildPage1(double cx, double cy) {
    return [
      _centeredText(
        cx: cx,
        cy: cy - 178,
        text: 'OPTIONS',
        fontSize: 60,
      ),
      ..._stepperRow(
        cx: cx,
        cy: cy - 90,
        label: '${widget.config.playerCount} PLAYERS',
        onLeft: () {
          widget.onButtonSound();
          final next = max(
            GameConstants.minPlayers,
            widget.config.playerCount - 1,
          );
          widget.onConfigChanged(widget.config.copyWith(playerCount: next));
        },
        onRight: () {
          widget.onButtonSound();
          final next = min(
            GameConstants.maxPlayers,
            widget.config.playerCount + 1,
          );
          widget.onConfigChanged(widget.config.copyWith(playerCount: next));
        },
      ),
      ..._stepperRow(
        cx: cx,
        cy: cy - 5,
        label: 'GOAL ${widget.config.goalPoints}PTS',
        onLeft: () {
          widget.onButtonSound();
          final next = max(0, widget.config.goalPointIndex - 1);
          widget.onConfigChanged(widget.config.copyWith(goalPointIndex: next));
        },
        onRight: () {
          widget.onButtonSound();
          final next = min(
            GameConstants.goalPointOptions.length - 1,
            widget.config.goalPointIndex + 1,
          );
          widget.onConfigChanged(widget.config.copyWith(goalPointIndex: next));
        },
      ),
      ..._stepperRow(
        cx: cx,
        cy: cy + 80,
        label: widget.config.mode.label,
        onLeft: () {
          widget.onButtonSound();
          widget.onConfigChanged(
            widget.config.copyWith(mode: GameMode.classic),
          );
        },
        onRight: () {
          widget.onButtonSound();
          widget.onConfigChanged(
            widget.config.copyWith(mode: GameMode.special),
          );
        },
      ),
      // buttonNext (-50, +180) and buttonTutorial (+140, +180)
      Positioned(
        left: cx - 50 - 126.5,
        top: cy + 180 - 39,
        child: GestureDetector(
          onTap: () {
            widget.onButtonSound();
            _goToPage(2);
          },
          child: Image.asset('assets/images/button_next.png', width: 253, height: 78),
        ),
      ),
      Positioned(
        left: cx + 140 - 51.5,
        top: cy + 180 - 39,
        child: GestureDetector(
          onTap: () {
            widget.onButtonSound();
            _goToPage(3);
          },
          child: Image.asset('assets/images/button_tutorial.png', width: 103, height: 78),
        ),
      ),
    ];
  }

  List<Widget> _buildPage2(double cx, double cy) {
    return [
      _centeredText(
        cx: cx,
        cy: cy - 178,
        text: 'OPTIONS',
        fontSize: 60,
      ),
      // Theme card preview at 1.3x scale (130x195)
      Positioned(
        left: cx - 65,
        top: cy - 97.5,
        child: UnoCardWidget(
          card: _previewCard,
          faceUp: _previewFaceUp,
          showShadow: false,
          width: GameConstants.cardWidth * 1.3,
          height: GameConstants.cardHeight * 1.3,
        ),
      ),
      // Theme L/R arrows at x = +-120
      Positioned(
        left: cx - 120 - 29,
        top: cy - 29,
        child: GestureDetector(
          onTap: () {
            widget.onButtonSound();
          },
          child: Image.asset('assets/images/button_arrow_left.png', width: 58, height: 58),
        ),
      ),
      Positioned(
        left: cx + 120 - 28.5,
        top: cy - 29,
        child: GestureDetector(
          onTap: () {
            widget.onButtonSound();
          },
          child: Image.asset('assets/images/button_arrow_right.png', width: 57, height: 58),
        ),
      ),
      // buttonStart (-50, +180) and buttonTutorial (+140, +180)
      Positioned(
        left: cx - 50 - 126.5,
        top: cy + 180 - 39,
        child: GestureDetector(
          onTap: () {
            widget.onButtonSound();
            widget.onStartGame();
          },
          child: Image.asset('assets/images/button_start.png', width: 253, height: 78),
        ),
      ),
      Positioned(
        left: cx + 140 - 51.5,
        top: cy + 180 - 39,
        child: GestureDetector(
          onTap: () {
            widget.onButtonSound();
            _goToPage(3);
          },
          child: Image.asset('assets/images/button_tutorial.png', width: 103, height: 78),
        ),
      ),
    ];
  }

  List<Widget> _buildPage3(double cx, double cy) {
    return [
      Positioned(
        left: cx - 220,
        top: cy - 190,
        child: Text(
          'HOW TO PLAY?',
          style: UnoTheme.textStyle(fontSize: 40),
        ),
      ),
      Positioned(
        right: cx - 220,
        top: cy - 190,
        child: Text(
          '$_tutorialPage/${GameConstants.totalTutorialPages}',
          style: UnoTheme.textStyle(fontSize: 40),
        ),
      ),
      Positioned(
        left: cx - 235,
        top: cy - 125,
        width: 470,
        height: 255,
        child: Center(
          child: Image.asset(
            'assets/images/tutorial/item_tutorial_$_tutorialPage.png',
            fit: BoxFit.contain,
          ),
        ),
      ),
      if (_tutorialPage > 1)
        Positioned(
          left: cx - 255 - 29,
          top: cy - 29,
          child: GestureDetector(
            onTap: () {
              widget.onButtonSound();
              setState(() => _tutorialPage--);
            },
            child: Image.asset('assets/images/button_arrow_left.png', width: 58, height: 58),
          ),
        ),
      if (_tutorialPage < GameConstants.totalTutorialPages)
        Positioned(
          left: cx + 255 - 28.5,
          top: cy - 29,
          child: GestureDetector(
            onTap: () {
              widget.onButtonSound();
              setState(() => _tutorialPage++);
            },
            child: Image.asset('assets/images/button_arrow_right.png', width: 57, height: 58),
          ),
        ),
      Positioned(
        left: cx - 126.5,
        top: cy + 180 - 38.5,
        child: GestureDetector(
          onTap: () {
            widget.onButtonSound();
            _goToPage(_lastOptionPage);
          },
          child: Image.asset('assets/images/button_back.png', width: 253, height: 77),
        ),
      ),
    ];
  }

  List<Widget> _stepperRow({
    required double cx,
    required double cy,
    required String label,
    required VoidCallback onLeft,
    required VoidCallback onRight,
  }) {
    return [
      Positioned(
        left: cx - 145.5,
        top: cy - 30.5,
        width: 291,
        height: 61,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Image.asset('assets/images/item_number.png', width: 291, height: 61),
            Text(
              label,
              style: UnoTheme.textStyle(
                fontSize: 28,
                color: UnoTheme.backdropBlue,
              ),
            ),
          ],
        ),
      ),
      Positioned(
        left: cx - 190 - 29,
        top: cy - 29,
        child: GestureDetector(
          onTap: onLeft,
          child: Image.asset('assets/images/button_arrow_left.png', width: 58, height: 58),
        ),
      ),
      Positioned(
        left: cx + 190 - 28.5,
        top: cy - 29,
        child: GestureDetector(
          onTap: onRight,
          child: Image.asset('assets/images/button_arrow_right.png', width: 57, height: 58),
        ),
      ),
    ];
  }

  Widget _centeredText({
    required double cx,
    required double cy,
    required String text,
    required double fontSize,
  }) {
    return Positioned(
      left: 0,
      right: 0,
      top: cy - fontSize * 0.6,
      child: Center(
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: UnoTheme.textStyle(fontSize: fontSize),
        ),
      ),
    );
  }
}
