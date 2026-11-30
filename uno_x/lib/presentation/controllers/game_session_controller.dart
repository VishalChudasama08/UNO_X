import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../cpu/uno_x_cpu.dart';
import '../../engine/uno_x_engine.dart';
import '../settings/app_settings.dart';
import '../settings/feedback_service.dart';
import 'match_setup_config.dart';
import 'pausable_game_clock.dart';

/// Callback resolving actual wait duration from a [ThinkingDelayRequest] and
/// current spectator speed multiplier.
typedef DelayResolver = Duration Function(
  ThinkingDelayRequest request,
  double speedMultiplier,
);

/// Active feedback banner / visual event state shown on the table.
class TableFeedbackState {
  const TableFeedbackState({
    required this.message,
    this.highlightedPlayerId,
    this.isPenaltyAlert = false,
    this.isReverseAlert = false,
    this.isUnoAlert = false,
  });

  final String message;
  final String? highlightedPlayerId;
  final bool isPenaltyAlert;
  final bool isReverseAlert;
  final bool isUnoAlert;
}

/// Lifecycle-safe presentation controller integrating Stage 1 [UnoGameEngine]
/// and Stage 2 [CpuMatchController] with Flutter UI.
///
/// Owns:
/// - Input lock & epoch invalidation across pause, restart, and disposal.
/// - CPU turn scheduling using Stage 2 [ThinkingDelayRequest] scaled by
///   spectator speed (`1×–4×`).
/// - Sequential visual cues (e.g. Skip Everyone one-by-one highlights, +4, UNO).
/// - Hidden-timer UNO expiry polling via [PausableGameClock] + `checkUnoTimeout`.
/// - Spectator mode (`WATCH` / `LEAVE`) and `selectedCardId` hand state.
class GameSessionController extends ChangeNotifier {
  GameSessionController({
    required MatchSetupConfig setupConfig,
    required FeedbackService feedbackService,
    required AppSettings settings,
    RandomSource? engineRandomSource,
    RandomSource? assignmentRandomSource,
    RandomSource? cpuDecisionRandomSource,
    FirstPlayerPolicy? firstPlayerPolicy,
    InsufficientCardsPolicy? insufficientCardsPolicy,
    Duration? unoWindowDuration,
    DelayResolver? delayResolver,
    Duration sequentialHighlightStep = const Duration(milliseconds: 240),
  }) : this._core(
         setupConfig,
         feedbackService,
         settings,
         engineRandomSource,
         assignmentRandomSource,
         cpuDecisionRandomSource,
         firstPlayerPolicy,
         insufficientCardsPolicy,
         unoWindowDuration ??
             Duration(
               milliseconds: setupConfig.mode == GameMode.classic ? 2000 : 2500,
             ),
         delayResolver ?? ((req, speed) => req.scaledBy(speed)),
         sequentialHighlightStep,
         true,
       );

  /// Wraps an already-constructed engine + CPU controller (for deterministic
  /// integration tests).
  GameSessionController.fromExisting({
    required MatchSetupConfig setupConfig,
    required UnoSessionEngine engine,
    required CpuMatchAssignments assignments,
    required FeedbackService feedbackService,
    required AppSettings settings,
    CpuDecisionService? decisionService,
    PausableGameClock? clock,
    DelayResolver? delayResolver,
    Duration sequentialHighlightStep = const Duration(milliseconds: 240),
  }) : this._core(
         setupConfig,
         feedbackService,
         settings,
         null,
         null,
         null,
         null,
         null,
         Duration(
           milliseconds: setupConfig.mode == GameMode.classic ? 2000 : 2500,
         ),
         delayResolver ?? ((req, speed) => req.scaledBy(speed)),
         sequentialHighlightStep,
         false,
         existingEngine: engine,
         existingAssignments: assignments,
         existingDecisionService: decisionService,
         existingClock: clock,
       );

