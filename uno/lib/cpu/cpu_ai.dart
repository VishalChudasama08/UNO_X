import 'dart:math';

import '../core/configuration/game_config.dart';
import '../engine/models/card_model.dart';
import '../engine/models/player_state.dart';
import '../engine/models/turn_state.dart';
import '../engine/turns/turn_order_resolver.dart';
import 'cpu_decision_evaluator.dart';

/// Intelligence-driven fair CPU decision maker (`0%` random legal play up to `100%` optimal play).
/// Never accesses hidden opponent cards or draw pile contents.
class CpuAi {
  CpuAi({Random? random}) : _random = random ?? Random();

  final Random _random;

  /// Picks a legal card from [playableCards] according to [intelligence] (`0..100`).
  CardModel pickCard(
    List<CardModel> playableCards, {
    List<CardModel> hand = const [],
    MatchState? match,
    List<CpuOpponentSummary> opponents = const [],
    int activePlayerCount = 2,
    bool isFrozenColor = false,
    int intelligence = GameConfig.defaultCpuIntelligence,
  }) {
    if (playableCards.length <= 1 || match == null || hand.isEmpty) {
      final pool = List<CardModel>.from(playableCards)..shuffle(_random);
      return pool.first;
    }

    final context = CpuTurnContext.from(hand: hand, opponents: opponents);
    return _selectByIntelligence<CardModel>(
      candidates: playableCards,
      intelligence: intelligence,
      scorer: (card) => CpuDecisionEvaluator.scorePlayableCardWithContext(
        card: card,
        hand: hand,
        context: context,
        activePlayerCount: activePlayerCount,
        isFrozenColor: isFrozenColor,
      ),
    );
  }

  /// Picks a color for Wild / Wild Draw 4 / Frozen Color according to [intelligence].
  CardColor pickColor(
    List<CardModel> hand, {
    int intelligence = GameConfig.defaultCpuIntelligence,
  }) {
    final hasColoredCard = hand.any((c) => c.color != null);
    if (!hasColoredCard) {
      return CardColor.values[_random.nextInt(CardColor.values.length)];
    }

    return _selectByIntelligence<CardColor>(
      candidates: CardColor.values,
      intelligence: intelligence,
      scorer: (color) => CpuDecisionEvaluator.scoreColorChoice(
        color: color,
        hand: hand,
      ),
    );
  }

  /// Targets an active opponent cleanly based on visible hand counts & [intelligence].
  int pickTargetOpponent({
    required int currentPlayer,
    required List<PlayerState> players,
    bool isReversed = false,
    int intelligence = GameConfig.defaultCpuIntelligence,
  }) {
    final summaries = buildOpponentSummaries(
      currentPlayer: currentPlayer,
      players: players,
      isReversed: isReversed,
    );
    final activeSummaries = summaries.where((s) => s.active).toList();
    if (activeSummaries.isEmpty) return currentPlayer;

    final chosen = _selectByIntelligence<CpuOpponentSummary>(
      candidates: activeSummaries,
      intelligence: intelligence,
      scorer: (opp) => CpuDecisionEvaluator.scoreTargetOpponent(
        opponent: opp,
        prioritizeNextTurn: true,
      ),
    );
    return chosen.seatIndex;
  }

  /// Decides whether the CPU calls "UNO" before ending a 1-card turn.
  /// Higher intelligence reduces careless missed-UNO mistakes while remaining fair.
  bool shouldCallUno({
    double? callProbability,
    int intelligence = GameConfig.defaultCpuIntelligence,
  }) {
    final pct = intelligence.clamp(0, 100) / 100.0;
    final prob = callProbability ?? (0.55 + pct * 0.40); // 55% at 0% .. 95% at 100%
    return _random.nextDouble() < prob;
  }

  /// Picks a card from CPU's own hand to give away during `charity`.
  CardModel pickCharityCard(
    List<CardModel> hand, {
    int intelligence = GameConfig.defaultCpuIntelligence,
  }) {
    if (hand.length <= 1) return hand.first;
    return _selectByIntelligence<CardModel>(
      candidates: hand,
      intelligence: intelligence,
      scorer: (card) => CpuDecisionEvaluator.scoreCharityGiveaway(
        card: card,
        hand: hand,
      ),
    );
  }

  /// Builds strictly non-peeking summaries (only seat index, active state, and hand count).
  static List<CpuOpponentSummary> buildOpponentSummaries({
    required int currentPlayer,
    required List<PlayerState> players,
    required bool isReversed,
  }) {
    if (players.isEmpty) return const [];
    final nextIdx = TurnOrderResolver.findNextActivePlayer(
      currentPlayer: currentPlayer,
      players: players,
      isReversed: isReversed,
    );
    final prevIdx = TurnOrderResolver.findNextActivePlayer(
      currentPlayer: currentPlayer,
      players: players,
      isReversed: !isReversed,
    );

    return [
      for (final p in players)
        if (p.index != currentPlayer)
          CpuOpponentSummary(
            seatIndex: p.index,
            cardCount: p.hand.length,
            active: p.active,
            isNextPlayer: p.index == nextIdx,
            isPreviousPlayer: p.index == prevIdx,
          ),
    ];
  }

  T _selectByIntelligence<T>({
    required List<T> candidates,
    required int intelligence,
    required double Function(T item) scorer,
  }) {
    final pool = List<T>.from(candidates)..shuffle(_random);
    if (pool.length <= 1) return pool.first;

    final pct = intelligence.clamp(0, 100);
    if (pct == 0) {
      return pool.first;
    }

    final scores = <double>[for (final item in pool) scorer(item)];
    var minScore = scores.first;
    var maxScore = scores.first;
    var maxIndex = 0;
    for (var i = 1; i < scores.length; i++) {
      if (scores[i] < minScore) minScore = scores[i];
      if (scores[i] > maxScore) {
        maxScore = scores[i];
        maxIndex = i;
      }
    }

    final spread = maxScore - minScore;
    if (spread < 1e-6) {
      return pool.first;
    }
    if (pct == 100) {
      return pool[maxIndex];
    }

    final scale = max(spread, 45.0);
    final p = pct / 100.0;
    final beta = p * p * 7.0 + p * 1.5; // 25%->0.81, 50%->2.50, 75%->5.06
    final weights = <double>[];
    var totalWeight = 0.0;
    for (final s in scores) {
      final normalized = (s - minScore) / scale;
      final w = exp(beta * normalized);
      weights.add(w);
      totalWeight += w;
    }

    var roll = _random.nextDouble() * totalWeight;
    for (var i = 0; i < pool.length; i++) {
      roll -= weights[i];
      if (roll <= 0) {
        return pool[i];
      }
    }
    return pool.last;
  }
}
