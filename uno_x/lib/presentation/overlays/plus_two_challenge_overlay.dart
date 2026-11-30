import 'package:flutter/material.dart';

import '../../engine/uno_x_engine.dart';
import '../theme/uno_x_theme.dart';

/// Contextual corner/overlay decision panel when the human faces an active +2
/// stack. Displays ONLY actions permitted by the Stage 1 engine.
class PlusTwoChallengeOverlay extends StatelessWidget {
  const PlusTwoChallengeOverlay({
    super.key,
    required this.accumulatedPenalty,
    required this.heldPlusTwoCards,
    required this.onPlayHeldPlusTwo,
    required this.onAcceptPenalty,
    required this.onLastChanceDraw,
  });

  final int accumulatedPenalty;
  final List<UnoCard> heldPlusTwoCards;
  final ValueChanged<String> onPlayHeldPlusTwo;
  final VoidCallback onAcceptPenalty;
  final VoidCallback onLastChanceDraw;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {},
        child: Container(
          color: Colors.black.withValues(alpha: 0.48),
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.fromLTRB(16, 12, 18, 12),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 330),
            child: Material(
              color: const Color(0xFF19212E),
              borderRadius: BorderRadius.circular(UnoXTheme.panelRadius),
              elevation: 12,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(UnoXTheme.panelRadius),
                  border: Border.all(
                    color: UnoXTheme.cardRed.withValues(alpha: 0.85),
                    width: 1.6,
                  ),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: UnoXTheme.cardRed,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '+$accumulatedPenalty',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Expanded(
                            child: Text(
                              '+2 Stack Challenge',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Stack any +2, accept the penalty and skip, or take an optional Last-Chance Draw (1 card).',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: UnoXTheme.textSecondary,
                        ),
                      ),
                      if (heldPlusTwoCards.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final card in heldPlusTwoCards)
                              ElevatedButton(
                                key: ValueKey('stack_plus_two_${card.id}'),
                                onPressed: () => onPlayHeldPlusTwo(card.id),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: UnoXTheme.suitColor(
                                    card.colour!,
                                  ),
                                  foregroundColor:
                                      card.colour == CardColour.yellow
                                      ? Colors.black
                                      : Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 9,
                                  ),
                                ),
                                child: Text(
                                  'PLAY ${UnoXTheme.suitLabel(card.colour!).toUpperCase()} +2',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 12),
                      ElevatedButton(
                        key: const ValueKey('accept_plus_two_button'),
                        onPressed: onAcceptPenalty,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF334155),
                          foregroundColor: Colors.white,
                        ),
                        child: Text('Accept +$accumulatedPenalty Penalty'),
                      ),
                      const SizedBox(height: 8),
                      OutlinedButton(
                        key: const ValueKey('last_chance_draw_button'),
                        onPressed: onLastChanceDraw,
                        child: const Text('Last-Chance Draw (1 Card)'),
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
