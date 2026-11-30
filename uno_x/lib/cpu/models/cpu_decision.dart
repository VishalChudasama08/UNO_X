import '../../engine/uno_x_engine.dart';
import 'cpu_difficulty.dart';
import 'thinking_delay.dart';

/// Development-only diagnostic trace explaining why a CPU selected [selectedAction].
///
/// Must never be shown to the human player during active gameplay and never
/// contains hidden opponent hand or draw-pile information.
class CpuDecisionTrace {
  CpuDecisionTrace({
    required this.cpuPlayerId,
    required this.difficulty,
    required this.phase,
    required List<String> legalActionTypes,
    required Map<String, double> candidateScores,
    required this.selectedAction,
    required this.rationale,
    this.chosenWildColour,
    this.plusTwoBranch,
    List<String> publicThreatSignals = const [],
  }) : legalActionTypes = List<String>.unmodifiable(legalActionTypes),
       candidateScores = Map<String, double>.unmodifiable(candidateScores),
       publicThreatSignals = List<String>.unmodifiable(publicThreatSignals);

  final String cpuPlayerId;
  final CpuDifficulty difficulty;
  final GamePhase phase;
  final List<String> legalActionTypes;
  final Map<String, double> candidateScores;
  final GameAction selectedAction;
  final String rationale;
  final CardColour? chosenWildColour;
  final String? plusTwoBranch;
  final List<String> publicThreatSignals;
}

/// Output of a CPU decision request containing the engine-legal [action],
/// presentation [delayRequest], and optional development [trace].
class CpuDecision {
  const CpuDecision({
    required this.cpuPlayerId,
    required this.difficulty,
    required this.action,
    required this.delayRequest,
    this.trace,
    this.stateRevision,
  });

  final String cpuPlayerId;
  final CpuDifficulty difficulty;

  /// Proposed typed action guaranteed to come from engine-provided legal actions.
  final GameAction action;

  /// Pure timing suggestion for Stage 3 presentation (never blocks AI logic).
  final ThinkingDelayRequest delayRequest;

  /// Optional structured reasoning trace when diagnostics are enabled.
  final CpuDecisionTrace? trace;

  /// Optional engine [stateRevision] captured when this decision was computed.
  final int? stateRevision;

  CpuDecision withStateRevision(int revision) => CpuDecision(
    cpuPlayerId: cpuPlayerId,
    difficulty: difficulty,
    action: action,
    delayRequest: delayRequest,
    trace: trace,
    stateRevision: revision,
  );
}
