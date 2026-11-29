import '../../engine/uno_x_engine.dart';
import '../models/cpu_context.dart';
import '../models/cpu_decision.dart';
import '../strategy/cpu_strategy_engine.dart';

/// Contract for selecting a legal [CpuDecision] from a restricted
/// [CpuDecisionContext].
abstract interface class CpuDecisionService {
  CpuDecision decide(CpuDecisionContext context);
}

/// Default strategic [CpuDecisionService] backed by [CpuStrategyEngine] and an
/// injectable [RandomSource].
final class StrategicCpuDecisionService implements CpuDecisionService {
  StrategicCpuDecisionService({
    RandomSource? randomSource,
    CpuStrategyEngine? strategyEngine,
  }) : _randomSource = randomSource ?? SystemRandomSource(),
       _strategyEngine = strategyEngine ?? const CpuStrategyEngine();

  final RandomSource _randomSource;
  final CpuStrategyEngine _strategyEngine;

  @override
  CpuDecision decide(CpuDecisionContext context) {
    return _strategyEngine.decide(
      context: context,
      randomSource: _randomSource,
    );
  }
}
