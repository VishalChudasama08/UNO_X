import '../../engine/uno_x_engine.dart';
import '../models/cpu_assignment.dart';
import '../models/cpu_context.dart';
import '../models/cpu_decision.dart';
import '../models/cpu_difficulty.dart';
import '../models/cpu_profile.dart';
import 'cpu_decision_service.dart';
import 'cpu_difficulty_assigner.dart';

/// Result of executing a single CPU step through [CpuMatchController].
class CpuStepResult {
  const CpuStepResult({required this.decision, required this.actionResult});

  final CpuDecision decision;
  final ActionResult actionResult;
}

/// Stage 3 integration boundary coordinating [UnoGameEngine] with per-CPU
/// [CpuMatchAssignments] and [CpuDecisionService].
///
/// Guarantees:
/// - CPU difficulty remains hidden from human-facing snapshots.
/// - CPUs observe only [CpuDecisionContext.fromEngine] (never opponent hands).
/// - Every proposed action is validated and executed solely by [engine].
class CpuMatchController {
  CpuMatchController({
    required UnoSessionEngine engine,
    required CpuMatchAssignments assignments,
    CpuDecisionService? decisionService,
    Map<CpuDifficulty, CpuStrategyProfile>? profileOverrides,
  }) : this._internal(
         engine,
         assignments,
         decisionService ?? StrategicCpuDecisionService(),
         profileOverrides == null
             ? const {}
             : Map<CpuDifficulty, CpuStrategyProfile>.unmodifiable(
                 profileOverrides,
               ),
       );

  CpuMatchController._internal(
    this.engine,
    this._assignments,
    this._decisionService,
    this._profileOverrides,
  ) {
    for (final player in engine.state.players) {
      if (player.kind == PlayerKind.cpu &&
          _assignments.difficultyFor(player.id) == null) {
        throw ArgumentError(
          'Missing CPU difficulty assignment for "${player.id}".',
        );
      }
    }
  }

  /// Convenience factory that creates a fresh [UnoGameEngine], resolves
  /// [CpuMatchAssignments] using [assignmentMode] (re-randomizing on every new
  /// game when random mode is selected), and binds them into a
  /// [CpuMatchController].
  factory CpuMatchController.startMatch({
    required GameConfig config,
    required CpuAssignmentMode assignmentMode,
    RandomSource? engineRandomSource,
    RandomSource? assignmentRandomSource,
    RandomSource? cpuDecisionRandomSource,
    GameClock? clock,
    FirstPlayerPolicy? firstPlayerPolicy,
    InsufficientCardsPolicy? insufficientCardsPolicy,
    CpuDecisionService? decisionService,
    Map<CpuDifficulty, CpuStrategyProfile>? profileOverrides,
  }) {
    final engine = UnoGameEngine.start(
      config: config,
      randomSource: engineRandomSource,
      clock: clock,
      firstPlayerPolicy: firstPlayerPolicy,
      insufficientCardsPolicy: insufficientCardsPolicy,
    );
    final assignments = CpuDifficultyAssigner.assign(
      config: config,
      mode: assignmentMode,
      randomSource: assignmentRandomSource,
    );
    return CpuMatchController(
      engine: engine,
      assignments: assignments,
      decisionService:
          decisionService ??
          StrategicCpuDecisionService(randomSource: cpuDecisionRandomSource),
      profileOverrides: profileOverrides,
    );
  }

  final UnoSessionEngine engine;
  final CpuMatchAssignments _assignments;
  final CpuDecisionService _decisionService;
  final Map<CpuDifficulty, CpuStrategyProfile> _profileOverrides;

  /// Development/setup inspection of resolved CPU difficulties.
  ///
  /// Stage 3 must NOT render these labels in active gameplay UI.
  CpuMatchAssignments get debugAssignments => _assignments;

  /// Whether the match is active and a CPU currently owns the next decision.
  bool get isCpuTurnPending {
    if (engine.isGameComplete || engine.isRoundComplete) return false;
    final current = engine.currentPlayer;
    return current != null && current.kind == PlayerKind.cpu;
  }

  /// Whether the match is active and the human player owns the next decision.
  bool get isHumanTurnPending {
    if (engine.isGameComplete || engine.isRoundComplete) return false;
    final current = engine.currentPlayer;
    return current != null && current.kind == PlayerKind.human;
  }

  /// Safe human-facing snapshot (returns `null` in all-CPU simulations).
  PlayerPerspectiveSnapshot? humanSnapshot() => engine.humanSnapshot();

  /// Computes the next [CpuDecision] without mutating [engine] state, binding
  /// it to [engine.stateRevision] for stale-action protection.
  ///
  /// Returns `null` if [isCpuTurnPending] is `false`.
  CpuDecision? decideNextCpuStep() {
    if (!isCpuTurnPending) return null;
    final cpu = engine.currentPlayer!;
    final difficulty = _assignments.difficultyFor(cpu.id)!;
    final revision = engine.stateRevision;
    final context = CpuDecisionContext.fromEngine(
      engine: engine,
      cpuPlayerId: cpu.id,
      difficulty: difficulty,
      profileOverride: _profileOverrides[difficulty],
    );
    return _decisionService.decide(context).withStateRevision(revision);
  }

  /// Applies a previously computed [decision] through [engine].
  ActionResult applyCpuDecision(CpuDecision decision) {
    return engine.submitAction(
      decision.action,
      expectedRevision: decision.stateRevision,
    );
  }

  /// Computes and immediately applies one atomic CPU decision step.
  ///
  /// Returns `null` if it is not currently a CPU's turn. Multi-step CPU turns
  /// (such as Wild → ChooseColour, NormalDraw → Play/Keep, or LastChanceDraw →
  /// PLAY/KEEP) require subsequent calls until [isCpuTurnPending] becomes `false`
  /// or [engine.isGameComplete] becomes `true`.
  CpuStepResult? stepCpuOnce() {
    final decision = decideNextCpuStep();
    if (decision == null) return null;
    final result = applyCpuDecision(decision);
    return CpuStepResult(decision: decision, actionResult: result);
  }
}
