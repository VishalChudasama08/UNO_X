/// Distinct card types in the 116-card UNO X deck.
///
/// [skip], [reverse], and [skipEveryone] are intentionally separate types
/// because their gameplay semantics differ.
enum CardType {
  number,
  skip,
  reverse,
  drawTwo,
  wild,
  wildDrawFour,
  skipEveryone;

  /// Whether this card type has no printed suit colour.
  bool get isWild => this == wild || this == wildDrawFour;

  /// Whether this card type is a non-number coloured action card.
  bool get isColouredAction =>
      this == skip ||
      this == reverse ||
      this == drawTwo ||
      this == skipEveryone;

  /// Whether this card type requires a printed [CardColour].
  bool get requiresColour => !isWild;
}
