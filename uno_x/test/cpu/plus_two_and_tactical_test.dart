import 'package:flutter_test/flutter_test.dart';
import 'package:uno_x/cpu/uno_x_cpu.dart';
import 'package:uno_x/engine/uno_x_engine.dart';

import '../engine/test_helpers.dart';

void main() {
  group('CPU +2 Stacking, Last-Chance & Tactical Action Decisions', () {
    test('CPU handles +2 held stack, penalty acceptance, and Last-Chance PLAY vs KEEP', () {
      // 1. CPU holds a +2 facing +4 -> Hard stacks held +2
      final heldState = EngineTestHelper.buildCustomState(
        players: [
          PlayerSpec(
            id: 'human',
            name: 'You',
            kind: PlayerKind.human,
            cardPredicates: [
              EngineTestHelper.numberCard(CardColour.red, 1),
              EngineTestHelper.numberCard(CardColour.red, 2),
            ],
          ),
          PlayerSpec(
            id: 'cpu_1',
            name: 'CPU 1',
            kind: PlayerKind.cpu,
            cardPredicates: [
              EngineTestHelper.actionCard(CardColour.blue, CardType.drawTwo),
              EngineTestHelper.numberCard(CardColour.blue, 5),
            ],
          ),
        ],
        topDiscardPredicate: EngineTestHelper.actionCard(
          CardColour.red,
          CardType.drawTwo,
        ),
        currentPlayerId: 'cpu_1',
        phase: GamePhase.awaitingPlusTwoDecision,
        pendingPlusTwoPenalty: 4,
      );

      final engine1 = UnoGameEngine.fromState(state: heldState);
      final d1 =
          StrategicCpuDecisionService(randomSource: SeededRandomSource(1))
              .decide(
                CpuDecisionContext.fromEngine(
                  engine: engine1,
                  cpuPlayerId: 'cpu_1',
                  difficulty: CpuDifficulty.hard,
                ),
              );
      expect(d1.action, isA<PlayHeldPlusTwoAction>());

      // 2. Last-Chance +2 drawn: Hard chooses PLAY when penalty >= 4
      final drawnCard = UnoCard(
        id: 'yellow_drawTwo_test',
        type: CardType.drawTwo,
        colour: CardColour.yellow,
      );
      final basePool = DeckBuilder.buildStandardDeck()
          .where((c) => c.id != 'yellow_drawTwo_0')
          .toList();
      final p1 = Player(
        id: 'human',
        name: 'You',
        kind: PlayerKind.human,
        hand: basePool.sublist(0, 6),
      );
      final p2 = Player(
        id: 'cpu_1',
        name: 'CPU 1',
        kind: PlayerKind.cpu,
        hand: basePool
            .sublist(6)
            .where((c) => c.type != CardType.drawTwo)
            .take(8)
            .toList(),
      );
      final usedIds = {
        ...p1.hand.map((c) => c.id),
        ...p2.hand.map((c) => c.id),
      };
      final rest = basePool.where((c) => !usedIds.contains(c.id)).toList();
      final topPlusTwo = rest.firstWhere((c) => c.type == CardType.drawTwo);
      final drawPile = rest.where((c) => c.id != topPlusTwo.id).toList();
      final realYellowPlusTwo = DeckBuilder.buildStandardDeck().firstWhere(
        (c) => c.id == 'yellow_drawTwo_0',
      );
      expect(drawnCard.type, equals(realYellowPlusTwo.type));

      final lastChancePlayState = GameState(
        players: [p1, p2],
        drawPile: drawPile,
        discardPile: [topPlusTwo],
        activeColour: topPlusTwo.colour!,
        direction: TurnDirection.clockwise,
        currentPlayerId: 'cpu_1',
        phase: GamePhase.awaitingLastChancePlusTwoDecision,
        turnNumber: 3,
        pendingPlusTwoPenalty: 6,
        pendingLastChanceCard: realYellowPlusTwo,
      );

      final enginePlay = UnoGameEngine.fromState(state: lastChancePlayState);
      final dPlay =
          StrategicCpuDecisionService(randomSource: SeededRandomSource(3))
              .decide(
                CpuDecisionContext.fromEngine(
                  engine: enginePlay,
                  cpuPlayerId: 'cpu_1',
                  difficulty: CpuDifficulty.hard,
                ),
              );
      expect(dPlay.action, isA<PlayLastChancePlusTwoAction>());

      // 3. Last-Chance +2 drawn on small +2 penalty with large hand & 0 held +2s:
      // Easy (keepDrawnPlusTwoBias = 4.5) can genuinely choose KEEP!
      final lastChanceKeepState = lastChancePlayState.copyWith(
        pendingPlusTwoPenalty: 2,
      );
      var sawKeep = false;
      for (var seed = 0; seed < 40; seed++) {
        final eng = UnoGameEngine.fromState(state: lastChanceKeepState);
        final dec =
            StrategicCpuDecisionService(randomSource: SeededRandomSource(seed))
                .decide(
                  CpuDecisionContext.fromEngine(
                    engine: eng,
                    cpuPlayerId: 'cpu_1',
                    difficulty: CpuDifficulty.easy,
                  ),
                );
        if (dec.action is KeepLastChancePlusTwoAndAcceptAction) {
          sawKeep = true;
          break;
        }
      }
      expect(sawKeep, isTrue);
    });

    test('Hard uses Skip Everyone combo to finish and avoids reversing into a 1-card threat', () {
      // Scenario A: Skip Everyone -> remaining 1 playable card -> immediate 2-turn finish!
      final skipAllComboState = EngineTestHelper.buildCustomState(
        players: [
          PlayerSpec(
            id: 'human',
            name: 'You',
            kind: PlayerKind.human,
            cardPredicates: [
              EngineTestHelper.numberCard(CardColour.blue, 1),
              EngineTestHelper.numberCard(CardColour.green, 2),
              EngineTestHelper.numberCard(CardColour.yellow, 3),
            ],
          ),
          PlayerSpec(
            id: 'cpu_1',
            name: 'CPU 1',
            kind: PlayerKind.cpu,
            cardPredicates: [
              EngineTestHelper.numberCard(CardColour.red, 4),
              EngineTestHelper.actionCard(
                CardColour.red,
                CardType.skipEveryone,
              ),
              EngineTestHelper.numberCard(CardColour.red, 7),
            ],
          ),
          PlayerSpec(
            id: 'cpu_2',
            name: 'CPU 2',
            kind: PlayerKind.cpu,
            cardPredicates: [
              EngineTestHelper.numberCard(CardColour.yellow, 5),
              EngineTestHelper.numberCard(CardColour.green, 6),
            ],
          ),
        ],
        topDiscardPredicate: EngineTestHelper.numberCard(CardColour.red, 9),
        currentPlayerId: 'cpu_1',
      );

      final engineCombo = UnoGameEngine.fromState(state: skipAllComboState);
      final decCombo =
          StrategicCpuDecisionService(randomSource: SeededRandomSource(1))
              .decide(
                CpuDecisionContext.fromEngine(
                  engine: engineCombo,
                  cpuPlayerId: 'cpu_1',
                  difficulty: CpuDifficulty.hard,
                ),
              );
      final chosenId = (decCombo.action as PlayCardAction).cardId;
      final chosenCard = engineCombo.state
          .playerById('cpu_1')!
          .hand
          .firstWhere((c) => c.id == chosenId);
      expect(chosenCard.type, equals(CardType.skipEveryone));

      // Scenario B: In 3-player game, previous player (human) has 1 card,
      // next player (cpu_2) has 6 cards. Hard must NOT play Reverse into human!
      final reverseTrapState = EngineTestHelper.buildCustomState(
        players: [
          PlayerSpec(
            id: 'human',
            name: 'You',
            kind: PlayerKind.human,
            cardPredicates: [
              EngineTestHelper.numberCard(CardColour.blue, 1), // 1 card threat!
            ],
          ),
          PlayerSpec(
            id: 'cpu_1',
            name: 'CPU 1',
            kind: PlayerKind.cpu,
            cardPredicates: [
              EngineTestHelper.actionCard(CardColour.red, CardType.reverse),
              EngineTestHelper.numberCard(CardColour.red, 4),
              EngineTestHelper.numberCard(CardColour.green, 7),
            ],
          ),
          PlayerSpec(
            id: 'cpu_2',
            name: 'CPU 2',
            kind: PlayerKind.cpu,
            cardPredicates: [
              EngineTestHelper.numberCard(CardColour.yellow, 1),
              EngineTestHelper.numberCard(CardColour.yellow, 2),
              EngineTestHelper.numberCard(CardColour.yellow, 3),
              EngineTestHelper.numberCard(CardColour.yellow, 4),
              EngineTestHelper.numberCard(CardColour.yellow, 5),
              EngineTestHelper.numberCard(CardColour.yellow, 6),
            ],
          ),
        ],
        topDiscardPredicate: EngineTestHelper.numberCard(CardColour.red, 9),
        currentPlayerId: 'cpu_1',
      );

      final engineTrap = UnoGameEngine.fromState(state: reverseTrapState);
      final decTrap =
          StrategicCpuDecisionService(randomSource: SeededRandomSource(2))
              .decide(
                CpuDecisionContext.fromEngine(
                  engine: engineTrap,
                  cpuPlayerId: 'cpu_1',
                  difficulty: CpuDifficulty.hard,
                ),
              );
      final trapCardId = (decTrap.action as PlayCardAction).cardId;
      final trapCard = engineTrap.state
          .playerById('cpu_1')!
          .hand
          .firstWhere((c) => c.id == trapCardId);
      expect(trapCard.type, equals(CardType.number));
    });
  });
}
