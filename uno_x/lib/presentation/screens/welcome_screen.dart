import 'package:flutter/material.dart';

import '../../engine/uno_x_engine.dart';
import '../cards/uno_card_widget.dart';
import '../settings/app_settings.dart';
import '../theme/uno_x_theme.dart';

/// Opening splash/welcome screen with restrained card-fan entrance and
/// prominent PLAY CTA.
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
          ? const Duration(milliseconds: 500)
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

  @override
  Widget build(BuildContext context) {
    final bg = UnoXTheme.tableBackground(widget.tableTheme);
    final glow = UnoXTheme.tableCenterGlow(widget.tableTheme);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 1.1,
            colors: [glow, bg],
          ),
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fade,
            child: SlideTransition(
              position: _slide,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 28,
                    vertical: 16,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Signature 4-card miniature visual fan
                      SizedBox(
                        width: 170,
                        height: 120,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Transform.translate(
                              offset: const Offset(-42, 8),
                              child: Transform.rotate(
                                angle: -0.22,
                                child: UnoCardWidget(
                                  card: UnoCard(
                                    id: 'welcome_r',
                                    type: CardType.number,
                                    colour: CardColour.red,
                                    number: 7,
                                  ),
                                  width: 62,
                                  height: 92,
                                ),
                              ),
                            ),
                            Transform.translate(
                              offset: const Offset(-14, -4),
                              child: Transform.rotate(
                                angle: -0.07,
                                child: UnoCardWidget(
                                  card: UnoCard(
                                    id: 'welcome_b',
                                    type: CardType.drawTwo,
                                    colour: CardColour.blue,
                                  ),
                                  width: 62,
                                  height: 92,
                                ),
                              ),
                            ),
                            Transform.translate(
                              offset: const Offset(16, -2),
                              child: Transform.rotate(
                                angle: 0.09,
                                child: UnoCardWidget(
                                  card: UnoCard(
                                    id: 'welcome_g',
                                    type: CardType.skipEveryone,
                                    colour: CardColour.green,
                                  ),
                                  width: 62,
                                  height: 92,
                                ),
                              ),
                            ),
                            Transform.translate(
                              offset: const Offset(44, 10),
                              child: Transform.rotate(
                                angle: 0.24,
                                child: UnoCardWidget(
                                  card: UnoCard(
                                    id: 'welcome_w',
                                    type: CardType.wildDrawFour,
                                  ),
                                  width: 62,
                                  height: 92,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 36),
                      Flexible(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'UNO X',
                              style: Theme.of(context).textTheme.headlineMedium
                                  ?.copyWith(
                                    fontSize: 44,
                                    color: UnoXTheme.accentGold,
                                    letterSpacing: 2.0,
                                  ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Offline Custom Card Table • 2–4 Players',
                              style: TextStyle(
                                fontSize: 13.5,
                                color: UnoXTheme.textSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 22),
                            ElevatedButton.icon(
                              key: const ValueKey('welcome_play_button'),
                              onPressed: widget.onPlayPressed,
                              icon: const Icon(Icons.play_arrow_rounded),
                              label: const Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 2,
                                ),
                                child: Text(
                                  'PLAY',
                                  style: TextStyle(fontSize: 16),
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
            ),
          ),
        ),
      ),
    );
  }
}
