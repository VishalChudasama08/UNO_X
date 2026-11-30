import 'uno_card.dart';

/// Explicit state-machine phases for an UNO X match.
enum GamePhase {
  /// Current player may play one legal card or draw one card.
  awaitingPlayerAction,

  /// Current player had no playable card, drew 1 playable card, and must
  /// either play that exact newly drawn card or keep it and end their turn.
  awaitingNormalDrawDecision,

  /// Current player played a Wild or Wild +4 and must select one of the four
  /// suit colours before play advances.
  awaitingWildColour,

  /// Current player faces an active +2 stack and must choose to play a held
  /// +2, accept the accumulated penalty, or take a last-chance draw.
  awaitingPlusTwoDecision,

  /// Current player took a last-chance draw during a +2 stack and drew a +2.
  /// They must choose whether to PLAY that drawn +2 or KEEP it and accept
  /// the accumulated penalty.
  awaitingLastChancePlusTwoDecision,

  /// Classic-only pause after a round finishes when no player has reached the
  /// target score yet; UI shows round breakdown before starting next round.
  roundComplete,

  /// All players have finished (or only one player remained and received the
  /// final rank), ending the match.
  gameComplete,
}

/// Typed representation of a mandatory pending player decision.
sealed class PendingDecision {
  const PendingDecision({required this.playerId});

  /// Stable ID of the player who owns this decision.
  final String playerId;
}

/// Player must choose a colour after playing a Wild or Wild +4.
final class WildColourDecision extends PendingDecision {
  const WildColourDecision({
    required super.playerId,
    required this.isWildDrawFour,
  });

  final bool isWildDrawFour;
}

/// Player drew a playable card under Normal Draw Case A and must play that
/// specific card or keep it.
final class NormalDrawDecision extends PendingDecision {
  const NormalDrawDecision({required super.playerId, required this.drawnCard});

  final UnoCard drawnCard;
}

/// Player faces an accumulated +2 challenge.
final class PlusTwoChallengeDecision extends PendingDecision {
  const PlusTwoChallengeDecision({
    required super.playerId,
    required this.accumulatedPenalty,
    required this.hasHeldPlusTwo,
  });

  final int accumulatedPenalty;
  final bool hasHeldPlusTwo;
}

/// Player drew a +2 on a last-chance draw and must choose PLAY or KEEP.
final class LastChancePlusTwoDecision extends PendingDecision {
  const LastChancePlusTwoDecision({
    required super.playerId,
    required this.drawnPlusTwoCard,
    required this.accumulatedPenalty,
  });

  final UnoCard drawnPlusTwoCard;
  final int accumulatedPenalty;
}

/// Internal time-bounded window during which the human player must declare UNO
/// after dropping from two cards to one.
class UnoDeclarationWindow {
  const UnoDeclarationWindow({
    required this.playerId,
    required this.openedAt,
    required this.expiresAt,
  });

  final String playerId;
  final DateTime openedAt;
  final DateTime expiresAt;

  /// Returns `true` if [now] is strictly before [expiresAt].
  bool isOpenAt(DateTime now) => now.isBefore(expiresAt);

  /// Returns `true` if [now] has reached or passed [expiresAt].
  bool isExpiredAt(DateTime now) => !now.isBefore(expiresAt);
}
