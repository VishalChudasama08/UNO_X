import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:uno/core/configuration/game_config.dart';
import 'package:uno/cpu/cpu_ai.dart';
import 'package:uno/engine/deck/deck_manager.dart';
import 'package:uno/engine/game_controller.dart';
import 'package:uno/engine/models/card_model.dart';
import 'package:uno/engine/models/player_state.dart';
import 'package:uno/engine/models/turn_state.dart';
import 'package:uno/engine/rules/match_evaluator.dart';
import 'package:uno/engine/scoring/round_scorer.dart';
import 'package:uno/engine/turns/turn_order_resolver.dart';

void main() {
  group('DeckBuilder & DeckManager', () {
    test('CLASSIC deck has exact 108 cards with expected counts and points', () {
      final deck = CardModel.buildStandardDeck(GameMode.classic);
      expect(deck.length, 108);
      expect(deck.where((c) => c.type == CardType.number).length, 76);
      expect(deck.where((c) => c.type == CardType.draw2).length, 8);
      expect(deck.where((c) => c.type == CardType.reverse).length, 8);
      expect(deck.where((c) => c.type == CardType.skip).length, 8);
      expect(deck.where((c) => c.type == CardType.wild).length, 4);
      expect(deck.where((c) => c.type == CardType.wilddraw4).length, 4);

      expect(
        const CardModel(id: 0, type: CardType.number, color: CardColor.red, numberValue: 0).points,
        0,
      );
      expect(
        const CardModel(id: 1, type: CardType.number, color: CardColor.blue, numberValue: 9).points,
        9,
      );
      expect(
        const CardModel(id: 2, type: CardType.skip, color: CardColor.green).points,
        20,
      );
      expect(
        const CardModel(id: 3, type: CardType.wilddraw4).points,
        50,
      );
    });

    test('SPECIAL deck has 115 cards including all 7 special wilds', () {
      final deck = CardModel.buildStandardDeck(GameMode.special);
      expect(deck.length, 115);
      for (final special in const [
        CardType.truesight,
        CardType.oneforme,
        CardType.devildeal,
        CardType.charity,
        CardType.targeteddraw2,
        CardType.eliminatedplayer,
        CardType.frozencolor,
      ]) {
        expect(deck.where((c) => c.type == special).length, 1);
      }
    });

    test('recycleDiscardIntoDraw moves all but top 2 discard cards when drawPile <= 1', () {
      final manager = DeckManager(random: Random(1));
      final cards = CardModel.buildStandardDeck(GameMode.classic);
      manager.drawPile.add(cards[0]);
      manager.discardPile.addAll(cards.sublist(1, 7)); // 6 cards in discard

      var reshuffled = false;
      final drawn = manager.takeNextDrawCard(onReshuffled: () => reshuffled = true);
      expect(reshuffled, isTrue);
      expect(drawn, isNotNull);
      expect(manager.discardPile.length, 2);
      expect(manager.drawPile.length, 4); // 1 original + 4 recycled - 1 taken
    });
  });

  group('MatchEvaluator', () {
    test('matches numbers including 0, colored actions, wilds, and specials', () {
      final match = MatchState()
        ..type = CardType.number
        ..color = CardColor.red
        ..numberValue = 0;

      expect(
        MatchEvaluator.isCardPlayable(
          const CardModel(id: 1, type: CardType.number, color: CardColor.blue, numberValue: 0),
          match,
        ),
        isTrue,
      );
      expect(
        MatchEvaluator.isCardPlayable(
          const CardModel(id: 2, type: CardType.number, color: CardColor.red, numberValue: 5),
          match,
        ),
        isTrue,
      );
      expect(
        MatchEvaluator.isCardPlayable(
          const CardModel(id: 3, type: CardType.number, color: CardColor.green, numberValue: 5),
          match,
        ),
        isFalse,
      );
      expect(
        MatchEvaluator.isCardPlayable(
          const CardModel(id: 4, type: CardType.wilddraw4),
          match,
        ),
        isTrue,
      );
      expect(
        MatchEvaluator.isCardPlayable(
          const CardModel(id: 5, type: CardType.frozencolor),
          match,
        ),
        isTrue,
      );

      // Wild clears numberValue so a blue 0 should NOT match a wild of color red.
      match
        ..type = CardType.wild
        ..color = CardColor.red
        ..numberValue = null;
      expect(
        MatchEvaluator.isCardPlayable(
          const CardModel(id: 6, type: CardType.number, color: CardColor.blue, numberValue: 0),
          match,
        ),
        isFalse,
      );
    });
  });

  group('TurnOrderResolver & RoundScorer', () {
    test('skips eliminated players and wraps around cleanly', () {
      final players = [
        PlayerState(index: 0, name: 'P1', isHuman: true, active: true),
        PlayerState(index: 1, name: 'P2', isHuman: false, active: false),
        PlayerState(index: 2, name: 'P3', isHuman: false, active: true),
        PlayerState(index: 3, name: 'P4', isHuman: false, active: true),
      ];
      expect(
        TurnOrderResolver.findNextActivePlayer(
          currentPlayer: 0,
          players: players,
          isReversed: false,
        ),
        2,
      );
      expect(
        TurnOrderResolver.findNextActivePlayer(
          currentPlayer: 0,
          players: players,
          isReversed: true,
        ),
        3,
      );
    });

    test('RoundScorer totals opponents remaining hands and detects goal reached', () {
      final players = [
        PlayerState(index: 0, name: 'P1', isHuman: true, score: 80),
        PlayerState(
          index: 1,
          name: 'P2',
          isHuman: false,
          hand: const [
            CardModel(id: 1, type: CardType.skip, color: CardColor.red),
            CardModel(id: 2, type: CardType.number, color: CardColor.blue, numberValue: 5),
          ],
        ),
      ];
      final result = RoundScorer.applyRoundWin(
        players: players,
        winnerIndex: 0,
        goalPoints: 100,
      );
      expect(result.pointsEarned, 25);
      expect(result.newWinnerTotal, 105);
      expect(result.matchEnded, isTrue);
    });
  });

  group('CpuAi', () {
    test('picks opponent with fewest cards and handles wild-only color fallback', () {
      final ai = CpuAi(random: Random(42));
      final players = [
        PlayerState(
          index: 0,
          name: 'P1',
          isHuman: true,
          hand: const [
            CardModel(id: 1, type: CardType.number, color: CardColor.red, numberValue: 1),
            CardModel(id: 2, type: CardType.number, color: CardColor.red, numberValue: 2),
            CardModel(id: 3, type: CardType.number, color: CardColor.red, numberValue: 3),
          ],
        ),
        PlayerState(index: 1, name: 'P2', isHuman: false),
        PlayerState(
          index: 2,
          name: 'P3',
          isHuman: false,
          active: false, // eliminated
          hand: const [CardModel(id: 4, type: CardType.wild)],
        ),
        PlayerState(
          index: 3,
          name: 'P4',
          isHuman: false,
          hand: const [
            CardModel(id: 5, type: CardType.wild),
            CardModel(id: 6, type: CardType.wilddraw4),
          ],
        ),
      ];
      expect(ai.pickTargetOpponent(currentPlayer: 1, players: players), 3);
      expect(
        CardColor.values.contains(ai.pickColor(players[3].hand)),
        isTrue,
      );
    });
  });

  group('GameController full simulated matches (CLASSIC & SPECIAL)', () {
    Future<void> driveHumanMatchToCompletion(GameController controller) async {
      var safety = 0;
      while (controller.phase != GamePhase.matchComplete &&
          controller.phase != GamePhase.idle &&
          safety < 2000) {
        safety++;
        switch (controller.phase) {
          case GamePhase.turnWaiting:
            if (controller.turn.currentPlayer == 0) {
              final playable = controller.humanPlayableCards;
              if (playable.isNotEmpty) {
                if (controller.players[0].hand.length == 2) {
                  // Play down to 1 and call UNO.
                  await controller.playHumanCard(playable.first);
                  controller.callHumanUno();
                } else {
                  await controller.playHumanCard(playable.first);
                }
              } else if (controller.canHumanTapDrawPile) {
                await controller.drawHumanCard();
              } else {
                await Future<void>.delayed(Duration.zero);
              }
            } else {
              await Future<void>.delayed(Duration.zero);
            }
          case GamePhase.pickingColor:
            if (controller.turn.currentPlayer == 0) {
              await controller.selectHumanColor(CardColor.red);
            } else {
              await Future<void>.delayed(Duration.zero);
            }
          case GamePhase.targetingPlayer:
            if (controller.turn.currentPlayer == 0) {
              final target = controller.players.firstWhere(
                (p) => p.index != 0 && p.active,
              );
              await controller.selectHumanTarget(target.index);
            } else {
              await Future<void>.delayed(Duration.zero);
            }
          case GamePhase.selectingCharityCards:
            if (controller.turn.currentPlayer == 0 &&
                controller.players[0].hand.isNotEmpty) {
              await controller.playHumanCard(controller.players[0].hand.first);
            } else {
              await Future<void>.delayed(Duration.zero);
            }
          default:
            await Future<void>.delayed(Duration.zero);
        }
      }
      expect(safety, lessThan(2000));
      expect(controller.phase, GamePhase.matchComplete);
      expect(
        controller.players.any((p) => p.score >= controller.config.goalPoints),
        isTrue,
      );
    }

    test('completes full 4-player CLASSIC match to 100 pts', () async {
      final controller = GameController(
        timing: TimingConfig.instant,
        random: Random(7),
      );
      final future = controller.startMatch(
        const GameConfig(
          playerCount: 4,
          goalPointIndex: 0,
          mode: GameMode.classic,
        ),
      );
      await Future.wait([future, driveHumanMatchToCompletion(controller)]);
      controller.dispose();
    });

    test('completes full 4-player SPECIAL match to 200 pts', () async {
      final controller = GameController(
        timing: TimingConfig.instant,
        random: Random(19),
      );
      final future = controller.startMatch(
        const GameConfig(
          playerCount: 4,
          goalPointIndex: 1,
          mode: GameMode.special,
        ),
      );
      await Future.wait([future, driveHumanMatchToCompletion(controller)]);
      controller.dispose();
    });

    test('completes full 2-player CLASSIC and SPECIAL matches', () async {
      for (final mode in const [GameMode.classic, GameMode.special]) {
        final controller = GameController(
          timing: TimingConfig.instant,
          random: Random(mode == GameMode.classic ? 3 : 11),
        );
        final future = controller.startMatch(
          GameConfig(playerCount: 2, goalPointIndex: 0, mode: mode),
        );
        await Future.wait([future, driveHumanMatchToCompletion(controller)]);
        controller.dispose();
      }
    });
  });
}
