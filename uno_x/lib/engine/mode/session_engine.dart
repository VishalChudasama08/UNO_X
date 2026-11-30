import '../actions/action_result.dart';
import '../actions/game_action.dart';
import '../events/game_event.dart';
import '../models/card_colour.dart';
import '../models/game_state.dart';
import '../models/player.dart';
import '../models/uno_card.dart';
import 'game_mode.dart';

/// Snapshot of a completed round in point-scoring [GameMode.classic] matches.
class ClassicRoundSummary {
  ClassicRoundSummary({
    required this.roundNumber,
    required this.winnerId,
    required this.pointsAwarded,
    required Map<String, int> cumulativeScores,
    required Map<String, int> remainingHandPoints,
    required Map<String, List<UnoCard>> revealedHands,
    required this.isMatchComplete,
    required this.goalPoints,
  }) : cumulativeScores = Map<String, int>.unmodifiable(cumulativeScores),
       remainingHandPoints = Map<String, int>.unmodifiable(remainingHandPoints),
       revealedHands = Map<String, List<UnoCard>>.unmodifiable({
         for (final entry in revealedHands.entries)
           entry.key: List<UnoCard>.unmodifiable(entry.value),
       });

  final int roundNumber;
  final String winnerId;
  final int pointsAwarded;
  final Map<String, int> cumulativeScores;
  final Map<String, int> remainingHandPoints;
  final Map<String, List<UnoCard>> revealedHands;
  final bool isMatchComplete;
  final int goalPoints;
}

/// Shared pure-Dart contract implemented by both [UnoGameEngine] (`unoX`) and
/// `ClassicGameEngine` (`classic`).
abstract interface class UnoSessionEngine {
  GameMode get mode;
  bool get supportsPointScoring;
  int? get classicGoalPoints;
  int get roundNumber;
  bool get isRoundComplete;
  Map<String, int> get cumulativeScoresByPlayerId;
  ClassicRoundSummary? get lastRoundSummary;

  GameState get state;
  PlayerPerspectiveSnapshot snapshotForPlayer(String playerId);
  PlayerPerspectiveSnapshot? humanSnapshot();
  Player? get currentPlayer;
  String? get currentPlayerId;
  List<String> get finishedPlayerIds;
  List<Player> get finishedPlayers;
  int get stateRevision;
  bool get isGameComplete;
  bool get isHumanFinished;
  bool get isSpectatorEligible;

  List<GameAction> legalActionsForCurrentPlayer();
  List<GameAction> legalActionsForPlayer(String playerId);
  ActionResult submitAction(GameAction action, {int? expectedRevision});
  ActionResult chooseWildColour(String playerId, CardColour colour);
  ActionResult declareUno(String playerId);
  ActionResult startNextRound();
  List<GameEvent> checkUnoTimeout();

  List<GameEvent> get eventHistory;
  Stream<GameEvent> get events;
  Future<void> dispose();
}
