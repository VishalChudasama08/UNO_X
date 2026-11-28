import 'dart:math';

/// Injectable randomness abstraction for deterministic testing and isolated RNG.
///
/// Normal gameplay must use [SystemRandomSource] (which never uses a fixed
/// seed). Tests and simulations may inject [SeededRandomSource] for
/// reproducible shuffles and sequences.
abstract interface class RandomSource {
  /// Returns a non-negative random integer uniformly distributed in
  /// `0 <= result < max`.
  int nextInt(int max);

  /// Shuffles [items] in place using Fisher-Yates with this [RandomSource].
  void shuffle<T>(List<T> items) {
    for (var i = items.length - 1; i > 0; i--) {
      final j = nextInt(i + 1);
      final temp = items[i];
      items[i] = items[j];
      items[j] = temp;
    }
  }
}

/// Production [RandomSource] backed by `dart:math`'s unseeded [Random].
final class SystemRandomSource implements RandomSource {
  SystemRandomSource([Random? random]) : _random = random ?? Random();

  final Random _random;

  @override
  int nextInt(int max) => _random.nextInt(max);

  @override
  void shuffle<T>(List<T> items) {
    for (var i = items.length - 1; i > 0; i--) {
      final j = nextInt(i + 1);
      final temp = items[i];
      items[i] = items[j];
      items[j] = temp;
    }
  }
}

/// Deterministic [RandomSource] seeded with a fixed integer for tests.
final class SeededRandomSource implements RandomSource {
  SeededRandomSource(this.seed) : _random = Random(seed);

  final int seed;
  final Random _random;

  @override
  int nextInt(int max) => _random.nextInt(max);

  @override
  void shuffle<T>(List<T> items) {
    for (var i = items.length - 1; i > 0; i--) {
      final j = nextInt(i + 1);
      final temp = items[i];
      items[i] = items[j];
      items[j] = temp;
    }
  }
}
