import 'dart:math' as math;

import '../abstractions/random_source.dart';
import '../events/game_event.dart';
import '../models/game_state.dart';
import '../models/uno_card.dart';

/// Result of attempting to draw [requestedCount] cards from the draw pile,
/// automatically recycling the discard pile (except the top card) if needed.
sealed class DrawAttemptResult {
  const DrawAttemptResult();
}

final class DrawSuccess extends DrawAttemptResult {
  const DrawSuccess({
    required this.drawnCards,
    required this.drawPile,
    required this.discardPile,
    required this.events,
  });

  final List<UnoCard> drawnCards;
  final List<UnoCard> drawPile;
  final List<UnoCard> discardPile;
  final List<GameEvent> events;
}

final class DrawInsufficient extends DrawAttemptResult {
  const DrawInsufficient({
    required this.requestedCount,
    required this.availableCount,
  });

  final int requestedCount;
  final int availableCount;
}

/// Handles drawing cards and recycling the discard pile while keeping the top
/// discard card in place and preserving all 116 physical cards.
class DrawPileManager {
  const DrawPileManager._();

  /// Total cards currently obtainable from `drawPile` plus recyclable
  /// `discardPile` cards (excluding the visible top discard).
  static int availableDrawableCount(GameState state) {
    final recyclable = math.max(0, state.discardPile.length - 1);
    return state.drawPile.length + recyclable;
  }

  /// Attempts to draw [count] cards from [state].
  ///
  /// If fewer than [count] cards exist across `drawPile` + recyclable discard
  /// cards, returns [DrawInsufficient] without modifying any pile.
  static DrawAttemptResult drawCards({
    required GameState state,
    required int count,
    required RandomSource randomSource,
  }) {
    if (count < 0) {
      throw ArgumentError.value(count, 'count', 'Draw count must be >= 0.');
    }
    if (count == 0) {
      return DrawSuccess(
        drawnCards: const [],
        drawPile: state.drawPile,
        discardPile: state.discardPile,
        events: const [],
      );
    }

    final available = availableDrawableCount(state);
    if (available < count) {
      return DrawInsufficient(requestedCount: count, availableCount: available);
    }

    var drawPile = List<UnoCard>.from(state.drawPile);
    var discardPile = List<UnoCard>.from(state.discardPile);
    final drawnCards = <UnoCard>[];
    final events = <GameEvent>[];

    for (var i = 0; i < count; i++) {
      if (drawPile.isEmpty) {
        final topDiscard = discardPile.last;
        final toRecycle = discardPile.sublist(0, discardPile.length - 1);
        randomSource.shuffle(toRecycle);
        drawPile = toRecycle;
        discardPile = <UnoCard>[topDiscard];
        events.add(
          DrawPileRecycled(
            recycledCardCount: toRecycle.length,
            preservedTopDiscardId: topDiscard.id,
          ),
        );
      }
      drawnCards.add(drawPile.removeLast());
    }

    return DrawSuccess(
      drawnCards: List<UnoCard>.unmodifiable(drawnCards),
      drawPile: List<UnoCard>.unmodifiable(drawPile),
      discardPile: List<UnoCard>.unmodifiable(discardPile),
      events: List<GameEvent>.unmodifiable(events),
    );
  }
}