  GameSessionController._core(
    this._setupConfig,
    this._feedbackService,
    this._settings,
    this._engineRandomSource,
    this._assignmentRandomSource,
    this._cpuDecisionRandomSource,
    this._firstPlayerPolicy,
    this._insufficientCardsPolicy,
    this._unoWindowDuration,
    this._delayResolver,
    this._sequentialHighlightStep,
    bool startImmediately, {
    UnoSessionEngine? existingEngine,
    CpuMatchAssignments? existingAssignments,
    CpuDecisionService? existingDecisionService,
    PausableGameClock? existingClock,
  }) {
    if (startImmediately) {
      _startInternal();
    } else {
      _clock = existingClock ?? PausableGameClock();
      _matchController = CpuMatchController(
        engine: existingEngine!,
        assignments: existingAssignments!,
        decisionService:
            existingDecisionService ?? StrategicCpuDecisionService(),
      );
      _snapshot = existingEngine.humanSnapshot()!;
      _feedback = TableFeedbackState(
        message: 'Opening colour: ${_snapshot.activeColour.name.toUpperCase()}',
      );
      _scheduleNextWorkIfReady();
    }
  }

  final MatchSetupConfig _setupConfig;
  final FeedbackService _feedbackService;
  AppSettings _settings;
  final RandomSource? _engineRandomSource;
  final RandomSource? _assignmentRandomSource;
  final RandomSource? _cpuDecisionRandomSource;
  final FirstPlayerPolicy? _firstPlayerPolicy;
  final InsufficientCardsPolicy? _insufficientCardsPolicy;
  final Duration _unoWindowDuration;
  final DelayResolver _delayResolver;
  final Duration _sequentialHighlightStep;

  late PausableGameClock _clock;
  late CpuMatchController _matchController;
  late PlayerPerspectiveSnapshot _snapshot;

  int _sessionEpoch = 0;
  bool _disposed = false;
  bool _isPaused = false;
  bool _isProcessing = false;
  bool _isSpectatorMode = false;
  bool _awaitingSpectatorChoice = false;
  double _spectatorSpeed = 1.0;

  String? _selectedCardId;
  String? _highlightedSkippedPlayerId;
  String? _lastDrawnAnimationCardId;
  String? _errorToast;
  TableFeedbackState? _feedback;
  String? _unresolvedRuleMessage;

  Timer? _cpuTimer;
  Timer? _unoTimer;
  Timer? _feedbackTimer;

  // ---------------------------------------------------------------------------
  // Read-only view getters
  // ---------------------------------------------------------------------------

  MatchSetupConfig get setupConfig => _setupConfig;
  UnoSessionEngine get engine => _matchController.engine;
  PlayerPerspectiveSnapshot get snapshot => _snapshot;

  GameMode get gameMode => engine.mode;
  bool get isClassicMode => engine.mode == GameMode.classic;
  bool get supportsPointScoring => engine.supportsPointScoring;
  int? get classicGoalPoints => engine.classicGoalPoints;
  int get roundNumber => engine.roundNumber;
  bool get isRoundComplete => engine.isRoundComplete;
  Map<String, int> get cumulativeScores => engine.cumulativeScoresByPlayerId;
  ClassicRoundSummary? get lastRoundSummary => engine.lastRoundSummary;

  bool get isPaused => _isPaused;
  bool get isProcessing => _isProcessing;
  bool get isSpectatorMode => _isSpectatorMode;
  bool get awaitingSpectatorChoice => _awaitingSpectatorChoice;
  double get spectatorSpeed => _spectatorSpeed;
  bool get isGameComplete => _snapshot.isGameComplete;

  String? get selectedCardId => _selectedCardId;
  String? get highlightedSkippedPlayerId => _highlightedSkippedPlayerId;
  String? get lastDrawnAnimationCardId => _lastDrawnAnimationCardId;
  String? get errorToast => _errorToast;
  TableFeedbackState? get feedback => _feedback;
  String? get unresolvedRuleMessage => _unresolvedRuleMessage;

  double get activeSpeedMultiplier => _isSpectatorMode ? _spectatorSpeed : 1.0;

  bool get isHumanTurn =>
      !_isPaused &&
      !_isSpectatorMode &&
      !_awaitingSpectatorChoice &&
      !isRoundComplete &&
      !_snapshot.isGameComplete &&
      _snapshot.currentPlayerId == _snapshot.viewerPlayerId;

  List<GameAction> get humanLegalActions =>
      engine.legalActionsForPlayer(_snapshot.viewerPlayerId);

  bool get canHumanDraw =>
      isHumanTurn &&
      !_isProcessing &&
      humanLegalActions.any((a) => a is DrawCardAction);

  bool get showTemporaryUnoButton =>
      !_isPaused &&
      !_isSpectatorMode &&
      !_awaitingSpectatorChoice &&
      !isRoundComplete &&
      !_snapshot.isGameComplete &&
      _snapshot.isUnoWindowOpenForViewer &&
      humanLegalActions.any((a) => a is DeclareUnoAction);

