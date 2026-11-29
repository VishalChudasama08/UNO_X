import '../../engine/uno_x_engine.dart';
import '../models/cpu_context.dart';

/// Public threat assessment derived strictly from [PlayerPerspectiveSnapshot]
/// and sanitized [PublicPlayRecord]s.
class ThreatAssessment {
  const ThreatAssessment({
    required this.activeCount,
    required this.nextPlayer,
    required this.previousPlayer,
    required this.activeOpponents,
    required this.minOpponentCardCount,
    required this.maxOpponentThreat,
  });

  final int activeCount;
  final PlayerSummary? nextPlayer;
  final PlayerSummary? previousPlayer;
  final List<PlayerSummary> activeOpponents;
  final int minOpponentCardCount;
  final double maxOpponentThreat;

  double get nextPlayerThreat => threatFor(nextPlayer);
  double get previousPlayerThreat => threatFor(previousPlayer);

  /// Normalized threat level in `[0.0, 1.0]` based solely on public card count.
  static double threatFor(PlayerSummary? player) {
    if (player == null || player.isFinished) return 0.0;
    return switch (player.cardCount) {
      <= 1 => 1.0,
      2 => 0.65,
      3 => 0.30,
      _ => 0.0,
    };
  }
}

/// Evaluates opponent threats and public colour weaknesses without inspecting
/// any private opponent hands.
class ThreatEvaluator {
  const ThreatEvaluator._();

  static ThreatAssessment assess(PlayerPerspectiveSnapshot snapshot) {
    final activePlayers = snapshot.players
        .where((p) => p.isActive)
        .toList(growable: false);
    final activeOpponents = activePlayers
        .where((p) => p.id != snapshot.viewerPlayerId)
        .toList(growable: false);

    final nextPlayer = _adjacentActivePlayer(
      players: snapshot.players,
      fromPlayerId: snapshot.viewerPlayerId,
      direction: snapshot.direction,
    );
    final previousPlayer = _adjacentActivePlayer(
      players: snapshot.players,
      fromPlayerId: snapshot.viewerPlayerId,
      direction: snapshot.direction.reversed,
    );

    var minCards = 999;
    var maxThreat = 0.0;
    for (final opp in activeOpponents) {
      if (opp.cardCount < minCards) minCards = opp.cardCount;
      final t = ThreatAssessment.threatFor(opp);
      if (t > maxThreat) maxThreat = t;
    }

    return ThreatAssessment(
      activeCount: activePlayers.length,
      nextPlayer: nextPlayer,
      previousPlayer: previousPlayer,
      activeOpponents: activeOpponents,
      minOpponentCardCount: activeOpponents.isEmpty ? 0 : minCards,
      maxOpponentThreat: maxThreat,
    );
  }

  /// Estimates how often [playerId] drew without playing when [colour] was
  /// likely active, based solely on public play history.
  static Map<CardColour, int> publicColourMissesFor({
    required String playerId,
    required List<PublicPlayRecord> history,
  }) {
    final misses = <CardColour, int>{};
    CardColour? lastKnownColour;

    for (final record in history) {
      if (record.activeColourAfter != null) {
        lastKnownColour = record.activeColourAfter;
      }
      if (record.playerId == playerId &&
          record.drewWithoutPlaying &&
          lastKnownColour != null) {
        misses[lastKnownColour] = (misses[lastKnownColour] ?? 0) + 1;
      }
    }
    return misses;
  }

  static PlayerSummary? _adjacentActivePlayer({
    required List<PlayerSummary> players,
    required String fromPlayerId,
    required TurnDirection direction,
  }) {
    if (players.isEmpty) return null;
    final start = players.indexWhere((p) => p.id == fromPlayerId);
    if (start == -1) return null;

    final step = direction == TurnDirection.clockwise ? 1 : -1;
    final count = players.length;
    for (var offset = 1; offset < count; offset++) {
      final raw = (start + step * offset) % count;
      final idx = raw < 0 ? raw + count : raw;
      final candidate = players[idx];
      if (candidate.isActive && candidate.id != fromPlayerId) {
        return candidate;
      }
    }
    return null;
  }
}
