import 'package:flutter_test/flutter_test.dart';
import 'package:uno_x/engine/uno_x_engine.dart';

void main() {
  group('DeckBuilder (116-card exact deck)', () {
    late List<UnoCard> deck;

    setUp(() {
      deck = DeckBuilder.buildStandardDeck();
    });

    test('contains exactly 116 cards and passes DeckBuilder.validateDeck', () {
      expect(deck.length, equals(116));
      final validation = DeckBuilder.validateDeck(deck);
      expect(validation.isValid, isTrue, reason: validation.errors.join('\n'));
    });

    test('contains 76 number cards (one 0 and two 1-9 per colour)', () {
      final numberCards = deck.where((c) => c.type == CardType.number).toList();
      expect(numberCards.length, equals(76));

      for (final colour in CardColour.values) {
        final byColour = numberCards.where((c) => c.colour == colour).toList();
        expect(byColour.length, equals(19));
        expect(byColour.where((c) => c.number == 0).length, equals(1));
        for (var n = 1; n <= 9; n++) {
          expect(byColour.where((c) => c.number == n).length, equals(2));
        }
      }
    });

    test('contains 24 normal coloured action cards (2 Skip, 2 Reverse, 2 +2 per colour)', () {
      final skips = deck.where((c) => c.type == CardType.skip).toList();
      final reverses = deck.where((c) => c.type == CardType.reverse).toList();
      final drawTwos = deck.where((c) => c.type == CardType.drawTwo).toList();

      expect(skips.length, equals(8));
      expect(reverses.length, equals(8));
      expect(drawTwos.length, equals(8));
      expect(skips.length + reverses.length + drawTwos.length, equals(24));

      for (final colour in CardColour.values) {
        expect(skips.where((c) => c.colour == colour).length, equals(2));
        expect(reverses.where((c) => c.colour == colour).length, equals(2));
        expect(drawTwos.where((c) => c.colour == colour).length, equals(2));
      }
    });

    test('contains 4 ordinary Wild and 4 Wild Draw Four (+4) cards', () {
      final wilds = deck.where((c) => c.type == CardType.wild).toList();
      final wild4s = deck
          .where((c) => c.type == CardType.wildDrawFour)
          .toList();

      expect(wilds.length, equals(4));
      expect(wild4s.length, equals(4));
      expect(wilds.every((c) => c.colour == null && c.number == null), isTrue);
      expect(wild4s.every((c) => c.colour == null && c.number == null), isTrue);
    });

    test('contains 8 custom Skip Everyone cards (2 per colour)', () {
      final skipEveryones = deck
          .where((c) => c.type == CardType.skipEveryone)
          .toList();
      expect(skipEveryones.length, equals(8));

      for (final colour in CardColour.values) {
        expect(
          skipEveryones.where((c) => c.colour == colour).length,
          equals(2),
        );
      }
    });

    test('has 27 coloured cards per colour and unique instance IDs', () {
      for (final colour in CardColour.values) {
        expect(deck.where((c) => c.colour == colour).length, equals(27));
      }
      final ids = deck.map((c) => c.id).toSet();
      expect(ids.length, equals(116));
    });

    test('UnoCard rejects invalid colour/type/number combinations', () {
      expect(() => UnoCard(id: '', type: CardType.wild), throwsArgumentError);
      expect(
        () => UnoCard(
          id: 'bad_num_1',
          type: CardType.number,
          colour: CardColour.red,
        ),
        throwsArgumentError,
      );
      expect(
        () => UnoCard(id: 'bad_num_2', type: CardType.number, number: 5),
        throwsArgumentError,
      );
      expect(
        () => UnoCard(
          id: 'bad_num_3',
          type: CardType.number,
          colour: CardColour.red,
          number: 10,
        ),
        throwsArgumentError,
      );
      expect(
        () => UnoCard(id: 'bad_skip', type: CardType.skip),
        throwsArgumentError,
      );
      expect(
        () => UnoCard(
          id: 'bad_skip_num',
          type: CardType.skip,
          colour: CardColour.blue,
          number: 1,
        ),
        throwsArgumentError,
      );
      expect(
        () => UnoCard(
          id: 'bad_wild_col',
          type: CardType.wild,
          colour: CardColour.green,
        ),
        throwsArgumentError,
      );
      expect(
        () => UnoCard(
          id: 'bad_wild4_num',
          type: CardType.wildDrawFour,
          number: 4,
        ),
        throwsArgumentError,
      );
    });
  });
}
