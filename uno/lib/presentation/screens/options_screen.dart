import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/configuration/game_config.dart';
import '../../core/constants/game_constants.dart';
import '../../core/theme/uno_theme.dart';

/// Game Setup (Page 1), Mode Selection (Page 2), and Mode-Specific How to Play (Page 3).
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
  State<OptionsScreen> createState() => OptionsScreenState();
}

class OptionsScreenState extends State<OptionsScreen> {
  int _page = 1; // 1 = Players & Goal, 2 = Mode Selection, 3 = How to Play
  int _lastOptionPage = 2;
  int _tutorialPage = 1;
  bool _unoXNotice = false;

  /// Handles Android system Back step-by-step across Options & Tutorial pages.
  bool handleBack() {
    if (_page == 3) {
      widget.onButtonSound();
      _goToPage(_lastOptionPage);
      return true;
    }
    if (_page == 2) {
      widget.onButtonSound();
      _goToPage(1);
      return true;
    }
    return false;
  }

  int get _tutorialMaxPages => switch (widget.config.mode) {
        GameMode.classic => 10,
        GameMode.special => GameConstants.totalTutorialPages,
        GameMode.unoX => 1,
      };

  void _goToPage(int page) {
    setState(() {
      if (page == 1 || page == 2) {
        _lastOptionPage = page;
        _unoXNotice = false;
      }
      if (page == 3) {
        _tutorialPage = _tutorialPage.clamp(1, _tutorialMaxPages);
      }
      _page = page;
    });
  }

  void _cycleMode(int delta) {
    widget.onButtonSound();
    final values = GameMode.values;
    final nextIndex =
        (widget.config.mode.index + delta + values.length) % values.length;
    setState(() {
      _unoXNotice = false;
      _tutorialPage = 1;
    });
    widget.onConfigChanged(widget.config.copyWith(mode: values[nextIndex]));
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
        cy: cy - 58,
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
        cy: cy + 42,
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
      // Centered NEXT button
      Positioned(
        left: cx - 126.5,
        top: cy + 180 - 39,
        child: GestureDetector(
          onTap: () {
            widget.onButtonSound();
            _goToPage(2);
          },
          child: Image.asset('assets/images/button_next.png', width: 253, height: 78),
        ),
      ),
    ];
  }

  List<Widget> _buildPage2(double cx, double cy) {
    final isUnoX = widget.config.mode == GameMode.unoX;
    return [
      _centeredText(
        cx: cx,
        cy: cy - 178,
        text: 'OPTIONS',
        fontSize: 60,
      ),
      ..._stepperRow(
        cx: cx,
        cy: cy - 12,
        label: widget.config.mode.label,
        onLeft: () => _cycleMode(-1),
        onRight: () => _cycleMode(1),
      ),
      if (isUnoX)
        Positioned(
          left: cx - 220,
          right: cx - 220,
          top: cy + 46,
          child: Center(
            child: Text(
              _unoXNotice ? 'UNO X MODE COMING SOON!' : 'COMING SOON',
              style: UnoTheme.textStyle(
                fontSize: 22,
                color: UnoTheme.highlightOrange,
              ),
            ),
          ),
        ),
      // buttonStart (-50, +180) and buttonTutorial (+140, +180)
      Positioned(
        left: cx - 50 - 126.5,
        top: cy + 180 - 39,
        child: GestureDetector(
          onTap: () {
            widget.onButtonSound();
            if (isUnoX) {
              setState(() => _unoXNotice = true);
              return;
            }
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
    final maxPages = _tutorialMaxPages;
    final page = _tutorialPage.clamp(1, maxPages);
    final isUnoX = widget.config.mode == GameMode.unoX;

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
          isUnoX ? 'UNO X' : '$page/$maxPages',
          style: UnoTheme.textStyle(fontSize: 40),
        ),
      ),
      Positioned(
        left: cx - 235,
        top: cy - 125,
        width: 470,
        height: 255,
        child: Center(
          child: isUnoX
              ? Text(
                  'UNO X RULES\nCOMING SOON',
                  textAlign: TextAlign.center,
                  style: UnoTheme.textStyle(
                    fontSize: 34,
                    color: UnoTheme.highlightOrange,
                    height: 1.3,
                  ),
                )
              : Image.asset(
                  'assets/images/tutorial/item_tutorial_$page.png',
                  fit: BoxFit.contain,
                ),
        ),
      ),
      if (!isUnoX && page > 1)
        Positioned(
          left: cx - 255 - 29,
          top: cy - 29,
          child: GestureDetector(
            onTap: () {
              widget.onButtonSound();
              setState(() => _tutorialPage = page - 1);
            },
            child: Image.asset('assets/images/button_arrow_left.png', width: 58, height: 58),
          ),
        ),
      if (!isUnoX && page < maxPages)
        Positioned(
          left: cx + 255 - 28.5,
          top: cy - 29,
          child: GestureDetector(
            onTap: () {
              widget.onButtonSound();
              setState(() => _tutorialPage = page + 1);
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
