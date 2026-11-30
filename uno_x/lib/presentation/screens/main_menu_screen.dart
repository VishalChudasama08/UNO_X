import 'package:flutter/material.dart';

import '../settings/app_settings.dart';
import '../theme/table_backdrop.dart';
import '../theme/uno_x_theme.dart';

/// Portrait-first Main Menu offering Play, How to Play, and Settings inside a
/// native Cobalt card panel inspired by the reference visual system.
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
    final panel = UnoXTheme.surfacePanel(tableTheme);

    return Scaffold(
      body: TableBackdrop(
        tableTheme: tableTheme,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(22, 24, 22, 22),
                  decoration: BoxDecoration(
                    color: panel.withValues(alpha: 0.92),
                    borderRadius: BorderRadius.circular(UnoXTheme.panelRadius),
                    border: Border.all(
                      color: UnoXTheme.panelBorderLight.withValues(alpha: 0.5),
                      width: 1.8,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.45),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'UNO X',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(
                              fontSize: 36,
                              color: UnoXTheme.accentGold,
                              letterSpacing: 2.0,
                            ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Classic 108 & UNO-X 116 • Offline Arena',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: UnoXTheme.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 22),
                      ElevatedButton.icon(
                        key: const ValueKey('menu_play_button'),
                        onPressed: onPlay,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(26),
                          ),
                        ),
                        icon: const Icon(Icons.style_rounded, size: 22),
                        label: const Text(
                          'PLAY MATCH',
                          style: TextStyle(fontSize: 16, letterSpacing: 0.6),
                        ),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        key: const ValueKey('menu_how_to_play_button'),
                        onPressed: onHowToPlay,
                        style: OutlinedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(22),
                          ),
                        ),
                        icon: const Icon(Icons.menu_book_rounded),
                        label: const Text('How to Play'),
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        key: const ValueKey('menu_settings_button'),
                        onPressed: onSettings,
                        style: OutlinedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(22),
                          ),
                        ),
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
      ),
    );
  }
}
