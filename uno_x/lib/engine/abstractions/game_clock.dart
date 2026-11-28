/// Injectable clock abstraction for deterministic time-based rules such as
/// the UNO declaration timeout window.
abstract interface class GameClock {
  /// Returns the current timestamp.
  DateTime now();
}

/// Production clock backed by [DateTime.now].
final class SystemGameClock implements GameClock {
  const SystemGameClock();

  @override
  DateTime now() => DateTime.now();
}

/// Manually controllable clock for deterministic unit tests.
final class FakeGameClock implements GameClock {
  FakeGameClock([DateTime? initialTime])
    : _current = initialTime ?? DateTime.utc(2026, 1, 1);

  DateTime _current;

  @override
  DateTime now() => _current;

  /// Advances the fake clock forward by [duration].
  ///
  /// Throws [ArgumentError] if [duration] is negative.
  void advance(Duration duration) {
    if (duration.isNegative) {
      throw ArgumentError.value(
        duration,
        'duration',
        'Cannot advance FakeGameClock backwards.',
      );
    }
    _current = _current.add(duration);
  }
}
