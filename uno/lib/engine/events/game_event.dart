import '../models/card_model.dart';

/// Sound identifiers matching `uno_vertical/js/loader.js` & `sound.js`.
enum GameSound {
  musicGame,
  button,
  cardDeal,
  cardFlip,
  cardDraw,
  cardShuffle,
  point,
  round,
  winner,
  result,
  warning,
  alert,
  action,
  color,
  colorPick,
  call,
  target,
  freeze,
  eliminated,
  direction,
  directionReverse,
}

/// Domain events emitted by `GameController` for presentation animations & audio.
sealed class GameEvent {
  const GameEvent();
}

class SoundEvent extends GameEvent {
  const SoundEvent(this.sound);
  final GameSound sound;
}

class CardDealtEvent extends GameEvent {
  const CardDealtEvent({
    required this.playerIndex,
    required this.card,
    required this.revealToHuman,
  });

  final int playerIndex;
  final CardModel card;
  final bool revealToHuman;
}

class CardPlayedEvent extends GameEvent {
  const CardPlayedEvent({
    required this.playerIndex,
    required this.card,
    required this.flipReveal,
  });

  final int playerIndex;
  final CardModel card;
  final bool flipReveal;
}

class CardDrawnEvent extends GameEvent {
  const CardDrawnEvent({
    required this.playerIndex,
    required this.card,
    required this.revealToHuman,
  });

  final int playerIndex;
  final CardModel card;
  final bool revealToHuman;
}

class StatusBannerEvent extends GameEvent {
  const StatusBannerEvent({
    required this.statusKey,
    required this.title,
    required this.subtitle,
    this.cardType,
  });

  final String statusKey;
  final String title;
  final String subtitle;
  final CardType? cardType;
}

class DirectionChangedEvent extends GameEvent {
  const DirectionChangedEvent({required this.isReversed});
  final bool isReversed;
}

class ColorChangedEvent extends GameEvent {
  const ColorChangedEvent({required this.color, required this.isFrozen});
  final CardColor color;
  final bool isFrozen;
}

class TargetLockedEvent extends GameEvent {
  const TargetLockedEvent({required this.targetPlayerIndex});
  final int targetPlayerIndex;
}

class PlayerSkippedEvent extends GameEvent {
  const PlayerSkippedEvent({required this.playerIndex});
  final int playerIndex;
}

class PlayerEliminatedEvent extends GameEvent {
  const PlayerEliminatedEvent({required this.playerIndex});
  final int playerIndex;
}

class UnoCalledEvent extends GameEvent {
  const UnoCalledEvent({required this.playerIndex});
  final int playerIndex;
}

class TrueSightRevealEvent extends GameEvent {
  const TrueSightRevealEvent({
    required this.targetPlayerIndex,
    required this.revealed,
  });

  final int targetPlayerIndex;
  final bool revealed;
}

class RoundEndedEvent extends GameEvent {
  const RoundEndedEvent({
    required this.winnerIndex,
    required this.pointsEarned,
    required this.matchEnded,
  });

  final int winnerIndex;
  final int pointsEarned;
  final bool matchEnded;
}
