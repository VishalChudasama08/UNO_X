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

  Map<String, dynamic> toJson() => {
        'action': action.name,
        'reverseTurn': reverseTurn,
        'reverseCount': reverseCount,
        'targetDrawCards': targetDrawCards,
        'targetDrawCard': targetDrawCard,
        'played': played,
        'continuePlay': continuePlay,
      };

  static TurnQueueAction fromJson(Map<String, dynamic> json) => TurnQueueAction(
        action: CardType.values.byName(json['action'] as String),
        reverseTurn: json['reverseTurn'] as bool? ?? false,
        reverseCount: (json['reverseCount'] as num?)?.toInt() ?? 0,
        targetDrawCards: (json['targetDrawCards'] as num?)?.toInt() ?? 0,
        targetDrawCard: json['targetDrawCard'] as bool? ?? false,
        played: json['played'] as bool? ?? false,
        continuePlay: json['continuePlay'] as bool? ?? false,
      );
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

  Map<String, dynamic> toJson() => {
        'count': count,
        'type': type.name,
        if (color != null) 'color': color!.name,
        if (lastColor != null) 'lastColor': lastColor!.name,
        if (numberValue != null) 'numberValue': numberValue,
        'active': active,
      };

  void applyJson(Map<String, dynamic> json) {
    count = (json['count'] as num).toInt();
    type = CardType.values.byName(json['type'] as String);
    final cName = json['color'] as String?;
    final lName = json['lastColor'] as String?;
    color = cName == null ? null : CardColor.values.byName(cName);
    lastColor = lName == null ? null : CardColor.values.byName(lName);
    numberValue = (json['numberValue'] as num?)?.toInt();
    active = json['active'] as bool? ?? true;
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

  Map<String, dynamic> toJson() => {
        'currentPlayer': currentPlayer,
        'actionEnabled': actionEnabled,
        'reverse': reverse,
        'reverseTurn': reverseTurn,
        'reverseCount': reverseCount,
        'skip': skip,
        'highlight': highlight,
        'played': played,
        'pickColors': pickColors,
        'drawCount': drawCount,
        'drawCards': drawCards,
        'drawCardsTotal': drawCardsTotal,
        'drawCardsCount': drawCardsCount,
        'drawCardEnabled': drawCardEnabled,
        'loseTurn': loseTurn,
        'continuePlay': continuePlay,
        'penalty': penalty,
        'penaltyCards': penaltyCards,
        'revealCard': revealCard,
        'targetPlayerAim': targetPlayerAim,
        if (targetPlayer != null) 'targetPlayer': targetPlayer,
        'targetDrawCards': targetDrawCards,
        'targetDrawCard': targetDrawCard,
        'giveCards': giveCards,
        'giveCard': giveCard,
        'removePlayer': removePlayer,
        'frozenPick': frozenPick,
        'frozenColor': frozenColor,
        'frozenResetPlayer': frozenResetPlayer,
        'frozenSkip': frozenSkip,
        'emptyDeckPassStreak': emptyDeckPassStreak,
        if (lastCardType != null) 'lastCardType': lastCardType!.name,
        'queue': [for (final q in queue) q.toJson()],
      };

  void applyJson(Map<String, dynamic> json) {
    currentPlayer = (json['currentPlayer'] as num).toInt();
    actionEnabled = json['actionEnabled'] as bool? ?? false;
    animating = false;
    reverse = json['reverse'] as bool? ?? false;
    reverseTurn = json['reverseTurn'] as bool? ?? false;
    reverseCount = (json['reverseCount'] as num?)?.toInt() ?? 0;
    skip = json['skip'] as bool? ?? false;
    highlight = json['highlight'] as bool? ?? false;
    played = json['played'] as bool? ?? false;
    pickColors = json['pickColors'] as bool? ?? false;
    drawCount = (json['drawCount'] as num?)?.toInt() ?? 0;
    drawCards = (json['drawCards'] as num?)?.toInt() ?? 0;
    drawCardsTotal = (json['drawCardsTotal'] as num?)?.toInt() ?? 0;
    drawCardsCount = (json['drawCardsCount'] as num?)?.toInt() ?? 0;
    drawCardEnabled = json['drawCardEnabled'] as bool? ?? false;
    loseTurn = json['loseTurn'] as bool? ?? false;
    continuePlay = json['continuePlay'] as bool? ?? false;
    penalty = json['penalty'] as bool? ?? false;
    penaltyCards = (json['penaltyCards'] as num?)?.toInt() ?? 0;
    revealCard = json['revealCard'] as bool? ?? false;
    targetPlayerAim = json['targetPlayerAim'] as bool? ?? false;
    targetPlayer = (json['targetPlayer'] as num?)?.toInt();
    targetDrawCards = (json['targetDrawCards'] as num?)?.toInt() ?? 0;
    targetDrawCard = json['targetDrawCard'] as bool? ?? false;
    giveCards = (json['giveCards'] as num?)?.toInt() ?? 0;
    giveCard = json['giveCard'] as bool? ?? false;
    removePlayer = json['removePlayer'] as bool? ?? false;
    frozenPick = json['frozenPick'] as bool? ?? false;
    frozenColor = json['frozenColor'] as bool? ?? false;
    frozenResetPlayer = (json['frozenResetPlayer'] as num?)?.toInt() ?? -1;
    frozenSkip = json['frozenSkip'] as bool? ?? false;
    emptyDeckPassStreak = (json['emptyDeckPassStreak'] as num?)?.toInt() ?? 0;
    final lct = json['lastCardType'] as String?;
    lastCardType = lct == null ? null : CardType.values.byName(lct);
    queue
      ..clear()
      ..addAll(
        (json['queue'] as List<dynamic>? ?? const [])
            .map((e) => TurnQueueAction.fromJson(e as Map<String, dynamic>)),
      );
  }
}
