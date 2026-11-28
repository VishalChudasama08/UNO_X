import '../models/card_colour.dart';
import '../models/card_type.dart';
import '../models/uno_card.dart';

/// Result of validating a candidate 116-card UNO X deck.
class DeckValidationResult {
  const DeckValidationResult({required this.errors});

  final List<String> errors;

  bool get isValid => errors.isEmpty;
}

/// Builds and validates the exact 116-card UNO X deck.
///
/// Deck breakdown:
/// - 76 number cards: per colour, one `0` and two each of `1`–`9` (19 × 4).
/// - 24 normal coloured action cards: per colour, two Skip, two Reverse, two +2 (6 × 4).
/// - 8 custom Skip Everyone cards: per colour, two Skip Everyone (2 × 4).
/// - 8 colourless Wild cards: 4 ordinary Wild + 4 Wild Draw Four (+4).
class DeckBuilder {
  const DeckBuilder._();

  static const int expectedTotalCards = 116;
  static const int expectedColouredCardsPerColour = 27;
  static const int expectedWildCards = 8;

  /// Creates a fresh unshuffled 116-card UNO X deck with unique instance IDs.
  static List<UnoCard> buildStandardDeck() {
    final cards = <UnoCard>[];

    for (final colour in CardColour.values) {
      // One 0 per colour.
      cards.add(
        UnoCard(
          id: '${colour.name}_0_0',
          type: CardType.number,
          colour: colour,
          number: 0,
        ),
      );

      // Two of each 1..9 per colour.
      for (var n = 1; n <= 9; n++) {
        for (var copy = 0; copy < 2; copy++) {
          cards.add(
            UnoCard(
              id: '${colour.name}_${n}_$copy',
              type: CardType.number,
              colour: colour,
              number: n,
            ),
          );
        }
      }

      // Two each of Skip, Reverse, Draw Two (+2), and Skip Everyone per colour.
      const actionTypes = [
        CardType.skip,
        CardType.reverse,
        CardType.drawTwo,
        CardType.skipEveryone,
      ];
      for (final actionType in actionTypes) {
        for (var copy = 0; copy < 2; copy++) {
          cards.add(
            UnoCard(
              id: '${colour.name}_${actionType.name}_$copy',
              type: actionType,
              colour: colour,
            ),
          );
        }
      }
    }

    // Four ordinary Wild and four Wild Draw Four (+4).
    for (var copy = 0; copy < 4; copy++) {
      cards.add(UnoCard(id: 'wild_$copy', type: CardType.wild));
      cards.add(UnoCard(id: 'wildDrawFour_$copy', type: CardType.wildDrawFour));
    }

    assert(cards.length == expectedTotalCards);
    return List<UnoCard>.unmodifiable(cards);
  }

  /// Validates that [cards] matches the exact 116-card UNO X composition.
  static DeckValidationResult validateDeck(List<UnoCard> cards) {
    final errors = <String>[];

    if (cards.length != expectedTotalCards) {
      errors.add('Expected $expectedTotalCards cards, found ${cards.length}.');
    }

    final seenIds = <String>{};
    for (final card in cards) {
      if (!seenIds.add(card.id)) {
        errors.add('Duplicate card ID detected: ${card.id}.');
      }
    }

    for (final colour in CardColour.values) {
      final colourCards = cards.where((c) => c.colour == colour).toList();
      if (colourCards.length != expectedColouredCardsPerColour) {
        errors.add(
          'Expected $expectedColouredCardsPerColour ${colour.name} cards, '
          'found ${colourCards.length}.',
        );
      }

      final zeroCount = colourCards
          .where((c) => c.type == CardType.number && c.number == 0)
          .length;
      if (zeroCount != 1) {
        errors.add('Expected 1 ${colour.name} 0, found $zeroCount.');
      }

      for (var n = 1; n <= 9; n++) {
        final count = colourCards
            .where((c) => c.type == CardType.number && c.number == n)
            .length;
        if (count != 2) {
          errors.add('Expected 2 ${colour.name} $n cards, found $count.');
        }
      }

      for (final actionType in const [
        CardType.skip,
        CardType.reverse,
        CardType.drawTwo,
        CardType.skipEveryone,
      ]) {
        final count = colourCards.where((c) => c.type == actionType).length;
        if (count != 2) {
          errors.add(
            'Expected 2 ${colour.name} ${actionType.name} cards, found $count.',
          );
        }
      }
    }

    final colourless = cards.where((c) => c.colour == null).toList();
    if (colourless.length != expectedWildCards) {
      errors.add(
        'Expected $expectedWildCards colourless cards, found ${colourless.length}.',
      );
    }

    final wildCount = cards.where((c) => c.type == CardType.wild).length;
    if (wildCount != 4) {
      errors.add('Expected 4 ordinary Wild cards, found $wildCount.');
    }

    final wildDrawFourCount = cards
        .where((c) => c.type == CardType.wildDrawFour)
        .length;
    if (wildDrawFourCount != 4) {
      errors.add('Expected 4 Wild +4 cards, found $wildDrawFourCount.');
    }

    return DeckValidationResult(errors: List<String>.unmodifiable(errors));
  }
}
