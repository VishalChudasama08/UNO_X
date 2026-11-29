/// High-level presentation timing category for a CPU action.
enum ThinkingDelayCategory {
  /// Single legal choice or simple obvious action (`0.40s` – `0.75s`).
  quickForced,

  /// Normal turn play or draw (`0.55s` – `1.30s`).
  standardTurn,

  /// Choosing a Wild / Wild +4 colour (`0.50s` – `1.15s`).
  colourChoice,

  /// Tactical +2 stack / Last-Chance decision (`0.75s` – `1.80s`).
  tacticalPenalty,
}

/// Pure presentation-timing metadata emitted alongside a CPU decision.
///
/// Core CPU strategy never sleeps or calls `Future.delayed`; Stage 3 UI owns
/// waiting and scales [suggestedDelay] using spectator speed (`1×`–`4×`).
class ThinkingDelayRequest {
  const ThinkingDelayRequest({
    required this.category,
    required this.minDelay,
    required this.maxDelay,
    required this.suggestedDelay,
  });

  static const Duration absoluteMin = Duration(milliseconds: 400);
  static const Duration absoluteMax = Duration(milliseconds: 1800);

  final ThinkingDelayCategory category;
  final Duration minDelay;
  final Duration maxDelay;
  final Duration suggestedDelay;

  /// Returns the suggested wait duration scaled by [speedMultiplier] (e.g.,
  /// `1.0`, `2.0`, `3.0`, `4.0` in Stage 3 spectator mode).
  Duration scaledBy(double speedMultiplier) {
    if (!speedMultiplier.isFinite || speedMultiplier <= 0) {
      throw ArgumentError.value(
        speedMultiplier,
        'speedMultiplier',
        'Speed multiplier must be positive and finite.',
      );
    }
    return Duration(
      milliseconds: (suggestedDelay.inMilliseconds / speedMultiplier).round(),
    );
  }
}
