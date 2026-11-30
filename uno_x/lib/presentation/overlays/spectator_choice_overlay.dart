import 'package:flutter/material.dart';

import '../theme/uno_x_theme.dart';

/// Shown when the human finishes while >= 2 CPU opponents continue playing.
/// Forces an explicit WATCH or LEAVE choice rather than entering spectator mode
/// silently.
class SpectatorChoiceOverlay extends StatelessWidget {
  const SpectatorChoiceOverlay({
    super.key,
    required this.humanPosition,
    required this.onWatch,
    required this.onLeave,
  });

  final int humanPosition;
  final VoidCallback onWatch;
  final VoidCallback onLeave;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {},
        child: Container(
          color: Colors.black.withValues(alpha: 0.65),
          alignment: Alignment.center,
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 390),
            child: Material(
              color: const Color(0xFF19212E),
              borderRadius: BorderRadius.circular(UnoXTheme.panelRadius),
              elevation: 14,
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(UnoXTheme.panelRadius),
                  border: Border.all(color: UnoXTheme.accentGold, width: 1.6),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'You Finished #$humanPosition!',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(fontSize: 21, color: UnoXTheme.accentGold),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Remaining CPU opponents are still competing. Watch the rest of the match or return to the Main Menu?',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: UnoXTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      key: const ValueKey('spectator_watch_button'),
                      onPressed: onWatch,
                      icon: const Icon(Icons.visibility_rounded),
                      label: const Text('WATCH'),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      key: const ValueKey('spectator_leave_button'),
                      onPressed: onLeave,
                      icon: const Icon(Icons.exit_to_app_rounded),
                      label: const Text('LEAVE'),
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
