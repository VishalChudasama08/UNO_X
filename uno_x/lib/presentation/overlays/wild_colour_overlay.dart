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
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {},
        child: Container(
          color: Colors.black.withValues(alpha: 0.62),
          alignment: Alignment.center,
          padding: const EdgeInsets.all(12),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Material(
              color: const Color(0xFF19212E),
              borderRadius: BorderRadius.circular(UnoXTheme.panelRadius),
              elevation: 12,
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(UnoXTheme.panelRadius),
                  border: Border.all(color: Colors.white24),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        isWildDrawFour
                            ? 'Wild Draw Four (+4)'
                            : 'Choose Active Colour',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isWildDrawFour
                            ? 'Pick the next colour. Next active player draws 4 and is skipped.'
                            : 'Select Red, Green, Blue, or Yellow for the next turn.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 12,
                          color: UnoXTheme.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(child: _buildColourButton(CardColour.red)),
                          const SizedBox(width: 10),
                          Expanded(child: _buildColourButton(CardColour.green)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(child: _buildColourButton(CardColour.blue)),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildColourButton(CardColour.yellow),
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
      ),
    );
  }

  Widget _buildColourButton(CardColour colour) {
    return Semantics(
      button: true,
      label: 'Choose ${UnoXTheme.suitLabel(colour)}',
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: ElevatedButton(
          key: ValueKey('wild_colour_${colour.name}'),
          onPressed: () => onSelectColour(colour),
          style: ElevatedButton.styleFrom(
            backgroundColor: UnoXTheme.suitColor(colour),
            foregroundColor: colour == CardColour.yellow
                ? Colors.black
                : Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          ),
          child: Text(
            UnoXTheme.suitLabel(colour).toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontWeight: FontWeight.w900,
              letterSpacing: 0.8,
            ),
          ),
        ),
      ),
    );
  }
}