  Set<String> get playableCardIdsInHand {
    if (!isHumanTurn) return const {};
    final ids = <String>{};
    for (final action in humanLegalActions) {
      switch (action) {
        case PlayCardAction(:final cardId):
          ids.add(cardId);
        case PlayHeldPlusTwoAction(:final cardId):
          ids.add(cardId);
        case PlayDrawnCardAction(:final cardId):
          ids.add(cardId);
        default:
          break;
      }
    }
    return ids;
  }

  // ---------------------------------------------------------------------------
  // Settings & Lifecycle
  // ---------------------------------------------------------------------------

  void updateSettings(AppSettings updated) {
    _settings = updated;
    _feedbackService.syncSettings(updated);
    notifyListeners();
  }

  void pauseGame() {
    if (_isPaused || _disposed || _snapshot.isGameComplete) return;
    _isPaused = true;
    _sessionEpoch++;
    _cancelTimers();
    _clock.pause();
    _isProcessing = false;
    _highlightedSkippedPlayerId = null;
    _lastDrawnAnimationCardId = null;
    _errorToast = null;
    notifyListeners();
  }

  void resumeGame() {
    if (!_isPaused || _disposed) return;
    _isPaused = false;
    _clock.resume();
    _syncUnoTimer();
    notifyListeners();
    _scheduleNextWorkIfReady();
  }

  void restartMatch() {
    if (_disposed) return;
    _sessionEpoch++;
    _cancelTimers();
    _startInternal();
    notifyListeners();
  }

  void startNextClassicRound() {
    if (_disposed || !isRoundComplete) return;
    _sessionEpoch++;
    _cancelTimers();
    _isProcessing = false;
    _selectedCardId = null;
    _highlightedSkippedPlayerId = null;
    _lastDrawnAnimationCardId = null;
    _errorToast = null;

    final result = engine.startNextRound();
    if (!result.isAccepted) {
      _reportRejected(result.message ?? 'Cannot start next round.');
      return;
    }

    _refreshSnapshot();
    _feedback = TableFeedbackState(
      message:
          'Round $roundNumber • Colour: ${_snapshot.activeColour.name.toUpperCase()}',
    );
    _syncUnoTimer();
    notifyListeners();
    _scheduleNextWorkIfReady();
  }

  void enterSpectatorMode() {
    if (!_awaitingSpectatorChoice || _disposed) return;
    _awaitingSpectatorChoice = false;
    _isSpectatorMode = true;
    _selectedCardId = null;
    _highlightedSkippedPlayerId = null;
    _lastDrawnAnimationCardId = null;
    _errorToast = null;
    _feedback = const TableFeedbackState(message: 'Spectator mode active');
    notifyListeners();
    _scheduleNextWorkIfReady();
  }

  void setSpectatorSpeed(double speed) {
    if (!_isSpectatorMode || _disposed) return;
    if (speed != 1.0 && speed != 2.0 && speed != 3.0 && speed != 4.0) {
      return;
    }
    _spectatorSpeed = speed;
    notifyListeners();

    // If waiting for next CPU turn and not currently animating, reschedule at
    // new speed safely without modifying CPU decision.
    if (_cpuTimer != null && _cpuTimer!.isActive && !_isProcessing) {
      _cpuTimer!.cancel();
      _scheduleNextWorkIfReady();
    }
  }

  void clearErrorToast() {
    if (_errorToast == null) return;
    _errorToast = null;
    notifyListeners();
  }

  void notifyInvalidDrawAttempt() {
    if (!isHumanTurn || _isProcessing) return;
    _reportRejected(
      isClassicMode
          ? 'You have a playable card in hand.'
          : 'Draw is unavailable right now.',
    );
  }

  // ---------------------------------------------------------------------------
  // Human Input Handlers (all mutations go through Stage 1 UnoGameEngine)
  // ---------------------------------------------------------------------------

  void selectCard(String? cardId) {
    if (_isPaused || _isProcessing || _isSpectatorMode) return;
    _feedbackService.onUserGesture();
    if (_selectedCardId == cardId) return;
    _selectedCardId = cardId;
    _errorToast = null;
    if (cardId != null) {
      _feedbackService.playCardSelect();
    }
    notifyListeners();
  }

