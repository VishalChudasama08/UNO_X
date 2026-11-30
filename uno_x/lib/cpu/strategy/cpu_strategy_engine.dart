import '../../engine/uno_x_engine.dart';
import '../models/cpu_context.dart';
import '../models/cpu_decision.dart';
import '../models/cpu_difficulty.dart';
import '../services/cpu_thinking_policy.dart';
import 'card_evaluator.dart';
import 'colour_evaluator.dart';
import 'plus_two_evaluator.dart';
import 'threat_evaluator.dart';

/// Core unified strategic evaluator covering every [GamePhase] using the active
/// [CpuStrategyProfile] and injected [RandomSource].
class CpuStrategyEngine {
  const CpuStrategyEngine({
    this.thinkingPolicy = const CpuThinkingPolicy(),
    this.includeDiagnostics = false,
  });

  final CpuThinkingPolicy thinkingPolicy;
  final bool includeDiagnostics;

  CpuDecision decide({
    required CpuDecisionContext context,
    required RandomSource randomSource,
  }) {
    final actions = context.legalActions
        .where((a) => a is! DeclareUnoAction)
        .toList(growable: false);

    if (actions.isEmpty) {
      throw StateError(
        'No legal actions available for CPU "${context.cpuPlayerId}" '
        'in phase ${context.phase.name}.',
      );
    }

    final threats = ThreatEvaluator.assess(context.snapshot);

    // Single legal action shortcut (still goes through thinking policy).
    if (actions.length == 1) {
      final onlyAction = actions.single;
      return _buildDecision(
        context: context,
        selected: onlyAction,
        scores: {onlyAction.toString(): 1.0},
        rationale: 'Single legal action available.',
        threats: threats,
        randomSource: randomSource,
        isForced: true,
      );
    }

    switch (context.phase) {
      case GamePhase.awaitingPlayerAction:
        return _decideNormalTurn(
          context: context,
          actions: actions,
          threats: threats,
          randomSource: randomSource,
        );

      case GamePhase.awaitingNormalDrawDecision:
        return _decideNormalDrawOutcome(
          context: context,
          actions: actions,
          threats: threats,
          randomSource: randomSource,
        );

      case GamePhase.awaitingWildColour:
        return _decideWildColour(
          context: context,
          actions: actions,
          threats: threats,
          randomSource: randomSource,
        );

      case GamePhase.awaitingPlusTwoDecision:
        return _decideScoredMap(
          context: context,
          rawScores: PlusTwoEvaluator.scoreChallengeActions(
            context: context,
            threats: threats,
          ),
          rationale: 'Evaluated +2 stack vs accept vs last-chance draw.',
          threats: threats,
          randomSource: randomSource,
          plusTwoBranchSelector: (a) => switch (a) {
            PlayHeldPlusTwoAction() => 'PLAY_HELD_PLUS_TWO',
            AcceptPlusTwoPenaltyAction() => 'ACCEPT_PENALTY',
            LastChanceDrawAction() => 'LAST_CHANCE_DRAW',
            _ => null,
          },
        );

      case GamePhase.awaitingLastChancePlusTwoDecision:
        return _decideScoredMap(
          context: context,
          rawScores: PlusTwoEvaluator.scoreLastChanceDecision(
            context: context,
            threats: threats,
          ),
          rationale: 'Evaluated Last-Chance drawn +2 PLAY vs KEEP.',
          threats: threats,
          randomSource: randomSource,
          plusTwoBranchSelector: (a) => switch (a) {
            PlayLastChancePlusTwoAction() => 'LAST_CHANCE_PLAY',
            KeepLastChancePlusTwoAndAcceptAction() => 'LAST_CHANCE_KEEP',
            _ => null,
          },
        );

      case GamePhase.roundComplete:
      case GamePhase.gameComplete:
        throw StateError('Cannot decide action when game is already complete.');
    }
  }

