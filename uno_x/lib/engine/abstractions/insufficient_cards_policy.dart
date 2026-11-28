/// Outcome returned by [InsufficientCardsPolicy] when a draw or penalty
/// requires more cards than remain in the draw pile plus recyclable discard
/// cards.
enum InsufficientCardsResolution {
  /// Abort the draw atomically without mutating state, emit an
  /// [InsufficientPenaltyCards] domain event, and return a controlled
  /// unresolved-condition result so invariants remain intact.
  abortAndPreserveState,
}

/// Policy interface isolating the unresolved rule for insufficient draw/penalty
/// cards.
///
/// UNRESOLVED RULE: The user has not finalized what happens when a penalty draw
/// exceeds the draw pile plus all recyclable discard cards. Do not silently
/// draw fewer cards; isolate the condition through this policy.
abstract interface class InsufficientCardsPolicy {
  InsufficientCardsResolution handleInsufficientCards({
    required String playerId,
    required int requestedCount,
    required int availableCount,
    required String context,
  });
}

/// Default provisional policy that preserves game state safely without
/// inventing a final partial-draw rule.
final class UnresolvedInsufficientCardsPolicy
    implements InsufficientCardsPolicy {
  const UnresolvedInsufficientCardsPolicy();

  @override
  InsufficientCardsResolution handleInsufficientCards({
    required String playerId,
    required int requestedCount,
    required int availableCount,
    required String context,
  }) {
    return InsufficientCardsResolution.abortAndPreserveState;
  }
}