  Future<void> playSelectedOrCard(String cardId) async {
    _feedbackService.onUserGesture();
    if (!isHumanTurn || _isProcessing) return;

    final phase = _snapshot.phase;
    final GameAction candidate;
    switch (phase) {
      case GamePhase.awaitingPlayerAction:
        candidate = PlayCardAction(
          playerId: _snapshot.viewerPlayerId,
          cardId: cardId,
        );
      case GamePhase.awaitingPlusTwoDecision:
        candidate = PlayHeldPlusTwoAction(
          playerId: _snapshot.viewerPlayerId,
          cardId: cardId,
        );
      case GamePhase.awaitingNormalDrawDecision:
        candidate = PlayDrawnCardAction(
          playerId: _snapshot.viewerPlayerId,
          cardId: cardId,
        );
      default:
        _reportRejected('Complete the active choice first.');
        return;
    }

    await _submitHumanAction(candidate);
  }

  Future<void> drawFromPile() async {
    _feedbackService.onUserGesture();
    if (!canHumanDraw) return;
    await _submitHumanAction(
      DrawCardAction(playerId: _snapshot.viewerPlayerId),
    );
  }

  Future<void> chooseWildColour(CardColour colour) async {
    _feedbackService.onUserGesture();
    if (!isHumanTurn || _isProcessing) return;
    await _submitHumanAction(
      ChooseWildColourAction(
        playerId: _snapshot.viewerPlayerId,
        colour: colour,
      ),
    );
  }

  Future<void> playNewlyDrawnCard() async {
    _feedbackService.onUserGesture();
    final drawnId = _snapshot.pendingNormalDrawnCardId;
    if (!isHumanTurn || _isProcessing || drawnId == null) return;
    await _submitHumanAction(
      PlayDrawnCardAction(playerId: _snapshot.viewerPlayerId, cardId: drawnId),
    );
  }

  Future<void> keepNewlyDrawnCard() async {
    _feedbackService.onUserGesture();
    if (!isHumanTurn || _isProcessing) return;
    await _submitHumanAction(
      KeepDrawnCardAction(playerId: _snapshot.viewerPlayerId),
    );
  }

  Future<void> acceptPlusTwoPenalty() async {
    _feedbackService.onUserGesture();
    if (!isHumanTurn || _isProcessing) return;
    await _submitHumanAction(
      AcceptPlusTwoPenaltyAction(playerId: _snapshot.viewerPlayerId),
    );
  }

  Future<void> takeLastChanceDraw() async {
    _feedbackService.onUserGesture();
    if (!isHumanTurn || _isProcessing) return;
    await _submitHumanAction(
      LastChanceDrawAction(playerId: _snapshot.viewerPlayerId),
    );
  }

  Future<void> playLastChancePlusTwo() async {
    _feedbackService.onUserGesture();
    if (!isHumanTurn || _isProcessing) return;
    await _submitHumanAction(
      PlayLastChancePlusTwoAction(playerId: _snapshot.viewerPlayerId),
    );
  }

  Future<void> keepLastChancePlusTwo() async {
    _feedbackService.onUserGesture();
    if (!isHumanTurn || _isProcessing) return;
    await _submitHumanAction(
      KeepLastChancePlusTwoAndAcceptAction(playerId: _snapshot.viewerPlayerId),
    );
  }

  Future<void> declareUno() async {
    _feedbackService.onUserGesture();
    if (_isPaused || _isSpectatorMode || _snapshot.isGameComplete) return;
    final result = engine.declareUno(_snapshot.viewerPlayerId);
    if (result.isAccepted) {
      _feedbackService.playUnoCall();
      _refreshSnapshot();
      _unoTimer?.cancel();
      _showFeedback(
        const TableFeedbackState(message: 'UNO!', isUnoAlert: true),
      );
      notifyListeners();
    } else if (result.message != null) {
      _reportRejected(result.message!);
    }
  }

  Future<void> _submitHumanAction(GameAction action) async {
    if (_isPaused || _isProcessing || _disposed) return;

    final epoch = _sessionEpoch;
    final expectedRev = _snapshot.stateRevision;
    _isProcessing = true;
    _lastDrawnAnimationCardId = null;
    _errorToast = null;
    notifyListeners();

    final result = engine.submitAction(action, expectedRevision: expectedRev);
    if (epoch != _sessionEpoch || _disposed) return;

    if (result.isRejected) {
      _isProcessing = false;
      _refreshSnapshot();
      _reportRejected(result.message ?? 'Action not allowed right now.');
      return;
    }

    if (result.isUnresolvedCondition) {
      _isProcessing = false;
      _refreshSnapshot();
      _unresolvedRuleMessage =
          result.message ??
          'Insufficient cards remain to satisfy this draw penalty.';
      notifyListeners();
      return;
    }

    _selectedCardId = null;
    _refreshSnapshot();
    await _processEngineEvents(result.events, epoch);

    if (epoch != _sessionEpoch || _disposed) return;
    _isProcessing = false;
    _syncUnoTimer();
    notifyListeners();
    _scheduleNextWorkIfReady();
  }

