import 'package:flutter/material.dart';

import '../controllers/game_session_controller.dart';
import '../theme/uno_x_theme.dart';

/// Center animated effect badge triggered by action cards, penalties, reverse,
/// skip, or UNO calls (`IgnorePointer` so table touches stay responsive).
class ActionEffectBanner extends StatelessWidget {
  const ActionEffectBanner({
    super.key,
    required this.feedback,
    required this.animationsEnabled,
    required this.speedMultiplier,
  });

  final TableFeedbackState? feedback;
  final bool animationsEnabled;
  final double speedMultiplier;

  bool get _shouldPop {
    final fb = feedback;
    if (fb == null) return false;
    return fb.isUnoAlert ||
        fb.isPenaltyAlert ||
        fb.isReverseAlert ||
        fb.highlightedPlayerId != null;
  }

  @override
  Widget build(BuildContext context) {
    if (!_shouldPop || feedback == null) {
      return const SizedBox.shrink();
    }

    final fb = feedback!;
    final IconData icon;
    final Color accent;
    if (fb.isUnoAlert) {
      icon = Icons.campaign_rounded;
      accent = UnoXTheme.accentGold;
    } else if (fb.isPenaltyAlert) {
      icon = Icons.add_circle_outline_rounded;
      accent = UnoXTheme.cardRed;
    } else if (fb.isReverseAlert) {
      icon = Icons.swap_horiz_rounded;
      accent = UnoXTheme.accentTeal;
    } else {
      icon = Icons.block_rounded;
      accent = const Color(0xFFFF8A2B);
    }

    final duration = !animationsEnabled
        ? Duration.zero
        : Duration(milliseconds: (260 / speedMultiplier).round().clamp(90, 260));

    return IgnorePointer(
      child: AnimatedSwitcher(
        duration: duration,
        transitionBuilder: (child, animation) {
          final scale = Tween<double>(begin: 0.72, end: 1.0).animate(
            CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
          );
          return FadeTransition(
            opacity: animation,
            child: ScaleTransition(scale: scale, child: child),
          );
        },
        child: Container(
          key: ValueKey('effect_pop_${fb.message}'),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: const Color(0xFF0A162B).withValues(alpha: 0.90),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: accent, width: 2.0),
            boxShadow: [
              BoxShadow(
                color: accent.withValues(alpha: 0.45),
                blurRadius: 16,
                spreadRadius: 1,
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: accent),
              const SizedBox(width: 7),
              Flexible(
                child: Text(
                  fb.message,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
