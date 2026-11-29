import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:uno_x/engine/uno_x_engine.dart';

void main() {
  group('GameConfig & Initial Setup', () {
    test('accepts 2, 3, and 4 players with 1 human and 1-3 CPUs', () {
      for (final cpuCount in [1, 2, 3]) {
        final config = GameConfig.standard(cpuCount: cpuCount);
        final engine = UnoGameEngine.start(
          config: config,
          randomSource: SeededRandomSource(42),
          clock: FakeGameClock(),
        );

        expect(engine.state.players.length, equals(cpuCount + 1));
        for (final player in engine.state.players) {
          expect(player.hand.length, equals(7));
          expect(player.isActive, isTrue);
        }
        expect(engine.state.topDiscard.colour, isNotNull);
        expect(
          engine.state.activeColour,
          equals(engine.state.topDiscard.colour),
        );
        expect(engine.state.phase, equals(GamePhase.awaitingPlayerAction));
        expect(GameInvariants.check(engine.state).isValid, isTrue);
      }
    });

    test('rejects invalid player counts and invalid human/CPU mixes', () {
      expect(
        () => GameConfig(
          players: [
            PlayerSetup(id: 'h', name: 'Human', kind: PlayerKind.human),
          ],
        ),
        throwsArgumentError,
      );
      expect(
        () => GameConfig(
          players: [
            PlayerSetup(id: 'h', name: 'Human', kind: PlayerKind.human),
            PlayerSetup(id: 'c1', name: 'CPU 1', kind: PlayerKind.cpu),
            PlayerSetup(id: 'c2', name: 'CPU 2', kind: PlayerKind.cpu),
            PlayerSetup(id: 'c3', name: 'CPU 3', kind: PlayerKind.cpu),
            PlayerSetup(id: 'c4', name: 'CPU 4', kind: PlayerKind.cpu),
          ],
        ),
        throwsArgumentError,
      );
      expect(
        () => GameConfig(
          players: [
            PlayerSetup(id: 'c1', name: 'CPU 1', kind: PlayerKind.cpu),
            PlayerSetup(id: 'c2', name: 'CPU 2', kind: PlayerKind.cpu),
          ],
        ),
        throwsArgumentError,
      );
      expect(
        () => GameConfig(
          players: [
            PlayerSetup(id: 'h1', name: 'Human 1', kind: PlayerKind.human),
            PlayerSetup(id: 'h2', name: 'Human 2', kind: PlayerKind.human),
          ],
        ),
        throwsArgumentError,
      );
      expect(
        () => GameConfig(
          players: [
            PlayerSetup(id: 'dup', name: 'Human', kind: PlayerKind.human),
            PlayerSetup(id: 'dup', name: 'CPU 1', kind: PlayerKind.cpu),
          ],
        ),
        throwsArgumentError,
      );
    });

    test(
      'deterministic seed produces identical initial deals and opening card',
      () {
        final config = GameConfig.standard(cpuCount: 3);
        final e1 = UnoGameEngine.start(
          config: config,
          randomSource: SeededRandomSource(98765),
          clock: FakeGameClock(),
        );
        final e2 = UnoGameEngine.start(
          config: config,
          randomSource: SeededRandomSource(98765),
          clock: FakeGameClock(),
        );

        expect(
          e1.state.players.map((p) => p.hand).toList(),
          equals(e2.state.players.map((p) => p.hand).toList()),
        );
        expect(e1.state.discardPile, equals(e2.state.discardPile));
        expect(e1.state.drawPile, equals(e2.state.drawPile));
      },
    );

    test('opening colourless Wild and Wild +4 are skipped without activating effects', () {
      // Search deterministic seeds until we find one whose opening reveal
      // skips at least one Wild / Wild +4 before hitting a coloured card.
      final config = GameConfig.standard(cpuCount: 2);
      OpeningCardRevealed? foundWithSkippedWild;
      UnoGameEngine? matchedEngine;

      for (var seed = 0; seed < 500; seed++) {
        final engine = UnoGameEngine.start(
          config: config,
          randomSource: SeededRandomSource(seed),
          clock: FakeGameClock(),
        );
        final revealed = engine.eventHistory
            .whereType<OpeningCardRevealed>()
            .single;
        if (revealed.skippedWildCards.isNotEmpty) {
          foundWithSkippedWild = revealed;
          matchedEngine = engine;
          break;
        }
      }

      expect(foundWithSkippedWild, isNotNull);
      expect(
        matchedEngine!.state.phase,
        equals(GamePhase.awaitingPlayerAction),
      );
      expect(matchedEngine.state.pendingPlusTwoPenalty, equals(0));
      expect(matchedEngine.state.pendingWildDrawFour, isFalse);
      expect(
        matchedEngine.state.discardPile.length,
        equals(foundWithSkippedWild!.skippedWildCards.length + 1),
      );
      expect(
        matchedEngine.state.activeColour,
        equals(foundWithSkippedWild.openingCard.colour),
      );
      for (final p in matchedEngine.state.players) {
        expect(p.hand.length, equals(7));
      }
    });

    test('opening coloured action cards (Skip, Reverse, +2, Skip Everyone) do not activate', () {
      final config = GameConfig.standard(cpuCount: 3);
      final seenActionOpeners = <CardType>{};

      for (var seed = 0; seed < 500 && seenActionOpeners.length < 4; seed++) {
        final engine = UnoGameEngine.start(
          config: config,
          randomSource: SeededRandomSource(seed),
          clock: FakeGameClock(),
          firstPlayerPolicy: const FixedFirstPlayerPolicy('human'),
        );
        final top = engine.state.topDiscard;
        if (top.type.isColouredAction) {
          seenActionOpeners.add(top.type);
          expect(engine.currentPlayerId, equals('human'));
          expect(engine.state.direction, equals(TurnDirection.clockwise));
          expect(engine.state.pendingPlusTwoPenalty, equals(0));
          expect(engine.state.phase, equals(GamePhase.awaitingPlayerAction));
          for (final p in engine.state.players) {
            expect(p.hand.length, equals(7));
          }
        }
      }

      expect(
        seenActionOpeners,
        containsAll([
          CardType.skip,
          CardType.reverse,
          CardType.drawTwo,
          CardType.skipEveryone,
        ]),
      );
    });

    test(
      'allCpuSimulation factory supports 2-4 CPU seats for AI simulations',
      () {
        for (final count in [2, 3, 4]) {
          final cfg = GameConfig.allCpuSimulation(cpuCount: count);
          expect(cfg.players.length, equals(count));
          expect(cfg.players.every((p) => p.kind == PlayerKind.cpu), isTrue);
        }
        expect(
          () => GameConfig.allCpuSimulation(cpuCount: 1),
          throwsArgumentError,
        );
        expect(
          () => GameConfig.allCpuSimulation(cpuCount: 5),
          throwsArgumentError,
        );
      },
    );

    test(
      'allCpuSimulation factory supports 2-4 CPU seats for AI simulations',
      () {
        for (final count in [2, 3, 4]) {
          final cfg = GameConfig.allCpuSimulation(cpuCount: count);
          expect(cfg.players.length, equals(count));
          expect(cfg.players.every((p) => p.kind == PlayerKind.cpu), isTrue);
        }
        expect(
          () => GameConfig.allCpuSimulation(cpuCount: 1),
          throwsArgumentError,
        );
        expect(
          () => GameConfig.allCpuSimulation(cpuCount: 5),
          throwsArgumentError,
        );
      },
    );

    test('FirstPlayerPolicy is isolated and replaceable', () {
      final config = GameConfig.standard(cpuCount: 3);
      final e1 = UnoGameEngine.start(
        config: config,
        randomSource: SeededRandomSource(1),
        firstPlayerPolicy: const FixedFirstPlayerPolicy('cpu_2'),
      );
      expect(e1.currentPlayerId, equals('cpu_2'));

      final e2 = UnoGameEngine.start(
        config: config,
        randomSource: SeededRandomSource(1),
        firstPlayerPolicy: const ProvisionalFirstPlayerPolicy(),
      );
      expect(e2.currentPlayerId, equals('human'));

      final e3 = UnoGameEngine.start(
        config: config,
        randomSource: SeededRandomSource(3),
        firstPlayerPolicy: const RandomFirstPlayerPolicy(),
      );
      expect(e3.state.players.map((p) => p.id), contains(e3.currentPlayerId));
    });

    test('pure engine library has zero package:flutter imports', () {
      final engineDir = Directory('lib/engine');
      expect(engineDir.existsSync(), isTrue);
      final dartFiles = engineDir
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart'));

      final flutterImportPattern = RegExp(
        r'''^\s*(?:import|export)\s+['"]package:flutter''',
        multiLine: true,
      );
      for (final file in dartFiles) {
        final content = file.readAsStringSync();
        expect(
          flutterImportPattern.hasMatch(content),
          isFalse,
          reason: '${file.path} must not import package:flutter.',
        );
      }
    });
  });
}