  CpuDecision _decideNormalTurn({
    required CpuDecisionContext context,
    required List<GameAction> actions,
    required ThreatAssessment threats,
    required RandomSource randomSource,
  }) {
    final profile = context.profile;
    final playActions = actions.whereType<PlayCardAction>().toList(
      growable: false,
    );
    final drawAction = actions.whereType<DrawCardAction>().firstOrNull;

    // If no card is playable, only DrawCardAction exists (handled above),
    // but guard cleanly.
    if (playActions.isEmpty && drawAction != null) {
      return _buildDecision(
        context: context,
        selected: drawAction,
        scores: {drawAction.toString(): 1.0},
        rationale: 'No playable card in hand; must draw.',
        threats: threats,
        randomSource: randomSource,
        isForced: true,
      );
    }

    // Immediate winning card check (1 card left in hand and playable):
    // always play it regardless of Easy random noise.
    if (context.ownHand.length == 1 && playActions.isNotEmpty) {
      final winAction = playActions.first;
      return _buildDecision(
        context: context,
        selected: winAction,
        scores: {winAction.toString(): 1000.0},
        rationale: 'Playing final card to finish hand.',
        threats: threats,
        randomSource: randomSource,
      );
    }

    // Easy profile: occasional random legal play or occasional voluntary draw.
    if (profile.difficulty == CpuDifficulty.easy) {
      if (drawAction != null &&
          context.ownHand.length >= 3 &&
          _nextUnitDouble(randomSource) < profile.voluntaryDrawChance) {
        return _buildDecision(
          context: context,
          selected: drawAction,
          scores: {drawAction.toString(): 1.0},
          rationale: 'Easy profile chose an occasional voluntary draw.',
          threats: threats,
          randomSource: randomSource,
        );
      }
      if (playActions.length > 1 &&
          _nextUnitDouble(randomSource) < profile.randomLegalPlayChance) {
        final pick = playActions[randomSource.nextInt(playActions.length)];
        return _buildDecision(
          context: context,
          selected: pick,
          scores: {pick.toString(): 1.0},
          rationale: 'Easy profile selected a random legal playable card.',
          threats: threats,
          randomSource: randomSource,
        );
      }
    }

    final playableCards = playActions
        .map((a) => context.ownHand.firstWhere((c) => c.id == a.cardId))
        .toList(growable: false);
    final hasNonWild = playableCards.any((c) => !c.type.isWild);
    final hasOrdinaryNonPlusTwo = playableCards.any(
      (c) => !c.type.isWild && c.type != CardType.drawTwo,
    );

    final rawScores = <GameAction, double>{};
    for (final action in playActions) {
      final card = context.ownHand.firstWhere((c) => c.id == action.cardId);
      rawScores[action] = CardEvaluator.scoreCardPlay(
        card: card,
        context: context,
        threats: threats,
        hasNonWildPlayable: hasNonWild,
        hasOrdinaryNonPlusTwoPlayable: hasOrdinaryNonPlusTwo,
      );
    }

    if (drawAction != null) {
      rawScores[drawAction] = CardEvaluator.scoreVoluntaryDraw(
        context: context,
        threats: threats,
        hasPlayableCard: playActions.isNotEmpty,
      );
    }

    return _decideScoredMap(
      context: context,
      rawScores: rawScores,
      rationale: 'Evaluated playable hand cards and draw option.',
      threats: threats,
      randomSource: randomSource,
    );
  }

  CpuDecision _decideNormalDrawOutcome({
    required CpuDecisionContext context,
    required List<GameAction> actions,
    required ThreatAssessment threats,
    required RandomSource randomSource,
  }) {
    final profile = context.profile;
    final playDrawn = actions.whereType<PlayDrawnCardAction>().firstOrNull;
    final keepDrawn = actions.whereType<KeepDrawnCardAction>().firstOrNull;

    if (playDrawn == null && keepDrawn != null) {
      return _buildDecision(
        context: context,
        selected: keepDrawn,
        scores: {keepDrawn.toString(): 1.0},
        rationale: 'Only keep is available.',
        threats: threats,
        randomSource: randomSource,
        isForced: true,
      );
    }

    if (playDrawn != null && keepDrawn != null) {
      if (profile.drawnPlayablePlayRate < 1.0 &&
          _nextUnitDouble(randomSource) >= profile.drawnPlayablePlayRate) {
        return _buildDecision(
          context: context,
          selected: keepDrawn,
          scores: {keepDrawn.toString(): 1.0},
          rationale: 'Profile opted to keep newly drawn card.',
          threats: threats,
          randomSource: randomSource,
        );
      }

      final drawnCard = context.ownHand.firstWhere(
        (c) => c.id == playDrawn.cardId,
      );
      final playScore = CardEvaluator.scoreCardPlay(
        card: drawnCard,
        context: context,
        threats: threats,
        hasNonWildPlayable: !drawnCard.type.isWild,
        hasOrdinaryNonPlusTwoPlayable:
            !drawnCard.type.isWild && drawnCard.type != CardType.drawTwo,
      );

      return _decideScoredMap(
        context: context,
        rawScores: {playDrawn: playScore, keepDrawn: 0.0},
        rationale: 'Evaluated newly drawn playable card vs keeping.',
        threats: threats,
        randomSource: randomSource,
      );
    }

    return _buildDecision(
      context: context,
      selected: actions.first,
      scores: {actions.first.toString(): 1.0},
      rationale: 'Fallback normal draw action.',
      threats: threats,
      randomSource: randomSource,
    );
  }

