import '../models/card_colour.dart';
import '../models/card_type.dart';
import '../models/uno_card.dart';

/// Builds the exact 108-card Classic deck verified from Candidate A & B.
///
/// Composition per colour (Red, Green, Blue, Yellow — 25 cards each = 100):
/// - One `0`
/// - Two each of `1`..`9`
/// - Two `skip`
/// - Two `reverse`
/// - Two `drawTwo`
///
/// Colourless Wilds (8):
/// - Four `wild`
/// - Four `wildDrawFour`
///
/// Contains ZERO `skipEveryone` cards.
class ClassicDeckBuilder {
  const ClassicDeckBuilder._();

  static const int expectedTotalCards = 108;

  static List<UnoCard> buildClassicDeck() {
    final cards = <UnoCard>[];

    for (final colour in CardColour.values) {
      final c = colour.name;

      // One 0 per colour.
      cards.add(
        UnoCard(
          id: 'classic_${c}_num_0_a',
          type: CardType.number,
          colour: colour,
          number: 0,
        ),
      );

      // Two of each 1..9 per colour.
      for (var n = 1; n <= 9; n++) {
        for (final copy in const ['a', 'b']) {
          cards.add(
            UnoCard(
              id: 'classic_${c}_num_${n}_$copy',
              type: CardType.number,
              colour: colour,
              number: n,
            ),
          );
        }
      }

      // Two each of Skip, Reverse, Draw Two per colour.
      for (final type in const [
        CardType.skip,
        CardType.reverse,
        CardType.drawTwo,
      ]) {
        for (final copy in const ['a', 'b']) {
          cards.add(
            UnoCard(
              id: 'classic_${c}_${type.name}_$copy',
              type: type,
              colour: colour,
            ),
          );
        }
      }
    }

    // 4 Wild + 4 Wild Draw Four.
    for (var i = 1; i <= 4; i++) {
      cards.add(
        UnoCard(id: 'classic_wild_$i', type: CardType.wild, colour: null),
      );
      cards.add(
        UnoCard(
          id: 'classic_wild_draw_four_$i',
          type: CardType.wildDrawFour,
          colour: null,
        ),
      );
    }

    assert(cards.length == expectedTotalCards);
    return List<UnoCard>.unmodifiable(cards);
  }
}
