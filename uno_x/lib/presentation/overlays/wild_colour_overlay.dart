import 'package:flutter/material.dart';

import '../../engine/uno_x_engine.dart';
import '../theme/uno_x_theme.dart';

/// Mandatory dimmed overlay for selecting the active suit colour after playing
/// a Wild or Wild Draw Four (+4). Cannot be dismissed by tapping outside.
class WildColourOverlay extends StatelessWidget {
  const WildColourOverlay({
    super.key,
    required this.isWildDrawFour,
    required this.onSelectColour,
  });

  final bool isWildDrawFour;
  final ValueChanged<CardColour> onSelectColour;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: AbsorbPointer(
        absorbing: false,
        child: Container(
          color: Colors.black.withValues(alpha: 0.62),
          alignment: Alignment.center,
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Material(
              color: const Color(0xFF19212E),
              borderRadius: BorderRadius.circular(UnoXTheme.panelRadius),
              elevation: 12,
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(UnoXTheme.panelRadius),
                  border: Border.all(color: Colors.white24),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      isWildDrawFour
                          ? 'Wild Draw Four (+4)'
                          : 'Choose Active Colour',
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontSize: 18, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      isWildDrawFour
                          ? 'Pick the next colour. The next active player automatically draws 4 and is skipped.'
                          : 'Select Red, Green, Blue, or Yellow for the next turn.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: UnoXTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    GridView.count(
                      shrinkWrap: true,
                      crossAxisCount: 2,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 2.9,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        for (final colour in CardColour.values)
                          Semantics(
                            button: true,
                            label: 'Choose ${UnoXTheme.suitLabel(colour)}',
                            child: ElevatedButton(
                              key: ValueKey('wild_colour_${colour.name}'),
                              onPressed: () => onSelectColour(colour),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: UnoXTheme.suitColor(colour),
                                foregroundColor: colour == CardColour.yellow
                                    ? Colors.black
                                    : Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 10,
                                ),
                              ),
                              child: Text(
                                UnoXTheme.suitLabel(colour).toUpperCase(),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ),
                          ),
                      ],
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
