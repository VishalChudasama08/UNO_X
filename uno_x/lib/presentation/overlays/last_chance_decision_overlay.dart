import 'package:flutter/material.dart';

import '../../engine/uno_x_engine.dart';
import '../cards/uno_card_widget.dart';
import '../theme/uno_x_theme.dart';

/// Mandatory decision overlay shown when a Last-Chance Draw reveals a +2 card.
/// The human chooses explicitly between PLAY (+2 added to stack) and KEEP
/// (keep card, draw accumulated penalty, and skip).
class LastChanceDecisionOverlay extends StatelessWidget {
  const LastChanceDecisionOverlay({
    super.key,
    required this.drawnPlusTwo,
    required this.accumulatedPenalty,
    required this.onPlayDrawnPlusTwo,
    required this.onKeepDrawnPlusTwo,
  });

  final UnoCard drawnPlusTwo;
  final int accumulatedPenalty;
  final VoidCallback onPlayDrawnPlusTwo;
  final VoidCallback onKeepDrawnPlusTwo;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {},
        child: Container(
          color: Colors.black.withValues(alpha: 0.64),
          alignment: Alignment.center,
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Material(
              color: const Color(0xFF19212E),
              borderRadius: BorderRadius.circular(UnoXTheme.panelRadius),
              elevation: 12,
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(UnoXTheme.panelRadius),
                  border: Border.all(color: UnoXTheme.accentGold, width: 1.5),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    UnoCardWidget(card: drawnPlusTwo, width: 68, height: 100),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text(
                            'Last-Chance +2 Drawn!',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'PLAY adds +2 (passing +${accumulatedPenalty + 2}), or KEEP puts it in hand and draws +$accumulatedPenalty.',
                            style: const TextStyle(
                              fontSize: 12,
                              color: UnoXTheme.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            key: const ValueKey('last_chance_play_button'),
                            onPressed: onPlayDrawnPlusTwo,
                            child: Text(
                              'PLAY +2 (Pass +${accumulatedPenalty + 2})',
                            ),
                          ),
                          const SizedBox(height: 8),
                          OutlinedButton(
                            key: const ValueKey('last_chance_keep_button'),
                            onPressed: onKeepDrawnPlusTwo,
                            child: Text('KEEP +2 & Draw +$accumulatedPenalty'),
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
    );
  }
}
