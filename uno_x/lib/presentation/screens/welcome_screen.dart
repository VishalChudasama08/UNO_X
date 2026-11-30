import 'package:flutter/material.dart';

import '../../engine/uno_x_engine.dart';
import '../cards/uno_card_widget.dart';
import '../settings/app_settings.dart';
import '../theme/table_backdrop.dart';
import '../theme/uno_x_theme.dart';

/// Portrait-first Welcome screen featuring UNO X's native-painted title emblem,
/// glossy card fan, and prominent PLAY CTA (adapts cleanly to landscape too).
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({
    super.key,
    required this.tableTheme,
    required this.animationsEnabled,
    required this.onPlayPressed,
  });

  final AppTableTheme tableTheme;
  final bool animationsEnabled;
  final VoidCallback onPlayPressed;

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.animationsEnabled
          ? const Duration(milliseconds: 520)
          : Duration.zero,
    );
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _buildCardFan({required double cardWidth}) {
    final cardHeight = cardWidth * 1.48;
    return SizedBox(
      width: cardWidth * 3.1,
      height: cardHeight * 1.25,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          Transform.translate(
            offset: Offset(-cardWidth * 0.72, 10),
            child: Transform.rotate(
              angle: -0.24,
              child: UnoCardWidget(
                card: UnoCard(
                  id: 'welcome_r',
                  type: CardType.number,
                  colour: CardColour.red,
                  number: 7,
                ),
                width: cardWidth,
                height: cardHeight,
              ),
            ),
          ),
          Transform.translate(
            offset: Offset(-cardWidth * 0.24, -4),
            child: Transform.rotate(
              angle: -0.08,
              child: UnoCardWidget(
                card: UnoCard(
                  id: 'welcome_b',
                  type: CardType.drawTwo,
                  colour: CardColour.blue,
                ),
                width: cardWidth,
                height: cardHeight,
              ),
            ),
          ),
          Transform.translate(
            offset: Offset(cardWidth * 0.24, -4),
            child: Transform.rotate(
              angle: 0.08,
              child: UnoCardWidget(
                card: UnoCard(
                  id: 'welcome_g',
                  type: CardType.skipEveryone,
                  colour: CardColour.green,
                ),
                width: cardWidth,
                height: cardHeight,
              ),
            ),
          ),
          Transform.translate(
            offset: Offset(cardWidth * 0.72, 10),
            child: Transform.rotate(
              angle: 0.24,
              child: UnoCardWidget(
                card: UnoCard(
                  id: 'welcome_w',
                  type: CardType.wildDrawFour,
                ),
                width: cardWidth,
                height: cardHeight,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTitleCrest({bool centered = true}) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: centered
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        // Native badge crest recreating Candidate A warm ribbon + bold title
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFFFA928), Color(0xFFE06C00)],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.35),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: const Text(
            'CLASSIC & CUSTOM MODES',
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.1,
              color: Color(0xFF1A1100),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'UNO X',
          style: TextStyle(
            fontSize: centered ? 54 : 46,
            fontWeight: FontWeight.w900,
            color: UnoXTheme.accentGold,
            letterSpacing: 2.5,
            height: 1.0,
            shadows: const [
              Shadow(
                color: Color(0xAA000E24),
                offset: Offset(0, 4),
                blurRadius: 10,
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Offline Single-Device Card Arena • 2–4 Players',
          textAlign: centered ? TextAlign.center : TextAlign.start,
          style: const TextStyle(
            fontSize: 13.5,
            color: UnoXTheme.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 22),
        ElevatedButton.icon(
          key: const ValueKey('welcome_play_button'),
          onPressed: widget.onPlayPressed,
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 34, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
          ),
          icon: const Icon(Icons.play_arrow_rounded, size: 26),
          label: const Text(
            'PLAY',
            style: TextStyle(fontSize: 18, letterSpacing: 1.2),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: TableBackdrop(
        tableTheme: widget.tableTheme,
        child: SafeArea(
          child: FadeTransition(
            opacity: _fade,
            child: SlideTransition(
              position: _slide,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isPortrait =
                      constraints.maxHeight >= constraints.maxWidth;
                  return Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 20,
                      ),
                      child: isPortrait
                          ? Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _buildCardFan(cardWidth: 74),
                                const SizedBox(height: 28),
                                _buildTitleCrest(centered: true),
                              ],
                            )
                          : Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _buildCardFan(cardWidth: 62),
                                const SizedBox(width: 34),
                                Flexible(
                                  child: _buildTitleCrest(centered: false),
                                ),
                              ],
                            ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
