import 'card_model.dart';

/// Queued follow-up action emitted by `devildeal` or `targeteddraw2`.
class TurnQueueAction {
  const TurnQueueAction({
    required this.action,
    this.reverseTurn = false,
    this.reverseCount = 0,
    this.targetDrawCards = 0,
    this.targetDrawCard = false,
    this.played = false,
    this.continuePlay = false,
  });

  final CardType action;
  final bool reverseTurn;
  final int reverseCount;
  final int targetDrawCards;
  final bool targetDrawCard;
  final bool played;
  final bool continuePlay;
}

/// Current discard match state (`gameData.match` in `uno_vertical/js/game.js`).
class MatchState {
  int count = 0;
  CardType type = CardType.number;
  CardColor? color;
  CardColor? lastColor;
  int? numberValue;
  bool active = true;

  void reset() {
    count = 0;
    type = CardType.number;
    color = null;
    lastColor = null;
    numberValue = null;
    active = true;
  }
}

/// Per-turn flags and queues (`gameData.turn` in `uno_vertical/js/game.js`).
class TurnState {
  int currentPlayer = 0;
  bool actionEnabled = false;
  bool animating = false;
  bool reverse = false;
  bool reverseTurn = false;
  int reverseCount = 0;
  bool skip = false;
  bool highlight = false;
  bool played = false;
  bool pickColors = false;
  int drawCount = 0;
  int drawCards = 0;
  int drawCardsTotal = 0;
  int drawCardsCount = 0;
  bool drawCardEnabled = false;
  bool loseTurn = false;
  bool continuePlay = false;
  bool penalty = false;
  int penaltyCards = 0;
  bool revealCard = false;
  bool targetPlayerAim = false;
  int? targetPlayer;
  int targetDrawCards = 0;
  bool targetDrawCard = false;
  int giveCards = 0;
  bool giveCard = false;
  bool removePlayer = false;
  bool frozenPick = false;
  bool frozenColor = false;
  int frozenResetPlayer = -1;
  bool frozenSkip = false;
  int emptyDeckPassStreak = 0;
  CardType? lastCardType;
  final List<TurnQueueAction> queue = [];

  void resetForRound() {
    currentPlayer = 0;
    actionEnabled = false;
    animating = false;
    reverse = false;
    reverseTurn = false;
    reverseCount = 0;
    skip = false;
    highlight = false;
    played = false;
    pickColors = false;
    drawCount = 0;
    drawCards = 0;
    drawCardsTotal = 0;
    drawCardsCount = 0;
    drawCardEnabled = false;
    loseTurn = false;
    continuePlay = false;
    penalty = false;
    penaltyCards = 0;
    revealCard = false;
    targetPlayerAim = false;
    targetPlayer = null;
    targetDrawCards = 0;
    targetDrawCard = false;
    giveCards = 0;
    giveCard = false;
    removePlayer = false;
    frozenPick = false;
    frozenColor = false;
    frozenResetPlayer = -1;
    frozenSkip = false;
    emptyDeckPassStreak = 0;
    lastCardType = null;
    queue.clear();
  }

  void beginTurnReset() {
    highlight = true;
    played = false;
    drawCount = 0;
    drawCardsCount = 0;
    drawCardEnabled = false;
    loseTurn = false;
    continuePlay = false;
    penalty = false;
  }
}
