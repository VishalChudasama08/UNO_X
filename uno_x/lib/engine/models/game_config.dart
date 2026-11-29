import 'player.dart';

/// Descriptor for a player participating in a new UNO X game.
class PlayerSetup {
  PlayerSetup({required this.id, required this.name, required this.kind}) {
    if (id.trim().isEmpty) {
      throw ArgumentError.value(id, 'id', 'Player id must not be empty.');
    }
    if (name.trim().isEmpty) {
      throw ArgumentError.value(name, 'name', 'Player name must not be empty.');
    }
  }

  final String id;
  final String name;
  final PlayerKind kind;
}

/// Validated configuration required to start an UNO X match.
///
/// Enforces 2–4 total players with exactly one human and one to three CPUs.
class GameConfig {
  GameConfig({required List<PlayerSetup> players})
    : players = List<PlayerSetup>.unmodifiable(players) {
    final counts = _validateCommon(this.players);
    if (counts.humanCount != 1) {
      throw ArgumentError(
        'UNO X requires exactly 1 human player, received ${counts.humanCount}.',
      );
    }
    if (counts.cpuCount < 1 || counts.cpuCount > 3) {
      throw ArgumentError(
        'UNO X requires 1 to 3 CPU players, received ${counts.cpuCount}.',
      );
    }
  }

  GameConfig._internal({required List<PlayerSetup> players})
    : players = List<PlayerSetup>.unmodifiable(players) {
    _validateCommon(this.players);
  }

  /// Convenience factory for a standard match with 1 human and [cpuCount] CPUs.
  factory GameConfig.standard({
    String humanId = 'human',
    String humanName = 'You',
    required int cpuCount,
    List<String>? cpuNames,
  }) {
    if (cpuCount < 1 || cpuCount > 3) {
      throw ArgumentError.value(
        cpuCount,
        'cpuCount',
        'CPU count must be between 1 and 3.',
      );
    }
    final setups = <PlayerSetup>[
      PlayerSetup(id: humanId, name: humanName, kind: PlayerKind.human),
      for (var i = 0; i < cpuCount; i++)
        PlayerSetup(
          id: 'cpu_${i + 1}',
          name: (cpuNames != null && i < cpuNames.length)
              ? cpuNames[i]
              : 'CPU ${i + 1}',
          kind: PlayerKind.cpu,
        ),
    ];
    return GameConfig(players: setups);
  }

  /// Simulation-only factory creating 2–4 all-CPU seats so automated
  /// CPU-vs-CPU test harnesses exercise genuine CPU automatic UNO behaviour
  /// across every seat without altering user-facing [GameConfig] validation.
  factory GameConfig.allCpuSimulation({
    required int cpuCount,
    List<String>? cpuNames,
  }) {
    if (cpuCount < minPlayers || cpuCount > maxPlayers) {
      throw ArgumentError.value(
        cpuCount,
        'cpuCount',
        'Simulation CPU count must be between $minPlayers and $maxPlayers.',
      );
    }
    final setups = <PlayerSetup>[
      for (var i = 0; i < cpuCount; i++)
        PlayerSetup(
          id: 'cpu_${i + 1}',
          name: (cpuNames != null && i < cpuNames.length)
              ? cpuNames[i]
              : 'CPU ${i + 1}',
          kind: PlayerKind.cpu,
        ),
    ];
    return GameConfig._internal(players: setups);
  }

  static ({int humanCount, int cpuCount}) _validateCommon(
    List<PlayerSetup> players,
  ) {
    if (players.length < minPlayers || players.length > maxPlayers) {
      throw ArgumentError(
        'UNO X requires $minPlayers to $maxPlayers players, '
        'received ${players.length}.',
      );
    }

    final ids = <String>{};
    var humanCount = 0;
    var cpuCount = 0;

    for (final player in players) {
      if (!ids.add(player.id)) {
        throw ArgumentError(
          'Duplicate player id "${player.id}" in GameConfig.',
        );
      }
      if (player.kind == PlayerKind.human) {
        humanCount++;
      } else {
        cpuCount++;
      }
    }

    return (humanCount: humanCount, cpuCount: cpuCount);
  }

  static const int minPlayers = 2;
  static const int maxPlayers = 4;
  static const int initialHandSize = 7;

  /// Ordered list of seat configurations around the table.
  final List<PlayerSetup> players;
}
