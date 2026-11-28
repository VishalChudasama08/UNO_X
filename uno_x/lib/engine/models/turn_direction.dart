/// Direction of turn progression around the table.
enum TurnDirection {
  clockwise,
  counterClockwise;

  /// Returns the opposite turn direction.
  TurnDirection get reversed =>
      this == clockwise ? counterClockwise : clockwise;
}
