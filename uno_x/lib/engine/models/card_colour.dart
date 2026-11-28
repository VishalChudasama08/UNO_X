/// The four coloured suits in UNO X.
///
/// Colourless cards ([CardType.wild] and [CardType.wildDrawFour]) have a `null`
/// printed colour; the active colour selected after playing them is tracked
/// separately on the game state.
enum CardColour { red, green, blue, yellow }
