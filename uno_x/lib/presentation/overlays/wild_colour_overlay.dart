import 'package:flutter/material.dart';

import '../../engine/uno_x_engine.dart';
import '../theme/uno_x_theme.dart';

/// Mandatory Candidate A charcoal+cobalt modal overlay for selecting the active
/// suit colour after playing a Wild or Wild Draw Four (+4).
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
          color: Colors.black.withValues(alpha: 0.68),
          alignment: Alignment.center,
          padding: const EdgeInsets.all(14),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Material(
              color: const Color(0xFF22252C),
              borderRadius: BorderRadius.circular(UnoXTheme.panelRadius),
              elevation: 16,
              child: Container(
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(UnoXTheme.panelRadius),
                  border: Border.all(
                    color: UnoXTheme.panelBorderLight.withValues(alpha: 0.72),
                    width: 1.8,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFF0C5FC1), Color(0xFF073E85)],
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            isWildDrawFour
                                ? 'Wild Draw Four (+4)'
                                : 'Choose Active Colour',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w900,
                                ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            isWildDrawFour
                                ? 'Pick the colour. Next player draws 4 & skips.'
                                : 'Select Red, Green, Blue, or Yellow.',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 12,
                              color: UnoXTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: _buildColourTile(CardColour.red),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _buildColourTile(CardColour.blue),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: _buildColourTile(CardColour.yellow),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _buildColourTile(CardColour.green),
                              ),
                            ],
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

  Widget _buildColourTile(CardColour colour) {
    final top = UnoXTheme.suitColor(colour);
    final bottom = UnoXTheme.suitDarkColor(colour);
    return Semantics(
      button: true,
      label: 'Choose ${UnoXTheme.suitLabel(colour)}',
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 58),
        child: ElevatedButton(
          key: ValueKey('wild_colour_${colour.name}'),
          onPressed: () => onSelectColour(colour),
          style: ElevatedButton.styleFrom(
            backgroundColor: top,
            foregroundColor: colour == CardColour.yellow
                ? const Color(0xFF1A1200)
                : Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: Colors.white.withValues(alpha: 0.78), width: 1.5),
            ),
            shadowColor: bottom,
            elevation: 6,
          ),
          child: Text(
            UnoXTheme.suitLabel(colour).toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.8,
            ),
          ),
        ),
      ),
    );
  }
}
