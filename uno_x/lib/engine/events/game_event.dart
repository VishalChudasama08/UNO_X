import '../models/card_colour.dart';
import '../models/turn_direction.dart';
import '../models/uno_card.dart';

/// Reason a player's turn was skipped.
enum SkipReason {
  skipCard,
  twoPlayerReverse,
  wildDrawFour,
  plusTwoPenalty,
  skipEveryone,
}

/// Typed domain events emitted by [UnoGameEngine] whenever state changes.
///
/// Events are structured for presentation and analytics without exposing
/// private CPU hand cards to human-facing listeners.
sealed class GameEvent {
  const GameEvent();
}

final class GameStarted extends GameEvent {
  const GameStarted({
    required this.playerIds,
    required this.firstPlayerId,
    required this.direction,
  });

  final List<String> playerIds;
  final String firstPlayerId;
  final TurnDirection direction;
}

final class CardsDealt extends GameEvent {
  const CardsDealt({
    required this.cardsPerPlayer,
    required this.playerCardCounts,
  });

  final int cardsPerPlayer;

  /// Card counts only (never private CPU card instances).
  final Map<String, int> playerCardCounts;
}

final class OpeningCardRevealed extends GameEvent {
  const OpeningCardRevealed({
    required this.openingCard,
    required this.skippedWildCards,
    required this.activeColour,
  });

  final UnoCard openingCard;
  final List<UnoCard> skippedWildCards;
  final CardColour activeColour;
}

final class TurnStarted extends GameEvent {
  const TurnStarted({required this.playerId, required this.turnNumber});

  final String playerId;
  final int turnNumber;
}

final class CardPlayed extends GameEvent {
  const CardPlayed({
    required this.playerId,
    required this.card,
    required this.remainingHandCount,
  });

  final String playerId;
  final UnoCard card;
  final int remainingHandCount;
}

final class CardDrawn extends GameEvent {
  const CardDrawn({
    required this.playerId,
    required this.count,
    this.visibleCard,
  });

  final String playerId;
  final int count;

  /// Non-null only when the drawing player is human, preventing CPU hands from
  /// leaking into public UI events.
  final UnoCard? visibleCard;
}

final class DrawnCardPlayable extends GameEvent {
  const DrawnCardPlayable({required this.playerId, this.visibleCard});

  final String playerId;

  /// Non-null only when the drawing player is human.
  final UnoCard? visibleCard;
}

final class ColourChanged extends GameEvent {
  const ColourChanged({
    required this.previousColour,
    required this.newColour,
    required this.chosenByPlayerId,
  });

  final CardColour previousColour;
  final CardColour newColour;
  final String chosenByPlayerId;
}

final class WildEffectResolved extends GameEvent {
  const WildEffectResolved({
    required this.playerId,
    required this.chosenColour,
  });

  final String playerId;
  final CardColour chosenColour;
}

final class PlusTwoStacked extends GameEvent {
  const PlusTwoStacked({
    required this.playerId,
    required this.card,
    required this.accumulatedPenalty,
    required this.targetPlayerId,
  });

  final String playerId;
  final UnoCard card;
  final int accumulatedPenalty;
  final String targetPlayerId;
}

final class PlusTwoAccepted extends GameEvent {
  const PlusTwoAccepted({
    required this.playerId,
    required this.cardsDrawnCount,
  });

  final String playerId;
  final int cardsDrawnCount;
}

final class LastChanceDrawTaken extends GameEvent {
  const LastChanceDrawTaken({
    required this.playerId,
    required this.drawnPlusTwo,
    this.visibleCard,
  });

  final String playerId;
  final bool drawnPlusTwo;

  /// Non-null only when [playerId] belongs to the human player.
  final UnoCard? visibleCard;
}

final class LastChancePlusTwoDecisionRequired extends GameEvent {
  const LastChancePlusTwoDecisionRequired({
    required this.playerId,
    required this.accumulatedPenalty,
    this.visibleCard,
  });

  final String playerId;
  final int accumulatedPenalty;
  final UnoCard? visibleCard;
}

final class PlusFourApplied extends GameEvent {
  const PlusFourApplied({
    required this.sourcePlayerId,
    required this.targetPlayerId,
    required this.chosenColour,
    required this.cardsDrawnCount,
  });

  final String sourcePlayerId;
  final String targetPlayerId;
  final CardColour chosenColour;
  final int cardsDrawnCount;
}

final class PlayerSkipped extends GameEvent {
  const PlayerSkipped({
    required this.playerId,
    required this.reason,
    this.causedByPlayerId,
  });

  final String playerId;
  final SkipReason reason;
  final String? causedByPlayerId;
}

final class DirectionReversed extends GameEvent {
  const DirectionReversed({
    required this.newDirection,
    required this.causedByPlayerId,
  });

  final TurnDirection newDirection;
  final String causedByPlayerId;
}

final class SkipEveryoneApplied extends GameEvent {
  const SkipEveryoneApplied({
    required this.causedByPlayerId,
    required this.skippedPlayerIds,
    required this.extraTurnGranted,
  });

  final String causedByPlayerId;
  final List<String> skippedPlayerIds;
  final bool extraTurnGranted;
}

final class UnoDeclarationOpened extends GameEvent {
  const UnoDeclarationOpened({
    required this.playerId,
    required this.openedAt,
    required this.expiresAt,
  });

  final String playerId;
  final DateTime openedAt;
  final DateTime expiresAt;
}

final class UnoDeclared extends GameEvent {
  const UnoDeclared({required this.playerId, required this.isAutomatic});

  final String playerId;
  final bool isAutomatic;
}

final class UnoMissed extends GameEvent {
  const UnoMissed({required this.playerId, required this.penaltyCardsDrawn});

  final String playerId;
  final int penaltyCardsDrawn;
}

final class PlayerFinished extends GameEvent {
  const PlayerFinished({
    required this.playerId,
    required this.finishingPosition,
    required this.isHuman,
  });

  final String playerId;
  final int finishingPosition;
  final bool isHuman;
}

final class DrawPileRecycled extends GameEvent {
  const DrawPileRecycled({
    required this.recycledCardCount,
    required this.preservedTopDiscardId,
  });

  final int recycledCardCount;
  final String preservedTopDiscardId;
}

final class InsufficientPenaltyCards extends GameEvent {
  const InsufficientPenaltyCards({
    required this.playerId,
    required this.requestedCount,
    required this.availableCount,
    required this.context,
  });

  final String playerId;
  final int requestedCount;
  final int availableCount;
  final String context;
}

final class SpectatorEligible extends GameEvent {
  const SpectatorEligible({
    required this.humanPlayerId,
    required this.remainingActivePlayerIds,
  });

  final String humanPlayerId;
  final List<String> remainingActivePlayerIds;
}

final class GameFinished extends GameEvent {
  const GameFinished({required this.finishingOrder});

  final List<String> finishingOrder;
}

final class ClassicRoundFinished extends GameEvent {
  const ClassicRoundFinished({
    required this.roundNumber,
    required this.winnerId,
    required this.pointsAwarded,
    required this.cumulativeScoresByPlayerId,
    required this.targetScoreReached,
  });

  final int roundNumber;
  final String winnerId;
  final int pointsAwarded;
  final Map<String, int> cumulativeScoresByPlayerId;
  final bool targetScoreReached;
}

final class ClassicRoundStarted extends GameEvent {
  const ClassicRoundStarted({
    required this.roundNumber,
    required this.openingCardId,
    required this.startingPlayerId,
  });

  final int roundNumber;
  final String openingCardId;
  final String startingPlayerId;
}