  CpuDecision _decideWildColour({
    required CpuDecisionContext context,
    required List<GameAction> actions,
    required ThreatAssessment threats,
    required RandomSource randomSource,
  }) {
    final colourScores = ColourEvaluator.scoreColours(
      hand: context.ownHand,
      context: context,
      threats: threats,
    );

    final rawScores = <GameAction, double>{
      for (final action in actions.whereType<ChooseWildColourAction>())
        action: colourScores[action.colour] ?? 0.0,
    };

    return _decideScoredMap(
      context: context,
      rawScores: rawScores,
      rationale:
          'Scored Wild colours by hand concentration and public pressure.',
      threats: threats,
      randomSource: randomSource,
      wildColourSelector: (a) => a is ChooseWildColourAction ? a.colour : null,
    );
  }

  CpuDecision _decideScoredMap({
    required CpuDecisionContext context,
    required Map<GameAction, double> rawScores,
    required String rationale,
    required ThreatAssessment threats,
    required RandomSource randomSource,
    CardColour? Function(GameAction)? wildColourSelector,
    String? Function(GameAction)? plusTwoBranchSelector,
  }) {
    final noise = context.profile.scoreNoiseMagnitude;
    final perturbed = <GameAction, double>{};
    final labeledScores = <String, double>{};

    for (final entry in rawScores.entries) {
      final delta = noise == 0
          ? 0.0
          : (_nextUnitDouble(randomSource) * 2.0 - 1.0) * noise;
      final finalScore = entry.value + delta;
      perturbed[entry.key] = finalScore;
      labeledScores[entry.key.toString()] = finalScore;
    }

    // Deterministic tie-breaking: collect actions tied within epsilon, then
    // sample uniformly with injected randomSource.
    final bestScore = perturbed.values.reduce((a, b) => a > b ? a : b);
    const tieEpsilon = 1e-9;
    final topCandidates = perturbed.entries
        .where((e) => (bestScore - e.value).abs() <= tieEpsilon)
        .map((e) => e.key)
        .toList(growable: false);

    final selected = topCandidates.length == 1
        ? topCandidates.single
        : topCandidates[randomSource.nextInt(topCandidates.length)];

    return _buildDecision(
      context: context,
      selected: selected,
      scores: labeledScores,
      rationale: rationale,
      threats: threats,
      randomSource: randomSource,
      chosenWildColour: wildColourSelector?.call(selected),
      plusTwoBranch: plusTwoBranchSelector?.call(selected),
    );
  }

  CpuDecision _buildDecision({
    required CpuDecisionContext context,
    required GameAction selected,
    required Map<String, double> scores,
    required String rationale,
    required ThreatAssessment threats,
    required RandomSource randomSource,
    bool isForced = false,
    CardColour? chosenWildColour,
    String? plusTwoBranch,
  }) {
    final delayRequest = thinkingPolicy.suggestDelay(
      difficulty: context.profile.difficulty,
      phase: context.phase,
      legalOptionCount: context.legalActions
          .where((a) => a is! DeclareUnoAction)
          .length,
      isForced: isForced,
      randomSource: randomSource,
    );

    CpuDecisionTrace? trace;
    if (includeDiagnostics) {
      final signals = <String>[
        for (final opp in threats.activeOpponents)
          if (opp.cardCount <= 2) '${opp.id}:${opp.cardCount}cards',
      ];
      trace = CpuDecisionTrace(
        cpuPlayerId: context.cpuPlayerId,
        difficulty: context.profile.difficulty,
        phase: context.phase,
        legalActionTypes: context.legalActions
            .map((a) => a.runtimeType.toString())
            .toSet()
            .toList(growable: false),
        candidateScores: scores,
        selectedAction: selected,
        rationale: rationale,
        chosenWildColour: chosenWildColour,
        plusTwoBranch: plusTwoBranch,
        publicThreatSignals: signals,
      );
    }

    return CpuDecision(
      cpuPlayerId: context.cpuPlayerId,
      difficulty: context.profile.difficulty,
      action: selected,
      delayRequest: delayRequest,
      trace: trace,
    );
  }

  double _nextUnitDouble(RandomSource randomSource) =>
      randomSource.nextInt(1000000) / 1000000.0;
}
