import '../models/card_colour.dart';
import '../models/card_type.dart';
import '../models/uno_card.dart';

/// Authoritative card-matching rules for UNO X.
class CardMatcher {
  const CardMatcher._();

  /// Returns `true` if [candidate] can be played during a normal turn against
  /// [topDiscard] and [activeColour].
  ///
  /// Matching rules:
  /// - Any [CardType.wild] or [CardType.wildDrawFour] is playable.
  /// - Same colour as [activeColour] is playable.
  /// - Same numeric value as [topDiscard] (when both are numbers) is playable.
  /// - Same coloured action type as [topDiscard] is playable (including +2 on +2
  ///   when played as a normal turn card onto a previous +2, though active +2
  ///   challenges use [isPlusTwoStackable] instead).
  static bool isNormallyPlayable({
    required UnoCard candidate,
    required UnoCard topDiscard,
    required CardColour activeColour,
  }) {
    if (candidate.type.isWild) {
      return true;
    }

    if (candidate.colour == activeColour) {
      return true;
    }

    if (candidate.type == CardType.number &&
        topDiscard.type == CardType.number &&
        candidate.number == topDiscard.number) {
      return true;
    }

    if (candidate.type.isColouredAction && candidate.type == topDiscard.type) {
      return true;
    }

    return false;
  }

  /// Returns `true` if [hand] contains at least one card playable under normal
  /// matching rules.
  static bool hasNormallyPlayableCard({
    required Iterable<UnoCard> hand,
    required UnoCard topDiscard,
    required CardColour activeColour,
  }) {
    for (final card in hand) {
      if (isNormallyPlayable(
        candidate: card,
        topDiscard: topDiscard,
        activeColour: activeColour,
      )) {
        return true;
      }
    }
    return false;
  }

  /// Returns `true` if [candidate] can be stacked during an active +2 challenge.
  ///
  /// Any colour +2 may stack on any other +2.
  static bool isPlusTwoStackable(UnoCard candidate) =>
      candidate.type == CardType.drawTwo;
}
