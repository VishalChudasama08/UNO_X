import 'package:flutter/material.dart';

import '../../engine/uno_x_engine.dart';
import '../cards/uno_card_widget.dart';
import '../theme/uno_x_theme.dart';

/// Mandatory Case A normal-draw decision overlay: when the human had no playable
/// card and drew a playable card, they may play ONLY that newly drawn card or
/// keep it and end their turn.
class NormalDrawDecisionOverlay extends StatelessWidget {
  const NormalDrawDecisionOverlay({
    super.key,
    required this.drawnCard,
    required this.onPlayDrawnCard,
    required this.onKeepDrawnCard,
    this.allowKeep = true,
  });

  final UnoCard drawnCard;
  final VoidCallback onPlayDrawnCard;
  final VoidCallback onKeepDrawnCard;
  final bool allowKeep;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {},
        child: Container(
          color: Colors.black.withValues(alpha: 0.56),
          alignment: Alignment.center,
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Material(
              color: const Color(0xFF19212E),
              borderRadius: BorderRadius.circular(UnoXTheme.panelRadius),
              elevation: 12,
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(UnoXTheme.panelRadius),
                  border: Border.all(color: UnoXTheme.accentTeal, width: 1.4),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    UnoCardWidget(card: drawnCard, width: 68, height: 100),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text(
                            'Drawn Card is Playable',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            allowKeep
                                ? 'You may play only this newly drawn card now, or keep it and end your turn.'
                                : 'You drew a playable card. Play it now to continue your turn.',
                            style: const TextStyle(
                              fontSize: 12,
                              color: UnoXTheme.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            key: const ValueKey('play_drawn_card_button'),
                            onPressed: onPlayDrawnCard,
                            child: const Text('Play Drawn Card'),
                          ),
                          if (allowKeep) ...[
                            const SizedBox(height: 8),
                            OutlinedButton(
                              key: const ValueKey('keep_drawn_card_button'),
                              onPressed: onKeepDrawnCard,
                              child: const Text('Keep & End Turn'),
                            ),
                          ],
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
