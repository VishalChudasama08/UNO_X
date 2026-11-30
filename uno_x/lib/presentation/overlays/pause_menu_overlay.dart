import 'package:flutter/material.dart';

import '../theme/uno_x_theme.dart';

enum _PauseConfirmTarget { restart, mainMenu }

/// Pause menu with Resume, Restart Game (with confirmation), and Main Menu
/// (with progress-loss confirmation).
class PauseMenuOverlay extends StatefulWidget {
  const PauseMenuOverlay({
    super.key,
    required this.onResume,
    required this.onRestartConfirmed,
    required this.onMainMenuConfirmed,
  });

  final VoidCallback onResume;
  final VoidCallback onRestartConfirmed;
  final VoidCallback onMainMenuConfirmed;

  @override
  State<PauseMenuOverlay> createState() => _PauseMenuOverlayState();
}

class _PauseMenuOverlayState extends State<PauseMenuOverlay> {
  _PauseConfirmTarget? _confirmTarget;
  bool _actionSubmitted = false;

  void _confirmAndRun(VoidCallback action) {
    if (_actionSubmitted) return;
    _actionSubmitted = true;
    action();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {},
        child: Container(
          color: Colors.black.withValues(alpha: 0.70),
          alignment: Alignment.center,
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: Material(
              color: const Color(0xFF19212E),
              borderRadius: BorderRadius.circular(UnoXTheme.panelRadius),
              elevation: 14,
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(UnoXTheme.panelRadius),
                  border: Border.all(color: Colors.white24),
                ),
                child: SingleChildScrollView(
                  child: _confirmTarget == null
                      ? _buildMenu(context)
                      : _buildConfirmation(context),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMenu(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Game Paused',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontSize: 19),
        ),
        const SizedBox(height: 16),
        ElevatedButton.icon(
          key: const ValueKey('pause_resume_button'),
          onPressed: widget.onResume,
          icon: const Icon(Icons.play_arrow_rounded),
          label: const Text('Resume'),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          key: const ValueKey('pause_restart_button'),
          onPressed: () =>
              setState(() => _confirmTarget = _PauseConfirmTarget.restart),
          icon: const Icon(Icons.refresh_rounded),
          label: const Text('Restart Game'),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          key: const ValueKey('pause_main_menu_button'),
          onPressed: () =>
              setState(() => _confirmTarget = _PauseConfirmTarget.mainMenu),
          icon: const Icon(Icons.home_rounded),
          label: const Text('Main Menu'),
        ),
      ],
    );
  }

  Widget _buildConfirmation(BuildContext context) {
    final isRestart = _confirmTarget == _PauseConfirmTarget.restart;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          isRestart ? 'Restart Match?' : 'Leave to Main Menu?',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontSize: 18),
        ),
        const SizedBox(height: 8),
        const Text(
          'Current match progress will be lost because UNO X does not save in-progress games.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12.5, color: UnoXTheme.textSecondary),
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          key: const ValueKey('pause_confirm_yes_button'),
          onPressed: () => _confirmAndRun(
            isRestart ? widget.onRestartConfirmed : widget.onMainMenuConfirmed,
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: UnoXTheme.cardRed,
            foregroundColor: Colors.white,
          ),
          child: Text(isRestart ? 'Yes, Restart' : 'Yes, Leave Match'),
        ),
        const SizedBox(height: 8),
        OutlinedButton(
          key: const ValueKey('pause_confirm_cancel_button'),
          onPressed: () => setState(() => _confirmTarget = null),
          child: const Text('Cancel'),
        ),
      ],
    );
  }
}
