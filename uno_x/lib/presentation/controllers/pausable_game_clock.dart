import '../../engine/uno_x_engine.dart';

/// Wall-clock-backed [GameClock] that freezes elapsed time while paused so a
/// human player is never penalized for pausing during an UNO declaration window.
class PausableGameClock implements GameClock {
  PausableGameClock({DateTime Function()? wallNow})
    : _wallNow = wallNow ?? DateTime.now;

  final DateTime Function() _wallNow;
  Duration _pausedAccumulated = Duration.zero;
  DateTime? _pausedAt;

  bool get isPaused => _pausedAt != null;

  @override
  DateTime now() {
    final currentWall = _wallNow();
    final extraPaused = _pausedAt != null
        ? currentWall.difference(_pausedAt!)
        : Duration.zero;
    return currentWall.subtract(_pausedAccumulated + extraPaused);
  }

  void pause() {
    _pausedAt ??= _wallNow();
  }

  void resume() {
    final pausedStart = _pausedAt;
    if (pausedStart == null) return;
    _pausedAccumulated += _wallNow().difference(pausedStart);
    _pausedAt = null;
  }
}
