import 'card_model.dart';

/// Seat orientation around the table matching `resizeGameLayout()`.
enum SeatDirection {
  bottom,
  top,
  left,
  right,
}

/// State of a single player (seat 0 = Human, seats 1..3 = CPU).
class PlayerState {
  PlayerState({
    required this.index,
    required this.name,
    required this.isHuman,
    this.score = 0,
    this.active = true,
    this.unoCalled = false,
    List<CardModel>? hand,
  }) : hand = hand ?? <CardModel>[];

  final int index;
  final String name;
  final bool isHuman;
  int score;
  bool active;
  bool unoCalled;
  final List<CardModel> hand;

  int get handPoints => hand.fold(0, (sum, card) => sum + card.points);

  void resetForRound() {
    hand.clear();
    active = true;
    unoCalled = false;
  }

  Map<String, dynamic> toJson() => {
        'index': index,
        'name': name,
        'isHuman': isHuman,
        'score': score,
        'active': active,
        'unoCalled': unoCalled,
        'hand': [for (final c in hand) c.toJson()],
      };

  static PlayerState fromJson(Map<String, dynamic> json) {
    final handList = (json['hand'] as List<dynamic>)
        .map((e) => CardModel.fromJson(e as Map<String, dynamic>))
        .toList();
    return PlayerState(
      index: (json['index'] as num).toInt(),
      name: json['name'] as String,
      isHuman: json['isHuman'] as bool,
      score: (json['score'] as num).toInt(),
      active: json['active'] as bool,
      unoCalled: json['unoCalled'] as bool,
      hand: handList,
    );
  }
}
