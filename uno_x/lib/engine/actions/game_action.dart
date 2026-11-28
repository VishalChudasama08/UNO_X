import '../models/card_colour.dart';

/// Base sealed hierarchy of typed commands accepted by [UnoGameEngine].
sealed class GameAction {
  const GameAction({required this.playerId});

  /// ID of the player submitting this action.
  final String playerId;
}

/// Play a single card from hand during [GamePhase.awaitingPlayerAction].
final class PlayCardAction extends GameAction {
  const PlayCardAction({required super.playerId, required this.cardId});

  final String cardId;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PlayCardAction &&
          playerId == other.playerId &&
          cardId == other.cardId;

  @override
  int get hashCode => Object.hash(PlayCardAction, playerId, cardId);

  @override
  String toString() => 'PlayCardAction(playerId: $playerId, cardId: $cardId)';
}

/// Draw one card from the draw pile during [GamePhase.awaitingPlayerAction].
final class DrawCardAction extends GameAction {
  const DrawCardAction({required super.playerId});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DrawCardAction && playerId == other.playerId;

  @override
  int get hashCode => Object.hash(DrawCardAction, playerId);

  @override
  String toString() => 'DrawCardAction(playerId: $playerId)';
}

/// Play the newly drawn playable card during
/// [GamePhase.awaitingNormalDrawDecision] (Normal Draw Case A).
final class PlayDrawnCardAction extends GameAction {
  const PlayDrawnCardAction({required super.playerId, required this.cardId});

  final String cardId;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PlayDrawnCardAction &&
          playerId == other.playerId &&
          cardId == other.cardId;

  @override
  int get hashCode => Object.hash(PlayDrawnCardAction, playerId, cardId);

  @override
  String toString() =>
      'PlayDrawnCardAction(playerId: $playerId, cardId: $cardId)';
}

/// Keep the newly drawn playable card and end the turn during
/// [GamePhase.awaitingNormalDrawDecision] (Normal Draw Case A).
final class KeepDrawnCardAction extends GameAction {
  const KeepDrawnCardAction({required super.playerId});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is KeepDrawnCardAction && playerId == other.playerId;

  @override
  int get hashCode => Object.hash(KeepDrawnCardAction, playerId);

  @override
  String toString() => 'KeepDrawnCardAction(playerId: $playerId)';
}

/// Select the active suit colour during [GamePhase.awaitingWildColour].
final class ChooseWildColourAction extends GameAction {
  const ChooseWildColourAction({required super.playerId, required this.colour});

  final CardColour colour;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ChooseWildColourAction &&
          playerId == other.playerId &&
          colour == other.colour;

  @override
  int get hashCode => Object.hash(ChooseWildColourAction, playerId, colour);

  @override
  String toString() =>
      'ChooseWildColourAction(playerId: $playerId, colour: ${colour.name})';
}

/// Stack a +2 card already in hand during [GamePhase.awaitingPlusTwoDecision].
final class PlayHeldPlusTwoAction extends GameAction {
  const PlayHeldPlusTwoAction({required super.playerId, required this.cardId});

  final String cardId;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PlayHeldPlusTwoAction &&
          playerId == other.playerId &&
          cardId == other.cardId;

  @override
  int get hashCode => Object.hash(PlayHeldPlusTwoAction, playerId, cardId);

  @override
  String toString() =>
      'PlayHeldPlusTwoAction(playerId: $playerId, cardId: $cardId)';
}

/// Accept and draw the full accumulated +2 penalty during
/// [GamePhase.awaitingPlusTwoDecision].
final class AcceptPlusTwoPenaltyAction extends GameAction {
  const AcceptPlusTwoPenaltyAction({required super.playerId});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AcceptPlusTwoPenaltyAction && playerId == other.playerId;

  @override
  int get hashCode => Object.hash(AcceptPlusTwoPenaltyAction, playerId);

  @override
  String toString() => 'AcceptPlusTwoPenaltyAction(playerId: $playerId)';
}

/// Draw one extra card as a last-chance attempt during
/// [GamePhase.awaitingPlusTwoDecision].
final class LastChanceDrawAction extends GameAction {
  const LastChanceDrawAction({required super.playerId});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LastChanceDrawAction && playerId == other.playerId;

  @override
  int get hashCode => Object.hash(LastChanceDrawAction, playerId);

  @override
  String toString() => 'LastChanceDrawAction(playerId: $playerId)';
}

/// Play the newly drawn +2 card during
/// [GamePhase.awaitingLastChancePlusTwoDecision].
final class PlayLastChancePlusTwoAction extends GameAction {
  const PlayLastChancePlusTwoAction({required super.playerId});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PlayLastChancePlusTwoAction && playerId == other.playerId;

  @override
  int get hashCode => Object.hash(PlayLastChancePlusTwoAction, playerId);

  @override
  String toString() => 'PlayLastChancePlusTwoAction(playerId: $playerId)';
}

/// Keep the newly drawn +2 card, draw the accumulated penalty, and skip the
/// turn during [GamePhase.awaitingLastChancePlusTwoDecision].
final class KeepLastChancePlusTwoAndAcceptAction extends GameAction {
  const KeepLastChancePlusTwoAndAcceptAction({required super.playerId});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is KeepLastChancePlusTwoAndAcceptAction &&
          playerId == other.playerId;

  @override
  int get hashCode =>
      Object.hash(KeepLastChancePlusTwoAndAcceptAction, playerId);

  @override
  String toString() =>
      'KeepLastChancePlusTwoAndAcceptAction(playerId: $playerId)';
}

/// Declare UNO while the human player's UNO declaration window is open.
final class DeclareUnoAction extends GameAction {
  const DeclareUnoAction({required super.playerId});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DeclareUnoAction && playerId == other.playerId;

  @override
  int get hashCode => Object.hash(DeclareUnoAction, playerId);

  @override
  String toString() => 'DeclareUnoAction(playerId: $playerId)';
}