  void _reportRejected(String message) {
    _feedbackService.playInvalidAction();
    _errorToast = message;
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Internal Setup, CPU Loop & Event Sequencing
  // ---------------------------------------------------------------------------

  void _startInternal() {
    _isPaused = false;
    _isProcessing = false;
    _isSpectatorMode = false;
    _awaitingSpectatorChoice = false;
    _spectatorSpeed = 1.0;
    _selectedCardId = null;
    _highlightedSkippedPlayerId = null;
    _lastDrawnAnimationCardId = null;
    _errorToast = null;
    _unresolvedRuleMessage = null;

    _clock = PausableGameClock();
    final gameConfig = _setupConfig.buildGameConfig();
    final UnoSessionEngine newEngine = _setupConfig.mode == GameMode.classic
        ? ClassicGameEngine.start(
            config: gameConfig,
            goalPoints: _setupConfig.classicGoalPoints,
            randomSource: _engineRandomSource,
            clock: _clock,
            firstPlayerPolicy: _firstPlayerPolicy,
            insufficientCardsPolicy: _insufficientCardsPolicy,
            unoWindowDuration: _unoWindowDuration,
          )
        : UnoGameEngine.start(
            config: gameConfig,
            randomSource: _engineRandomSource,
            clock: _clock,
            firstPlayerPolicy: _firstPlayerPolicy,
            insufficientCardsPolicy: _insufficientCardsPolicy,
            unoWindowDuration: _unoWindowDuration,
          );
    final assignments = CpuDifficultyAssigner.assign(
      config: gameConfig,
      mode: _setupConfig.buildAssignmentMode(),
      randomSource: _assignmentRandomSource,
    );
    _matchController = CpuMatchController(
      engine: newEngine,
      assignments: assignments,
      decisionService: StrategicCpuDecisionService(
        randomSource: _cpuDecisionRandomSource,
      ),
    );

    _snapshot = engine.humanSnapshot()!;
    _feedback = TableFeedbackState(
      message: 'Starting colour: ${_snapshot.activeColour.name.toUpperCase()}',
    );
    _scheduleNextWorkIfReady();
  }

  void _scheduleNextWorkIfReady() {
    if (_disposed ||
        _isPaused ||
        _isProcessing ||
        _awaitingSpectatorChoice ||
        _unresolvedRuleMessage != null ||
        isRoundComplete ||
        _snapshot.isGameComplete) {
      return;
    }

    if (!_matchController.isCpuTurnPending) return;

    _cpuTimer?.cancel();
    final epoch = _sessionEpoch;
    final decision = _matchController.decideNextCpuStep();
    if (decision == null) return;

    final delay = _delayResolver(decision.delayRequest, activeSpeedMultiplier);

    if (delay <= Duration.zero) {
      unawaited(_executeCpuDecision(decision, epoch));
      return;
    }

    _cpuTimer = Timer(delay, () {
      if (epoch != _sessionEpoch || _disposed || _isPaused) return;
      unawaited(_executeCpuDecision(decision, epoch));
    });
  }

  Future<void> _executeCpuDecision(CpuDecision decision, int epoch) async {
    if (epoch != _sessionEpoch ||
        _disposed ||
        _isPaused ||
        _isProcessing ||
        _awaitingSpectatorChoice) {
      return;
    }

    _isProcessing = true;
    notifyListeners();

    final result = _matchController.applyCpuDecision(decision);
    if (epoch != _sessionEpoch || _disposed) return;

    if (result.isRejected) {
      _isProcessing = false;
      _refreshSnapshot();
      _syncUnoTimer();
      notifyListeners();
      _scheduleNextWorkIfReady();
      return;
    }

    if (result.isUnresolvedCondition) {
      _isProcessing = false;
      _refreshSnapshot();
      _unresolvedRuleMessage =
          result.message ??
          'Insufficient cards remain to resolve this penalty.';
      notifyListeners();
      return;
    }

    _refreshSnapshot();
    await _processEngineEvents(result.events, epoch);

    if (epoch != _sessionEpoch || _disposed) return;
    _isProcessing = false;
    _syncUnoTimer();
    notifyListeners();
    _scheduleNextWorkIfReady();
  }

  Future<void> _processEngineEvents(List<GameEvent> events, int epoch) async {
    for (final event in events) {
      if (epoch != _sessionEpoch || _disposed) return;

      switch (event) {
        case CardPlayed(:final playerId, :final card):
          _feedbackService.playCardPlayed();
          final name = _nameOf(playerId);
          _showFeedback(
            TableFeedbackState(message: '$name played ${card.label}'),
          );

        case CardDrawn(:final playerId, :final count, :final visibleCard):
          _feedbackService.playCardDrawn();
          if (playerId == _snapshot.viewerPlayerId && visibleCard != null) {
            _lastDrawnAnimationCardId = visibleCard.id;
          }
          final name = _nameOf(playerId);
          _showFeedback(
            TableFeedbackState(
              message: '$name drew $count card${count == 1 ? '' : 's'}',
            ),
          );

        case ColourChanged(:final chosenByPlayerId, :final newColour):
          _feedbackService.playColorChanged();
          final name = _nameOf(chosenByPlayerId);
          _showFeedback(
            TableFeedbackState(
              message: '$name chose ${newColour.name.toUpperCase()}',
            ),
          );

        case PlusTwoStacked(:final playerId, :final accumulatedPenalty):
          _feedbackService.playSpecialAction();
          final name = _nameOf(playerId);
          _showFeedback(
            TableFeedbackState(
              message: '$name stacked +2 (Total: +$accumulatedPenalty)',
              isPenaltyAlert: true,
            ),
          );

        case PlusTwoAccepted(:final playerId, :final cardsDrawnCount):
          _feedbackService.playSpecialAction();
          final name = _nameOf(playerId);
          _showFeedback(
            TableFeedbackState(
              message: '$name drew +$cardsDrawnCount penalty',
              highlightedPlayerId: playerId,
              isPenaltyAlert: true,
            ),
          );

        case PlusFourApplied(
          :final targetPlayerId,
          :final chosenColour,
          :final cardsDrawnCount,
        ):
          _feedbackService.playSpecialAction();
          final targetName = _nameOf(targetPlayerId);
          _showFeedback(
            TableFeedbackState(
              message:
                  '$targetName draws +$cardsDrawnCount & skipped (${chosenColour.name.toUpperCase()})',
              highlightedPlayerId: targetPlayerId,
              isPenaltyAlert: true,
            ),
          );

        case DirectionReversed(:final newDirection):
          _feedbackService.playReverseDirection();
          _showFeedback(
            TableFeedbackState(
              message: newDirection == TurnDirection.clockwise
                  ? 'Direction: Clockwise'
                  : 'Direction: Counter-Clockwise',
              isReverseAlert: true,
            ),
          );

        case PlayerSkipped(:final playerId, :final reason):
          if (reason != SkipReason.skipEveryone &&
              reason != SkipReason.wildDrawFour &&
              reason != SkipReason.plusTwoPenalty) {
            _feedbackService.playSpecialAction();
            final name = _nameOf(playerId);
            _showFeedback(
              TableFeedbackState(
                message: '$name skipped!',
                highlightedPlayerId: playerId,
              ),
            );
          }

        case SkipEveryoneApplied(
          :final causedByPlayerId,
          :final skippedPlayerIds,
          :final extraTurnGranted,
        ):
          _feedbackService.playSpecialAction();
          final actorName = _nameOf(causedByPlayerId);
          for (final skippedId in skippedPlayerIds) {
            if (epoch != _sessionEpoch || _disposed) return;
            _highlightedSkippedPlayerId = skippedId;
            _showFeedback(
              TableFeedbackState(
                message: 'Skip Everyone: ${_nameOf(skippedId)} skipped!',
                highlightedPlayerId: skippedId,
              ),
            );
            notifyListeners();
            if (_settings.animationsEnabled &&
                _sequentialHighlightStep > Duration.zero) {
              final stepDelay = Duration(
                milliseconds:
                    (_sequentialHighlightStep.inMilliseconds /
                            activeSpeedMultiplier)
                        .round(),
              );
              await Future<void>.delayed(stepDelay);
            }
          }
          if (epoch != _sessionEpoch || _disposed) return;
          _highlightedSkippedPlayerId = null;
          if (extraTurnGranted) {
            _showFeedback(
              TableFeedbackState(
                message: '$actorName gets another turn!',
                highlightedPlayerId: causedByPlayerId,
              ),
            );
          }

        case UnoDeclared(:final playerId):
          _feedbackService.playUnoCall();
          _showFeedback(
            TableFeedbackState(
              message: '${_nameOf(playerId)} called UNO!',
              highlightedPlayerId: playerId,
              isUnoAlert: true,
            ),
          );

        case UnoMissed(:final playerId, :final penaltyCardsDrawn):
          _feedbackService.playInvalidAction();
          _showFeedback(
            TableFeedbackState(
              message:
                  '${_nameOf(playerId)} missed UNO! (+$penaltyCardsDrawn cards)',
              highlightedPlayerId: playerId,
              isPenaltyAlert: true,
            ),
          );

        case PlayerFinished(:final playerId, :final finishingPosition):
          _feedbackService.playUnoCall();
          _showFeedback(
            TableFeedbackState(
              message: '${_nameOf(playerId)} finished #$finishingPosition!',
              highlightedPlayerId: playerId,
            ),
          );

        case DrawPileRecycled(:final recycledCardCount):
          _feedbackService.playShuffle();
          _showFeedback(
            TableFeedbackState(
              message: 'Draw pile recycled ($recycledCardCount cards)',
            ),
          );

        case SpectatorEligible():
          if (!_isSpectatorMode) {
            _awaitingSpectatorChoice = true;
          }

        case ClassicRoundFinished(
          :final roundNumber,
          :final winnerId,
          :final pointsAwarded,
        ):
          _feedbackService.playRoundWin();
          _showFeedback(
            TableFeedbackState(
              message:
                  'Round $roundNumber: ${_nameOf(winnerId)} won (+$pointsAwarded pts)',
              highlightedPlayerId: winnerId,
              isUnoAlert: true,
            ),
          );

        case GameFinished():
          _feedbackService.playMatchResult();

        default:
          break;
      }
    }
  }

  void _syncUnoTimer() {
    _unoTimer?.cancel();
    if (_disposed || _isPaused || isRoundComplete || _snapshot.isGameComplete) {
      return;
    }

    final window = engine.state.unoWindow;
    if (window == null || window.playerId != _snapshot.viewerPlayerId) return;

    final now = _clock.now();
    final remaining = window.expiresAt.difference(now);
    final wait =
        (remaining.isNegative ? Duration.zero : remaining) +
        const Duration(milliseconds: 50);

    final epoch = _sessionEpoch;
    _unoTimer = Timer(wait, () => _onUnoTimerFired(epoch));
  }

  void _onUnoTimerFired(int epoch) {
    if (epoch != _sessionEpoch || _disposed || _isPaused) return;
    if (_isProcessing) {
      // Defer cleanly while an animation/event loop is committing so we never
      // mutate engine state mid-sequence.
      _unoTimer = Timer(
        const Duration(milliseconds: 50),
        () => _onUnoTimerFired(epoch),
      );
      return;
    }
    final events = engine.checkUnoTimeout();
    if (events.isNotEmpty) {
      _refreshSnapshot();
      unawaited(_processEngineEvents(events, epoch));
      notifyListeners();
    }
  }

  void _refreshSnapshot() {
    _snapshot = engine.humanSnapshot()!;
    if (_selectedCardId != null &&
        !_snapshot.viewerHand.any((c) => c.id == _selectedCardId)) {
      _selectedCardId = null;
    }
  }

  void _showFeedback(TableFeedbackState state) {
    _feedback = state;
    _feedbackTimer?.cancel();
    final epoch = _sessionEpoch;
    _feedbackTimer = Timer(const Duration(seconds: 3), () {
      if (epoch != _sessionEpoch || _disposed) return;
      _feedback = null;
      notifyListeners();
    });
  }

  String _nameOf(String playerId) {
    return _snapshot.playerSummaryById(playerId)?.name ?? playerId;
  }

  void _cancelTimers() {
    _cpuTimer?.cancel();
    _unoTimer?.cancel();
    _feedbackTimer?.cancel();
  }

  @override
  void dispose() {
    _disposed = true;
    _sessionEpoch++;
    _cancelTimers();
    super.dispose();
  }
}
