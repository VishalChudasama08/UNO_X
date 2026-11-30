import '../events/game_event.dart';
import '../models/game_state.dart';

/// Structured error codes returned when an action is rejected or hits an
/// unresolved rule condition.
enum ActionErrorCode {
  gameAlreadyComplete,
  unknownPlayer,
  playerAlreadyFinished,
  notPlayersTurn,
  staleGameRevision,
  concurrentActionRejected,
  invalidPhaseForAction,
  cardNotInHand,
  cardNotPlayable,
  onlyNewlyDrawnCardPlayable,
  cardIsNotPlusTwo,
  noActiveUnoWindow,
  unoWindowExpired,
  insufficientCardsForDraw,
}

/// Outcome status of submitting a [GameAction] to [UnoGameEngine].
enum ActionStatus {
  /// The action was valid and applied cleanly.
  accepted,

  /// The action was illegal or stale and did not mutate game state.
  rejected,

  /// The action hit the unresolved insufficient-cards rule; state was
  /// preserved intact and an [InsufficientPenaltyCards] event was emitted.
  unresolvedInsufficientCards,
}

/// Structured result returned by `UnoGameEngine.submitAction`.
class ActionResult {
  ActionResult._({
    required this.status,
    required this.state,
    required List<GameEvent> events,
    this.errorCode,
    this.message,
  }) : events = List<GameEvent>.unmodifiable(events);

  factory ActionResult.accepted({
    required GameState state,
    required List<GameEvent> events,
  }) {
    return ActionResult._(
      status: ActionStatus.accepted,
      state: state,
      events: events,
    );
  }

  factory ActionResult.rejected({
    required GameState state,
    required ActionErrorCode errorCode,
    required String message,
  }) {
    return ActionResult._(
      status: ActionStatus.rejected,
      state: state,
      events: const [],
      errorCode: errorCode,
      message: message,
    );
  }

  factory ActionResult.unresolvedInsufficientCards({
    required GameState state,
    required List<GameEvent> events,
    required String message,
  }) {
    return ActionResult._(
      status: ActionStatus.unresolvedInsufficientCards,
      state: state,
      events: events,
      errorCode: ActionErrorCode.insufficientCardsForDraw,
      message: message,
    );
  }

  final ActionStatus status;
  final GameState state;
  final List<GameEvent> events;
  final ActionErrorCode? errorCode;
  final String? message;

  bool get isAccepted => status == ActionStatus.accepted;
  bool get isRejected => status == ActionStatus.rejected;
  bool get isUnresolvedCondition =>
      status == ActionStatus.unresolvedInsufficientCards;
}
