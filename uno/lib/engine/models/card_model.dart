import '../../core/configuration/game_config.dart';

/// Four card colors in exact `uno_vertical` order (`gameData.colors` & `item_colors.png` frames 0..3).
enum CardColor {
  red,
  blue,
  yellow,
  green,
}

/// All card types in `uno_vertical` CLASSIC and SPECIAL modes.
enum CardType {
  number,
  draw2,
  reverse,
  skip,
  wild,
  wilddraw4,
  truesight,
  oneforme,
  devildeal,
  charity,
  targeteddraw2,
  eliminatedplayer,
  frozencolor,
}

extension CardTypeX on CardType {
  bool get isColoredAction =>
      this == CardType.draw2 ||
      this == CardType.reverse ||
      this == CardType.skip;

  bool get isClassicWild =>
      this == CardType.wild || this == CardType.wilddraw4;

  bool get isSpecialWild =>
      this == CardType.truesight ||
      this == CardType.oneforme ||
      this == CardType.devildeal ||
      this == CardType.charity ||
      this == CardType.targeteddraw2 ||
      this == CardType.eliminatedplayer ||
      this == CardType.frozencolor;

  bool get isWildOrSpecial => isClassicWild || isSpecialWild;

  /// Matches `gameData.excludeMatch` (`wilds` + `specials`).
  bool get excludesMatchUpdate => isWildOrSpecial;

  /// Matches `gameData.excludeFirst` (`wilddraw4` + `specials`).
  bool get excludesFirstDiscard =>
      this == CardType.wilddraw4 || isSpecialWild;

  int get pointValue {
    if (this == CardType.number) return 0; // overridden by CardModel.value
    if (isColoredAction) return 20;
    return 50;
  }

  /// Display text matching `cards_arr` in `uno_vertical/js/game.js`.
  String get bannerText => switch (this) {
        CardType.number => '',
        CardType.draw2 => 'DRAW 2 CARDS',
        CardType.reverse => 'REVERSE TURN',
        CardType.skip => 'SKIP TURN',
        CardType.wild => 'WILD CARD',
        CardType.wilddraw4 => 'DRAW 4 CARDS',
        CardType.truesight => 'REVEAL PLAYER CARDS',
        CardType.oneforme => 'DRAW 1 CARD',
        CardType.devildeal => 'REVERSE, SKIP AND DRAW 2 CARDS',
        CardType.charity => 'HAND 2 CARDS TO TARGETED PLAYER',
        CardType.targeteddraw2 => 'DRAW 2 CARDS TO TARGETED PLAYER',
        CardType.eliminatedplayer => 'ELIMINATE PLAYER',
        CardType.frozencolor => 'FROZEN COLOR FOR A TURN',
      };

  /// Icon asset path inside `assets/images/icons/`, or null for number cards.
  String? get statusIconAsset => switch (this) {
        CardType.number => null,
        CardType.draw2 => 'assets/images/icons/icon_draw2.png',
        CardType.reverse => 'assets/images/icons/icon_reverse.png',
        CardType.skip => 'assets/images/icons/icon_skip.png',
        CardType.wild => 'assets/images/icons/icon_wild.png',
        CardType.wilddraw4 => 'assets/images/icons/icon_wilddraw4.png',
        CardType.truesight => 'assets/images/icons/icon_truesight.png',
        CardType.oneforme => 'assets/images/icons/icon_oneforme.png',
        CardType.devildeal => 'assets/images/icons/icon_devildeal.png',
        CardType.charity => 'assets/images/icons/icon_charity.png',
        CardType.targeteddraw2 => 'assets/images/icons/icon_targeteddraw2.png',
        CardType.eliminatedplayer =>
          'assets/images/icons/icon_eliminatedplayer.png',
        CardType.frozencolor => 'assets/images/icons/icon_frozencolor.png',
      };
}

/// Immutable card definition with deterministic unique ID for a round's deck.
class CardModel {
  const CardModel({
    required this.id,
    required this.type,
    this.color,
    this.numberValue,
  });

  final int id;
  final CardType type;
  final CardColor? color;
  final int? numberValue;

  int get points =>
      type == CardType.number ? (numberValue ?? 0) : type.pointValue;

  String get backAsset => 'assets/cards/uno_card_back_side.png';

  String? get colorBackgroundAsset =>
      color == null ? null : 'assets/cards/theme_${color!.name}_bg.png';

  String get faceAsset {
    switch (type) {
      case CardType.number:
        return 'assets/cards/theme_${color!.name}_$numberValue.png';
      case CardType.draw2:
        return 'assets/cards/theme_${color!.name}_draw.png';
      case CardType.reverse:
        return 'assets/cards/theme_${color!.name}_reverse.png';
      case CardType.skip:
        return 'assets/cards/theme_${color!.name}_skip.png';
      case CardType.wild:
        return 'assets/cards/theme_wild.png';
      case CardType.wilddraw4:
        return 'assets/cards/theme_wilddraw.png';
      case CardType.truesight:
      case CardType.oneforme:
      case CardType.devildeal:
      case CardType.charity:
      case CardType.targeteddraw2:
      case CardType.eliminatedplayer:
      case CardType.frozencolor:
        return 'assets/cards/theme_${type.name}.png';
    }
  }

  /// Helper used by `DeckBuilder` to build the exact `uno_vertical` deck.
  static List<CardModel> buildStandardDeck(GameMode mode) {
    final cards = <CardModel>[];
    var id = 0;
    const numberPattern = [
      0, 1, 1, 2, 2, 3, 3, 4, 4, 5, 5, 6, 6, 7, 7, 8, 8, 9, 9,
    ];
    const coloredActions = [
      CardType.draw2,
      CardType.reverse,
      CardType.skip,
    ];
    const wilds = [
      CardType.wild,
      CardType.wilddraw4,
    ];
    const specials = [
      CardType.truesight,
      CardType.oneforme,
      CardType.devildeal,
      CardType.charity,
      CardType.targeteddraw2,
      CardType.eliminatedplayer,
      CardType.frozencolor,
    ];

    for (final c in CardColor.values) {
      for (final n in numberPattern) {
        cards.add(CardModel(
          id: id++,
          type: CardType.number,
          color: c,
          numberValue: n,
        ));
      }
      for (var copy = 0; copy < 2; copy++) {
        for (final action in coloredActions) {
          cards.add(CardModel(id: id++, type: action, color: c));
        }
      }
      for (final wild in wilds) {
        cards.add(CardModel(id: id++, type: wild));
      }
    }

    if (mode == GameMode.special) {
      for (final special in specials) {
        cards.add(CardModel(id: id++, type: special));
      }
    }
    return cards;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.name,
        if (color != null) 'color': color!.name,
        if (numberValue != null) 'numberValue': numberValue,
      };

  static CardModel fromJson(Map<String, dynamic> json) {
    final typeName = json['type'] as String;
    final colorName = json['color'] as String?;
    return CardModel(
      id: (json['id'] as num).toInt(),
      type: CardType.values.byName(typeName),
      color: colorName == null ? null : CardColor.values.byName(colorName),
      numberValue: (json['numberValue'] as num?)?.toInt(),
    );
  }

  @override
  String toString() =>
      'CardModel($id, ${color?.name ?? "none"}, ${type.name}${numberValue ?? ""})';
}
