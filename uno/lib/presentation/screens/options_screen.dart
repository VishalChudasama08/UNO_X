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
  bool _cpuExpanded = false;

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
          widget.onConfigChanged(widget.config.withPlayerCount(next));
        },
        onRight: () {
          widget.onButtonSound();
          final next = min(
            GameConstants.maxPlayers,
            widget.config.playerCount + 1,
          );
          widget.onConfigChanged(widget.config.withPlayerCount(next));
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
    final modeCy = _cpuExpanded ? cy - 92 : cy - 52;
    return [
      _centeredText(
        cx: cx,
        cy: cy - 178,
        text: 'OPTIONS',
        fontSize: 60,
      ),
      ..._stepperRow(
        cx: cx,
        cy: modeCy,
        label: widget.config.mode.label,
        onLeft: () => _cycleMode(-1),
        onRight: () => _cycleMode(1),
      ),
      if (isUnoX)
        Positioned(
          left: cx - 218,
          right: cx - 218,
          top: _cpuExpanded ? cy - 56 : cy + 74,
          child: Center(
            child: Text(
              _unoXNotice ? 'UNO X MODE COMING SOON!' : 'COMING SOON',
              style: UnoTheme.textStyle(
                fontSize: _cpuExpanded ? 15 : 21,
                color: UnoTheme.highlightOrange,
              ),
            ),
          ),
        ),
      _buildCpuIntelligenceSection(cx, cy),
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
          child: ColorFiltered(
            colorFilter: isUnoX
                ? const ColorFilter.mode(Color(0x9904214D), BlendMode.srcATop)
                : const ColorFilter.mode(Colors.transparent, BlendMode.dst),
            child: Image.asset(
              'assets/images/button_start.png',
              width: 253,
              height: 78,
            ),
          ),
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

  Widget _buildCpuIntelligenceSection(double cx, double cy) {
    final intelligences = widget.config.normalizedCpuIntelligences;
    final avgPercent = intelligences.isEmpty
        ? GameConfig.defaultCpuIntelligence
        : (intelligences.reduce((a, b) => a + b) / intelligences.length)
            .round();

    void toggleExpanded() {
      widget.onButtonSound();
      setState(() => _cpuExpanded = !_cpuExpanded);
    }

    if (!_cpuExpanded) {
      return Positioned(
        left: cx - 218,
        top: cy + 8,
        width: 436,
        height: 52,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            key: const ValueKey('cpu_intelligence_toggle'),
            borderRadius: BorderRadius.circular(14),
            onTap: toggleExpanded,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: UnoTheme.panelDarkBlue.withValues(alpha: 0.92),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white70, width: 2),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'CPU INTELLIGENCE',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: UnoTheme.textStyle(fontSize: 20),
                    ),
                  ),
                  Text(
                    'AVG $avgPercent%',
                    style: UnoTheme.textStyle(
                      fontSize: 16,
                      color: UnoTheme.highlightOrange,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: Colors.white,
                    size: 28,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Positioned(
      left: cx - 218,
      top: cy - 34,
      width: 436,
      height: 166,
      child: Container(
        key: const ValueKey('cpu_intelligence_panel'),
        decoration: BoxDecoration(
          color: UnoTheme.panelDarkBlue.withValues(alpha: 0.94),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white70, width: 2),
        ),
        child: Column(
          children: [
            Material(
              color: Colors.transparent,
              child: InkWell(
                key: const ValueKey('cpu_intelligence_toggle'),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(12),
                ),
                onTap: toggleExpanded,
                child: SizedBox(
                  height: 36,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'CPU INTELLIGENCE',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: UnoTheme.textStyle(fontSize: 18),
                          ),
                        ),
                        const Icon(
                          Icons.keyboard_arrow_up_rounded,
                          color: Colors.white,
                          size: 26,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const Divider(height: 1, thickness: 1, color: Colors.white24),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < intelligences.length; i++)
                      SizedBox(
                        height: 40,
                        child: Row(
                          children: [
                            SizedBox(
                              width: 96,
                              child: Text(
                                'PLAYER ${i + 2}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: UnoTheme.textStyle(fontSize: 16),
                              ),
                            ),
                            Expanded(
                              child: SliderTheme(
                                data: SliderTheme.of(context).copyWith(
                                  trackHeight: 4.5,
                                  thumbShape: const RoundSliderThumbShape(
                                    enabledThumbRadius: 7.5,
                                  ),
                                  overlayShape: const RoundSliderOverlayShape(
                                    overlayRadius: 13,
                                  ),
                                  activeTrackColor: UnoTheme.highlightOrange,
                                  inactiveTrackColor: Colors.white24,
                                  thumbColor: Colors.white,
                                ),
                                child: Slider(
                                  key: ValueKey('cpu_slider_$i'),
                                  value: intelligences[i].toDouble(),
                                  min: 0,
                                  max: 100,
                                  onChanged: (value) {
                                    widget.onConfigChanged(
                                      widget.config.withCpuIntelligence(
                                        i,
                                        value.round(),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 54,
                              child: Text(
                                '${intelligences[i]}%',
                                key: ValueKey('cpu_value_$i'),
                                textAlign: TextAlign.right,
                                style: UnoTheme.textStyle(
                                  fontSize: 17,
                                  color: UnoTheme.highlightOrange,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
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
