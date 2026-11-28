import 'card_colour.dart';
import 'card_type.dart';

/// An immutable physical card instance in the UNO X deck.
///
/// Every card instance carries a unique [id] so duplicate face cards (such as
/// two Red 5s or four Wilds) remain distinguishable physical entities across
/// hands, the draw pile, and the discard pile.
class UnoCard {
  UnoCard({required this.id, required this.type, this.colour, this.number}) {
    if (id.trim().isEmpty) {
      throw ArgumentError.value(id, 'id', 'Card id must not be empty.');
    }
    if (type == CardType.number) {
      if (colour == null) {
        throw ArgumentError('Number cards must have a printed colour.');
      }
      if (number == null || number! < 0 || number! > 9) {
        throw ArgumentError.value(
          number,
          'number',
          'Number cards must have a numeric value from 0 to 9.',
        );
      }
    } else if (type.isColouredAction) {
      if (colour == null) {
        throw ArgumentError('${type.name} cards must have a printed colour.');
      }
      if (number != null) {
        throw ArgumentError('${type.name} cards must not have a number.');
      }
    } else {
      // Wild / Wild +4
      if (colour != null) {
        throw ArgumentError(
          '${type.name} cards must not have a printed colour.',
        );
      }
      if (number != null) {
        throw ArgumentError('${type.name} cards must not have a number.');
      }
    }
  }

  /// Unique physical identifier for this card instance.
  final String id;

  /// Semantic card type.
  final CardType type;

  /// Printed suit colour; always `null` for [CardType.wild] and
  /// [CardType.wildDrawFour], and non-null for all other types.
  final CardColour? colour;

  /// Numeric face value (`0`–`9`) when [type] is [CardType.number]; otherwise `null`.
  final int? number;

  /// Human-readable description suitable for logs and diagnostics.
  String get label {
    final colourPrefix = colour != null ? '${colour!.name} ' : '';
    return switch (type) {
      CardType.number => '$colourPrefix$number',
      CardType.skip => '${colourPrefix}skip',
      CardType.reverse => '${colourPrefix}reverse',
      CardType.drawTwo => '$colourPrefix+2',
      CardType.wild => 'wild',
      CardType.wildDrawFour => 'wild +4',
      CardType.skipEveryone => '${colourPrefix}skip everyone',
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UnoCard &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          type == other.type &&
          colour == other.colour &&
          number == other.number;

  @override
  int get hashCode => Object.hash(id, type, colour, number);

  @override
  String toString() => 'UnoCard($id: $label)';
}
