import 'package:flutter_test/flutter_test.dart';
import 'package:uno_x/engine/uno_x_engine.dart';

void main() {
  group('Deterministic Full-Game Simulations', () {
    test('runs 60 full games across 2, 3, and 4 players with zero invariant violations', () {
      const simulationsPerConfig = 20;
      const maxStepsPerGame = 3000;
      var totalSimulations = 0;
      var completedGames = 0;
      var unresolvedGames = 0;

      for (final cpuCount in [1, 2, 3]) {
        for (var i = 0; i < simulationsPerConfig; i++) {
          final seed = 1000 + cpuCount * 100 + i;
          final rng = SeededRandomSource(seed);
          final clock = FakeGameClock();
          final engine = UnoGameEngine.start(
            config: GameConfig.standard(cpuCount: cpuCount),
            randomSource: rng,
            clock: clock,
            firstPlayerPolicy: const RandomFirstPlayerPolicy(),
          );
          totalSimulations++;

          var steps = 0;
          var hitUnresolved = false;

          while (!engine.isGameComplete && steps < maxStepsPerGame) {
            steps++;
            clock.advance(const Duration(milliseconds: 500));

            // Randomly decide whether human declares UNO inside window (50/50)
            // so both UNO declaration and UNO timeout paths get exercised!
            final human = engine.state.humanPlayer;
            if (human != null &&
                engine.state.unoWindow != null &&
                engine.state.unoWindow!.playerId == human.id &&
                engine.state.unoWindow!.isOpenAt(clock.now()) &&
                rng.nextInt(2) == 0) {
              final unoRes = engine.declareUno(human.id);
              expect(unoRes.isAccepted, isTrue);
            }

            engine.checkUnoTimeout();
            expect(
              GameInvariants.check(engine.state).violations,
              isEmpty,
              reason:
                  'Invariant failed after timeout check in seed=$seed step=$steps',
            );

            if (engine.isGameComplete) break;

            final legal = engine
                .legalActionsForCurrentPlayer()
                .where((a) => a is! DeclareUnoAction)
                .toList();
            expect(
              legal,
              isNotEmpty,
              reason:
                  'No legal actions in seed=$seed step=$steps phase=${engine.state.phase}',
            );

            // Simple random legal-action policy: play a random legal card when
            // available (with 10% random Case B draws so draw-with-playable is
            // also exercised across simulations).
            final playActions = legal.whereType<PlayCardAction>().toList();
            final GameAction chosen;
            if (playActions.isNotEmpty && rng.nextInt(10) != 0) {
              chosen = playActions[rng.nextInt(playActions.length)];
            } else {
              chosen = legal[rng.nextInt(legal.length)];
            }
            final res = engine.submitAction(chosen);

            if (res.isUnresolvedCondition) {
              hitUnresolved = true;
              unresolvedGames++;
              expect(
                GameInvariants.check(engine.state).violations,
                isEmpty,
                reason:
                    'Invariant broken after unresolved condition in seed=$seed',
              );
              break;
            }

            expect(
              res.isAccepted,
              isTrue,
              reason:
                  'Legal action $chosen rejected in seed=$seed: ${res.message}',
            );
            expect(
              GameInvariants.check(engine.state).violations,
              isEmpty,
              reason:
                  'Invariant failed in seed=$seed step=$steps after $chosen',
            );
          }

          if (!hitUnresolved) {
            expect(
              engine.isGameComplete,
              isTrue,
              reason:
                  'Game seed=$seed did not finish within $maxStepsPerGame steps.',
            );
            completedGames++;
            expect(engine.finishedPlayerIds.length, equals(cpuCount + 1));
            expect(
              engine.finishedPlayerIds.toSet().length,
              equals(cpuCount + 1),
            );
          }
        }
      }

      expect(totalSimulations, equals(60));
      expect(completedGames + unresolvedGames, equals(60));
      expect(completedGames, greaterThan(0));
    });
  });
}
