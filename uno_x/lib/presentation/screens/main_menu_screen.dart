import 'package:flutter/material.dart';

import '../settings/app_settings.dart';
import '../theme/uno_x_theme.dart';

/// Clean landscape Main Menu offering Play, How to Play, and Settings.
class MainMenuScreen extends StatelessWidget {
  const MainMenuScreen({
    super.key,
    required this.tableTheme,
    required this.onPlay,
    required this.onHowToPlay,
    required this.onSettings,
  });

  final AppTableTheme tableTheme;
  final VoidCallback onPlay;
  final VoidCallback onHowToPlay;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    final bg = UnoXTheme.tableBackground(tableTheme);
    final glow = UnoXTheme.tableCenterGlow(tableTheme);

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
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'UNO X',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(
                            fontSize: 34,
                            color: UnoXTheme.accentGold,
                            letterSpacing: 1.8,
                          ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Single-Device Offline Match',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: UnoXTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 22),
                    ElevatedButton.icon(
                      key: const ValueKey('menu_play_button'),
                      onPressed: onPlay,
                      icon: const Icon(Icons.style_rounded),
                      label: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 4),
                        child: Text('Play', style: TextStyle(fontSize: 16)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      key: const ValueKey('menu_how_to_play_button'),
                      onPressed: onHowToPlay,
                      icon: const Icon(Icons.menu_book_rounded),
                      label: const Text('How to Play'),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      key: const ValueKey('menu_settings_button'),
                      onPressed: onSettings,
                      icon: const Icon(Icons.settings_rounded),
                      label: const Text('Settings'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
