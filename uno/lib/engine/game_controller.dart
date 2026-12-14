import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../core/configuration/game_config.dart';
import '../core/constants/game_constants.dart';
import '../cpu/cpu_ai.dart';
import 'deck/deck_manager.dart';
import 'events/game_event.dart';
import 'models/card_model.dart';
import 'models/player_state.dart';
import 'models/turn_state.dart';
import 'rules/match_evaluator.dart';
import 'scoring/round_scorer.dart';
import 'turns/turn_order_resolver.dart';

/// Timing configuration allowing instant deterministic unit tests and exact `uno_vertical` pacing in production.
class TimingConfig {
  const TimingConfig({
    required this.preDealPause,
    required this.cardDeal,
    required this.cardMove,
    required this.aiThink,
    required this.aiPostDrawPlay,
    required this.playerReadyDelay,
    required this.statusLock,
    required this.roundWinLock,
    required this.trueSightReveal,
    required this.colorRouletteStep,
    required this.colorRouletteHold,
    required this.lastCardCallTimer,
    required this.scorePanelHold,
    required this.charityStep,
    required this.postShufflePause,
  });

  static const standard = TimingConfig(
    preDealPause: Duration(milliseconds: 260),
    cardDeal: Duration(milliseconds: GameConstants.cardDealMs),
    cardMove: Duration(milliseconds: GameConstants.cardMoveMs),
    aiThink: Duration(milliseconds: GameConstants.aiThinkMs),
    aiPostDrawPlay: Duration(milliseconds: GameConstants.aiPostDrawPlayMs),
    playerReadyDelay: Duration(milliseconds: GameConstants.playerReadyDelayMs),
    statusLock: Duration(milliseconds: GameConstants.statusLockMs),
    roundWinLock: Duration(milliseconds: GameConstants.roundWinLockMs),
    trueSightReveal: Duration(milliseconds: GameConstants.trueSightRevealMs),
    colorRouletteStep: Duration(milliseconds: GameConstants.colorRouletteStepMs),
    colorRouletteHold:
        Duration(milliseconds: GameConstants.colorRouletteFinalHoldMs),
    lastCardCallTimer:
        Duration(milliseconds: GameConstants.lastCardCallTimerMs),
    scorePanelHold: Duration(milliseconds: GameConstants.scorePanelHoldMs),
    charityStep: Duration(milliseconds: 200),
    postShufflePause: Duration(milliseconds: 700),
  );

  static const instant = TimingConfig(
    preDealPause: Duration.zero,
    cardDeal: Duration.zero,
    cardMove: Duration.zero,
    aiThink: Duration.zero,
    aiPostDrawPlay: Duration.zero,
    playerReadyDelay: Duration.zero,
    statusLock: Duration.zero,
    roundWinLock: Duration.zero,
    trueSightReveal: Duration.zero,
    colorRouletteStep: Duration.zero,
    colorRouletteHold: Duration.zero,
    lastCardCallTimer: Duration.zero,
    scorePanelHold: Duration.zero,
    charityStep: Duration.zero,
    postShufflePause: Duration.zero,
  );

  final Duration preDealPause;
  final Duration cardDeal;
  final Duration cardMove;
  final Duration aiThink;
  final Duration aiPostDrawPlay;
  final Duration playerReadyDelay;
  final Duration statusLock;
  final Duration roundWinLock;
  final Duration trueSightReveal;
  final Duration colorRouletteStep;
  final Duration colorRouletteHold;
  final Duration lastCardCallTimer;
  final Duration scorePanelHold;
  final Duration charityStep;
  final Duration postShufflePause;
}

/// High-level state of the active match.
enum GamePhase {
  idle,
  dealing,
  turnWaiting,
  animating,
  pickingColor,
  targetingPlayer,
  selectingCharityCards,
  trueSightRevealing,
  roundSummary,
  matchComplete,
}

/// Pure-Dart game controller faithfully implementing `uno_vertical/js/game.js`.
class GameController extends ChangeNotifier {
  GameController({
    this._timing = TimingConfig.standard,
    Random? random,
    this._onStateChanged,
    this._onEvent,
  })  : _deckManager = DeckManager(random: random),
        _cpuAi = CpuAi(random: random);

  final TimingConfig _timing;
  final DeckManager _deckManager;
  final CpuAi _cpuAi;
  final void Function()? _onStateChanged;
  final void Function(GameEvent event)? _onEvent;

  late GameConfig _config;
  final List<PlayerState> players = <PlayerState>[];
  final MatchState match = MatchState();
  final TurnState turn = TurnState();

  GamePhase phase = GamePhase.idle;
  bool hudVisible = false;
  int? skippedPlayerBadge;
  int? lockedTargetPlayerBadge;
  int? revealedOpponentIndex;
  int? rouletteHighlightedColorIndex;
  int? inFlightDiscardCardId;
  String? guidePrompt;
  RoundScoreResult? lastRoundResult;

  int _sessionToken = 0;
  bool _disposed = false;
  bool _paused = false;
  Completer<void>? _unoCallCompleter;
  final List<_PendingDelay> _pendingDelays = <_PendingDelay>[];

  bool get isPaused => _paused;

  /// True at stable turn/phase boundaries worth persisting (skips per-card deal
  /// and 90ms roulette frames to avoid excessive JSON + disk I/O bursts).
  bool get shouldPersistSnapshot =>
      phase != GamePhase.idle &&
      phase != GamePhase.matchComplete &&
      phase != GamePhase.dealing &&
      rouletteHighlightedColorIndex == null;

  GameConfig get config => _config;
  List<CardModel> get drawPile => _deckManager.drawPile;
  List<CardModel> get discardPile => _deckManager.discardPile;
  CardModel? get topDrawCard => _deckManager.topDrawCard;
  CardModel? get topDiscardCard => _deckManager.topDiscardCard;
  int get activePlayerCount {
    var count = 0;
    for (final p in players) {
      if (p.active) count++;
    }
    return count;
  }

  /// Human-playable cards right now (`checkPossibleCard(0)`).
  List<CardModel> get humanPlayableCards {
    if (players.isEmpty ||
        turn.currentPlayer != 0 ||
        !turn.actionEnabled ||
        turn.animating ||
        turn.played ||
        phase != GamePhase.turnWaiting) {
      return const [];
    }
    return MatchEvaluator.playableCards(players[0].hand, match);
  }

  bool get canHumanTapDrawPile =>
      players.isNotEmpty &&
      turn.currentPlayer == 0 &&
      turn.actionEnabled &&
      !turn.animating &&
      !turn.played &&
      turn.drawCardEnabled &&
      phase == GamePhase.turnWaiting;

  bool get canHumanTapUnoCall =>
      players.isNotEmpty &&
      players[0].hand.length == 1 &&
      !players[0].unoCalled &&
      hudVisible &&
      phase != GamePhase.roundSummary &&
      phase != GamePhase.matchComplete;

  /// Starts a new match with [config].
  Future<void> startMatch(GameConfig config) async {
    _sessionToken++;
    final token = _sessionToken;
    _config = config;
    players
      ..clear()
      ..addAll(List.generate(
        config.playerCount,
        (i) => PlayerState(
          index: i,
          name: 'PLAYER ${i + 1}',
          isHuman: i == 0,
        ),
      ));
    await _startRound(token);
  }

  /// Pauses or resumes active controller timers without mutating turn state.
  void setPaused(bool paused) {
    if (_disposed || _paused == paused) return;
    _paused = paused;
    if (paused) {
      for (final wait in _pendingDelays) {
        wait.timer?.cancel();
        wait.timer = null;
        if (wait.stopwatch.isRunning) {
          wait.stopwatch.stop();
          final left = wait.remaining - wait.stopwatch.elapsed;
          wait.remaining = left > Duration.zero ? left : Duration.zero;
        }
      }
    } else {
      for (final wait in List<_PendingDelay>.from(_pendingDelays)) {
        _schedulePendingDelay(wait);
      }
    }
    _notify();
  }

  /// Exports complete serializable game-engine state for offline persistence.
  Map<String, dynamic>? exportSnapshot() {
    if (phase == GamePhase.idle ||
        phase == GamePhase.matchComplete ||
        players.isEmpty) {
      return null;
    }
    return {
      'version': 1,
      'config': {
        'playerCount': _config.playerCount,
        'goalPointIndex': _config.goalPointIndex,
        'mode': _config.mode.name,
        'cpuIntelligences': _config.normalizedCpuIntelligences,
      },
      'phase': phase.name,
      'hudVisible': hudVisible,
      'drawPile': [for (final c in _deckManager.drawPile) c.toJson()],
      'discardPile': [for (final c in _deckManager.discardPile) c.toJson()],
      'players': [for (final p in players) p.toJson()],
      'match': match.toJson(),
      'turn': turn.toJson(),
      if (skippedPlayerBadge != null) 'skippedPlayerBadge': skippedPlayerBadge,
      if (lockedTargetPlayerBadge != null)
        'lockedTargetPlayerBadge': lockedTargetPlayerBadge,
      if (revealedOpponentIndex != null)
        'revealedOpponentIndex': revealedOpponentIndex,
      if (guidePrompt != null) 'guidePrompt': guidePrompt,
      if (lastRoundResult != null) 'lastRoundResult': lastRoundResult!.toJson(),
    };
  }

  /// Restores an interrupted match safely, repairing any mid-animation phase.
  bool restoreFromSnapshot(
    Map<String, dynamic> data, {
    bool resumeLoops = true,
  }) {
    if (_disposed) return false;
    try {
      final cfgMap = data['config'] as Map<String, dynamic>;
      final modeName = cfgMap['mode'] as String;
      final restoredMode = GameMode.values.byName(modeName);
      final rawCpuList = cfgMap['cpuIntelligences'];
      final restoredCpuIntelligences = rawCpuList is List
          ? rawCpuList.whereType<num>().map((e) => e.toInt()).toList()
          : const <int>[];
      final restoredConfig = GameConfig(
        playerCount: (cfgMap['playerCount'] as num).toInt().clamp(
              GameConstants.minPlayers,
              GameConstants.maxPlayers,
            ),
        goalPointIndex: (cfgMap['goalPointIndex'] as num).toInt().clamp(
              0,
              GameConstants.goalPointOptions.length - 1,
            ),
        mode: restoredMode == GameMode.unoX ? GameMode.classic : restoredMode,
        cpuIntelligences: restoredCpuIntelligences,
      );

      final savedPhase = GamePhase.values.byName(data['phase'] as String);
      if (savedPhase == GamePhase.idle ||
          savedPhase == GamePhase.matchComplete) {
        return false;
      }

      final restoredPlayers = (data['players'] as List<dynamic>)
          .map((e) => PlayerState.fromJson(e as Map<String, dynamic>))
          .toList();
      if (restoredPlayers.length != restoredConfig.playerCount) {
        return false;
      }

      final restoredDraw = (data['drawPile'] as List<dynamic>)
          .map((e) => CardModel.fromJson(e as Map<String, dynamic>))
          .toList();
      final restoredDiscard = (data['discardPile'] as List<dynamic>)
          .map((e) => CardModel.fromJson(e as Map<String, dynamic>))
          .toList();

      _sessionToken++;
      final token = _sessionToken;
      _paused = false;
      _cancelAllPendingDelays();
      _completeUnoWaiter();

      _config = restoredConfig;
      players
        ..clear()
        ..addAll(restoredPlayers);
      _deckManager.drawPile
        ..clear()
        ..addAll(restoredDraw);
      _deckManager.discardPile
        ..clear()
        ..addAll(restoredDiscard);

      match.applyJson(data['match'] as Map<String, dynamic>);
      turn.applyJson(data['turn'] as Map<String, dynamic>);
      if (turn.currentPlayer < 0 || turn.currentPlayer >= players.length) {
        turn.currentPlayer = 0;
      }

      hudVisible = data['hudVisible'] as bool? ?? true;
      skippedPlayerBadge = (data['skippedPlayerBadge'] as num?)?.toInt();
      lockedTargetPlayerBadge =
          (data['lockedTargetPlayerBadge'] as num?)?.toInt();
      revealedOpponentIndex = (data['revealedOpponentIndex'] as num?)?.toInt();
      rouletteHighlightedColorIndex = null;
      inFlightDiscardCardId = null;
      guidePrompt = data['guidePrompt'] as String?;
      final lrJson = data['lastRoundResult'] as Map<String, dynamic>?;
      lastRoundResult =
          lrJson == null ? null : RoundScoreResult.fromJson(lrJson);

      if (savedPhase == GamePhase.animating &&
          _deckManager.topDiscardCard != null &&
          match.color == null) {
        _updateMatchFromCard(_deckManager.topDiscardCard!);
      }

      // Normalize transient phase immediately before async continuation.
      if (savedPhase == GamePhase.animating) {
        phase = GamePhase.turnWaiting;
      } else {
        phase = savedPhase;
      }
      if (phase == GamePhase.turnWaiting && turn.currentPlayer == 0 && !turn.played) {
        turn.actionEnabled = true;
      }
      _notify();

      if (resumeLoops) {
        unawaited(_resumeRestoredState(token, savedPhase));
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> _resumeRestoredState(int token, GamePhase savedPhase) async {
    await Future<void>.delayed(Duration.zero);
    if (!_isValidSession(token)) return;

    if (savedPhase == GamePhase.dealing || _deckManager.discardPile.isEmpty) {
      // Top up any partial deal deterministically and flip an opening discard.
      for (var cardIdx = 0; cardIdx < GameConstants.initialHandSize; cardIdx++) {
        for (var pIdx = 0; pIdx < players.length; pIdx++) {
          if (players[pIdx].hand.length <= cardIdx &&
              _deckManager.drawPile.isNotEmpty) {
            players[pIdx].hand.add(_deckManager.drawPile.removeAt(0));
          }
        }
      }
      await _flipOpeningDiscardCard(token);
      return;
    }

    hudVisible = true;
    switch (savedPhase) {
      case GamePhase.idle:
      case GamePhase.matchComplete:
        return;
      case GamePhase.dealing:
        return;
      case GamePhase.pickingColor:
        if (turn.currentPlayer == 0) {
          phase = GamePhase.pickingColor;
          _notify();
        } else {
          await _enterColorPicker(token);
        }
      case GamePhase.targetingPlayer:
        if (turn.currentPlayer == 0) {
          phase = GamePhase.targetingPlayer;
          _notify();
        } else {
          await _enterTargetSelection(token);
        }
      case GamePhase.selectingCharityCards:
        if (turn.currentPlayer == 0) {
          phase = GamePhase.selectingCharityCards;
          _notify();
        } else {
          await _autoGiveCharityCards(token);
        }
      case GamePhase.trueSightRevealing:
        await _delay(_timing.trueSightReveal);
        if (!_isValidSession(token)) return;
        revealedOpponentIndex = null;
        lockedTargetPlayerBadge = null;
        _notify();
        await _checkRoundEnd(token);
      case GamePhase.roundSummary:
        if (lastRoundResult?.matchEnded == true) {
          phase = GamePhase.matchComplete;
          _notify();
        } else {
          await _delay(_timing.scorePanelHold);
          if (!_isValidSession(token)) return;
          await _startRound(token);
        }
      case GamePhase.turnWaiting:
      case GamePhase.animating:
        if (players[turn.currentPlayer].hand.isEmpty) {
          await _checkDiscardCard(token, turn.lastCardType ?? match.type);
          return;
        }
        if (turn.played) {
          await _checkRoundEnd(token);
          return;
        }
        await _loopCardAction(token);
    }
  }

  /// Stops the active match cleanly (e.g., on Exit confirm).
  void stopMatch() {
    _sessionToken++;
    _paused = false;
    _cancelAllPendingDelays();
    _completeUnoWaiter();
    phase = GamePhase.idle;
    hudVisible = false;
    skippedPlayerBadge = null;
    lockedTargetPlayerBadge = null;
    revealedOpponentIndex = null;
    rouletteHighlightedColorIndex = null;
    inFlightDiscardCardId = null;
    guidePrompt = null;
    lastRoundResult = null;
    _notify();
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _sessionToken++;
    _paused = false;
    _cancelAllPendingDelays();
    _completeUnoWaiter();
    super.dispose();
  }

  void _cancelAllPendingDelays() {
    for (final wait in _pendingDelays) {
      wait.timer?.cancel();
      wait.timer = null;
      wait.stopwatch.stop();
      if (!wait.completer.isCompleted) {
        wait.completer.complete();
      }
    }
    _pendingDelays.clear();
  }

  void _completeUnoWaiter() {
    final completer = _unoCallCompleter;
    _unoCallCompleter = null;
    if (completer != null && !completer.isCompleted) {
      completer.complete();
    }
    for (var i = _pendingDelays.length - 1; i >= 0; i--) {
      final wait = _pendingDelays[i];
      if (identical(wait.externalCancel, completer)) {
        wait.timer?.cancel();
        wait.timer = null;
        wait.stopwatch.stop();
        _pendingDelays.removeAt(i);
        if (!wait.completer.isCompleted) {
          wait.completer.complete();
        }
      }
    }
  }

  Future<void> _startRound(int token) async {
    if (!_isValidSession(token)) return;
    phase = GamePhase.dealing;
    hudVisible = false;
    skippedPlayerBadge = null;
    lockedTargetPlayerBadge = null;
    revealedOpponentIndex = null;
    rouletteHighlightedColorIndex = null;
    inFlightDiscardCardId = null;
    guidePrompt = null;
    lastRoundResult = null;

    match.reset();
    turn.resetForRound();
    for (final p in players) {
      p.resetForRound();
    }

    _deckManager.drawPile
      ..clear()
      ..addAll(_deckManager.buildShuffledDeck(_config.mode));
    _deckManager.discardPile.clear();
    _emit(const SoundEvent(GameSound.cardShuffle));
    _notify();

    await _delay(_timing.preDealPause);
    if (!_isValidSession(token)) return;

    // Sequential round-robin deal (`7 × N` cards).
    for (var cardIdx = 0; cardIdx < GameConstants.initialHandSize; cardIdx++) {
      for (var pIdx = 0; pIdx < players.length; pIdx++) {
        if (!_isValidSession(token)) return;
        final dealt = _deckManager.drawPile.removeAt(0);
        players[pIdx].hand.add(dealt);
        _emit(const SoundEvent(GameSound.cardDeal));
        if (pIdx == 0) {
          _emit(const SoundEvent(GameSound.cardFlip));
        }
        _emit(CardDealtEvent(
          playerIndex: pIdx,
          card: dealt,
          revealToHuman: pIdx == 0,
        ));
        _notify();
        await _delay(_timing.cardDeal);
      }
    }

    if (!_isValidSession(token)) return;
    await _flipOpeningDiscardCard(token);
  }

  Future<void> _flipOpeningDiscardCard(int token) async {
    final maxAttempts = _deckManager.drawPile.length;
    var attempts = 0;
    while (_isValidSession(token)) {
      final card = _deckManager.takeNextDrawCard();
      if (card == null) break;

      if (card.type.excludesFirstDiscard &&
          attempts < maxAttempts &&
          _deckManager.drawPile.isNotEmpty) {
        attempts++;
        _deckManager.returnCardToDrawPile(card);
        continue;
      }

      _deckManager.discardPile.add(card);
      _emit(const SoundEvent(GameSound.cardFlip));
      _emit(const SoundEvent(GameSound.cardDeal));
      _updateMatchFromCard(card);
      hudVisible = true;
      _notify();
      await _delay(_timing.cardMove);
      if (!_isValidSession(token)) return;

      _emit(DirectionChangedEvent(isReversed: turn.reverse));
      _emit(SoundEvent(
        turn.reverse ? GameSound.directionReverse : GameSound.direction,
      ));
      await _checkDiscardCard(token, card.type);
      return;
    }
  }

  /// Human taps a card in hand during normal turn or Charity card selection.
  Future<void> playHumanCard(CardModel card) async {
    final token = _sessionToken;
    if (players.isEmpty || turn.currentPlayer != 0) return;

    if (phase == GamePhase.selectingCharityCards && turn.giveCard) {
      await _giveCharityCard(token, card);
      return;
    }

    if (phase != GamePhase.turnWaiting ||
        !turn.actionEnabled ||
        turn.animating ||
        turn.played) {
      return;
    }

    if (!MatchEvaluator.isCardPlayable(card, match)) return;
    if (!players[0].hand.contains(card)) return;

    await _discardPlayerCard(token, 0, card, flipReveal: false);
  }

  /// Human taps the draw pile when no playable card is in hand.
  Future<void> drawHumanCard() async {
    final token = _sessionToken;
    if (!canHumanTapDrawPile) return;
    turn.drawCount++;
    await _drawPlayerCard(token, isForcedDraw: false);
    await _loopCardAction(token);
  }

  /// Human taps the "1" (UNO) call button.
  void callHumanUno() {
    if (!canHumanTapUnoCall) return;
    players[0].unoCalled = true;
    _emit(const SoundEvent(GameSound.call));
    _emit(const UnoCalledEvent(playerIndex: 0));
    _completeUnoWaiter();
    _notify();
  }

  /// Human selects a color on Wild / Wild Draw 4 / Frozen Color.
  Future<void> selectHumanColor(CardColor color) async {
    final token = _sessionToken;
    if (phase != GamePhase.pickingColor || turn.currentPlayer != 0) return;
    phase = GamePhase.animating;
    await _resolvePickedColor(token, color);
  }

  /// Human taps an active opponent aim target on a Special card.
  Future<void> selectHumanTarget(int targetPlayerIndex) async {
    final token = _sessionToken;
    if (phase != GamePhase.targetingPlayer || turn.currentPlayer != 0) return;
    if (targetPlayerIndex == 0 ||
        targetPlayerIndex < 0 ||
        targetPlayerIndex >= players.length ||
        !players[targetPlayerIndex].active) {
      return;
    }

    phase = GamePhase.animating;
    _emit(const SoundEvent(GameSound.call));
    await _resolveTargetSelection(token, targetPlayerIndex);
  }

  Future<void> _discardPlayerCard(
    int token,
    int playerIndex,
    CardModel card, {
    required bool flipReveal,
  }) async {
    if (!_isValidSession(token)) return;
    phase = GamePhase.animating;
    turn.played = true;
    turn.actionEnabled = false;
    turn.emptyDeckPassStreak = 0;
    match.count++;

    players[playerIndex].hand.remove(card);
    _deckManager.discardPile.add(card);
    inFlightDiscardCardId = card.id;
    if (flipReveal) {
      _emit(const SoundEvent(GameSound.cardFlip));
    }
    _emit(const SoundEvent(GameSound.cardDeal));
    _emit(CardPlayedEvent(
      playerIndex: playerIndex,
      card: card,
      flipReveal: flipReveal,
    ));
    _notify();

    await _delay(_timing.cardMove);
    if (!_isValidSession(token)) return;
    inFlightDiscardCardId = null;
    _updateMatchFromCard(card);
    _notify();
    await _checkDiscardCard(token, card.type);
  }

  void _updateMatchFromCard(CardModel card) {
    match.type = card.type;

    var isFrozen = turn.frozenColor;
    if (turn.frozenPick) {
      isFrozen = false;
      turn.frozenPick = false;
      turn.frozenColor = true;
      _emit(const SoundEvent(GameSound.freeze));
    }

    if (!card.type.excludesMatchUpdate) {
      if (!isFrozen) {
        match.color = card.color;
      }
      match.numberValue = card.numberValue;
    }

    if (match.color != null && match.lastColor != match.color && !isFrozen) {
      match.lastColor = match.color;
      _emit(const SoundEvent(GameSound.color));
      _emit(ColorChangedEvent(
        color: match.color!,
        isFrozen: turn.frozenColor,
      ));
    }
  }

  Future<void> _checkDiscardCard(int token, CardType cardType) async {
    if (!_isValidSession(token)) return;
    turn.lastCardType = cardType;
    turn.drawCardsTotal = 0;

    if (players[turn.currentPlayer].hand.isEmpty) {
      if (cardType == CardType.draw2 || cardType == CardType.wilddraw4) {
        await _dealFinalCardDrawPenalty(token, cardType);
        if (!_isValidSession(token)) return;
      }
      await _handleRoundWin(token, statusKey: 'emptycards', subtitle: 'NO CARDS LEFT');
      return;
    }
    if (activePlayerCount == 1) {
      await _handleRoundWin(
        token,
        statusKey: 'nomoreplayers',
        subtitle: 'NO MORE PLAYERS',
      );
      return;
    }
    if (turn.emptyDeckPassStreak >= activePlayerCount &&
        _deckManager.drawPile.isEmpty &&
        _deckManager.discardPile.length <= 1) {
      final activePlayers = players.where((p) => p.active).toList()
        ..sort((a, b) => a.handPoints.compareTo(b.handPoints));
      turn.currentPlayer = activePlayers.first.index;
      await _handleRoundWin(
        token,
        statusKey: 'stalemate',
        subtitle: 'NO CARDS TO PLAY',
      );
      return;
    }

    switch (cardType) {
      case CardType.number:
        await _checkRoundEnd(token);
      case CardType.draw2:
        turn.drawCards = turn.drawCardsTotal = 2;
        await _showCardActionBanner(token, cardType);
      case CardType.reverse:
        turn.reverseTurn = true;
        if (activePlayerCount == 2 || match.count == 0) {
          turn.reverseCount = 1;
        } else {
          turn.reverseCount = 2;
        }
        await _showCardActionBanner(token, cardType);
      case CardType.skip:
        turn.skip = true;
        _setSkipBadge(forNextPlayer: true);
        await _showCardActionBanner(token, cardType);
      case CardType.wild:
        turn.pickColors = true;
        await _showCardActionBanner(token, cardType);
      case CardType.wilddraw4:
        turn.pickColors = true;
        turn.drawCards = turn.drawCardsTotal = 4;
        await _showCardActionBanner(token, cardType);
      case CardType.truesight:
        turn.revealCard = true;
        turn.targetPlayerAim = true;
        await _showCardActionBanner(token, cardType);
      case CardType.oneforme:
        turn.targetPlayer = turn.currentPlayer;
        turn.targetDrawCards = 1;
        turn.targetDrawCard = true;
        await _showCardActionBanner(token, cardType);
      case CardType.devildeal:
        turn.queue.addAll(const [
          TurnQueueAction(
            action: CardType.reverse,
            reverseTurn: true,
            reverseCount: 2,
          ),
          TurnQueueAction(action: CardType.skip),
          TurnQueueAction(
            action: CardType.draw2,
            targetDrawCards: 2,
            targetDrawCard: true,
            played: true,
          ),
        ]);
        await _showCardActionBanner(token, cardType);
      case CardType.charity:
        turn.targetPlayerAim = true;
        turn.giveCards = 2;
        turn.giveCard = true;
        await _showCardActionBanner(token, cardType);
      case CardType.targeteddraw2:
        turn.targetPlayerAim = true;
        turn.queue.add(const TurnQueueAction(
          action: CardType.draw2,
          targetDrawCards: 2,
          targetDrawCard: true,
          continuePlay: true,
        ));
        await _showCardActionBanner(token, cardType);
      case CardType.eliminatedplayer:
        turn.targetPlayerAim = true;
        turn.removePlayer = true;
        await _showCardActionBanner(token, cardType);
      case CardType.frozencolor:
        turn.pickColors = true;
        turn.frozenPick = true;
        turn.frozenSkip = true;
        turn.frozenResetPlayer = turn.currentPlayer;
        await _showCardActionBanner(token, cardType);
    }
  }

  Future<void> _dealFinalCardDrawPenalty(int token, CardType cardType) async {
    final drawCount = cardType == CardType.wilddraw4 ? 4 : 2;
    final victimIdx = TurnOrderResolver.findNextActivePlayer(
      currentPlayer: turn.currentPlayer,
      players: players,
      isReversed: turn.reverse,
    );
    if (victimIdx == turn.currentPlayer) return;

    phase = GamePhase.animating;
    _emit(const SoundEvent(GameSound.action));
    _emit(StatusBannerEvent(
      statusKey: cardType.name,
      title: '',
      subtitle: cardType.bannerText,
      cardType: cardType,
    ));
    _notify();
    await _delay(_timing.statusLock);
    if (!_isValidSession(token)) return;

    for (var i = 0; i < drawCount; i++) {
      final drawn = _deckManager.takeNextDrawCard(
        onReshuffled: () => _emit(const SoundEvent(GameSound.cardShuffle)),
      );
      if (drawn == null) break;
      players[victimIdx].hand.add(drawn);
      players[victimIdx].unoCalled = false;
      _emit(const SoundEvent(GameSound.cardDeal));
      if (victimIdx == 0) {
        _emit(const SoundEvent(GameSound.cardFlip));
      }
      _emit(CardDrawnEvent(
        playerIndex: victimIdx,
        card: drawn,
        revealToHuman: victimIdx == 0,
      ));
      _notify();
      await _delay(_timing.cardDeal);
      if (!_isValidSession(token)) return;
    }
  }

  Future<void> _showCardActionBanner(int token, CardType cardType) async {
    if (!_isValidSession(token)) return;
    phase = GamePhase.animating;
    _emit(const SoundEvent(GameSound.action));
    _emit(StatusBannerEvent(
      statusKey: cardType.name,
      title: '',
      subtitle: cardType.bannerText,
      cardType: cardType,
    ));
    _notify();
    await _delay(_timing.statusLock);
    if (!_isValidSession(token)) return;
    await _checkRoundEnd(token);
  }

  Future<void> _handleRoundWin(
    int token, {
    required String statusKey,
    required String subtitle,
  }) async {
    if (!_isValidSession(token)) return;
    phase = GamePhase.animating;
    turn.highlight = false;
    turn.actionEnabled = false;
    final winner = players[turn.currentPlayer];

    _emit(const SoundEvent(GameSound.winner));
    _emit(StatusBannerEvent(
      statusKey: statusKey,
      title: '${winner.name} WON',
      subtitle: subtitle,
    ));
    _notify();

    await _delay(_timing.roundWinLock);
    if (!_isValidSession(token)) return;

    // Reveal all opponents' cards and award points.
    final result = RoundScorer.applyRoundWin(
      players: players,
      winnerIndex: turn.currentPlayer,
      goalPoints: _config.goalPoints,
    );
    lastRoundResult = result;
    phase = GamePhase.roundSummary;
    _emit(const SoundEvent(GameSound.point));
    _emit(RoundEndedEvent(
      winnerIndex: result.winnerIndex,
      pointsEarned: result.pointsEarned,
      matchEnded: result.matchEnded,
    ));
    _notify();

    await _delay(_timing.scorePanelHold);
    if (!_isValidSession(token)) return;

    if (result.matchEnded) {
      phase = GamePhase.matchComplete;
      _emit(const SoundEvent(GameSound.result));
      _notify();
    } else {
      await _startRound(token);
    }
  }

  Future<void> _checkRoundEnd(int token) async {
    if (!_isValidSession(token)) return;
    turn.actionEnabled = false;
    skippedPlayerBadge = null;

    if (players[turn.currentPlayer].hand.isEmpty) {
      await _handleRoundWin(token, statusKey: 'emptycards', subtitle: 'NO CARDS LEFT');
      return;
    }
    if (activePlayerCount == 1) {
      await _handleRoundWin(
        token,
        statusKey: 'nomoreplayers',
        subtitle: 'NO MORE PLAYERS',
      );
      return;
    }
    if (turn.emptyDeckPassStreak >= activePlayerCount &&
        _deckManager.drawPile.isEmpty &&
        _deckManager.discardPile.length <= 1) {
      final activePlayers = players.where((p) => p.active).toList()
        ..sort((a, b) => a.handPoints.compareTo(b.handPoints));
      turn.currentPlayer = activePlayers.first.index;
      await _handleRoundWin(
        token,
        statusKey: 'stalemate',
        subtitle: 'NO CARDS TO PLAY',
      );
      return;
    }

    if (turn.targetDrawCard && turn.targetPlayer == turn.currentPlayer) {
      turn.targetDrawCard = false;
      turn.drawCards = turn.drawCardsTotal = turn.targetDrawCards;
      await _loopCardAction(token);
      return;
    }

    if (turn.pickColors) {
      turn.pickColors = false;
      await _enterColorPicker(token);
      return;
    }

    if (turn.targetPlayerAim) {
      turn.targetPlayerAim = false;
      await _enterTargetSelection(token);
      return;
    }

    if (match.count == 0 && match.active) {
      if (turn.drawCount > 0 || turn.loseTurn) {
        await _nextPlayerTurn(token, advance: true);
      } else {
        await _nextPlayerTurn(token, advance: false);
      }
      return;
    }

    if (turn.frozenSkip) {
      turn.frozenSkip = false;
      await _nextPlayerTurn(token, advance: true);
      return;
    }

    final current = players[turn.currentPlayer];
    if (current.hand.length == 1 && !current.unoCalled && !turn.penalty) {
      if (current.index != 0) {
        if (_cpuAi.shouldCallUno(
          intelligence: _config.intelligenceForSeat(current.index),
        )) {
          current.unoCalled = true;
          _emit(const SoundEvent(GameSound.call));
          _emit(UnoCalledEvent(playerIndex: current.index));
          _notify();
        }
      } else if (_timing.lastCardCallTimer > Duration.zero) {
        final completer = Completer<void>();
        _unoCallCompleter = completer;
        await Future.any([
          completer.future,
          _waitCancellableDuration(_timing.lastCardCallTimer, token, completer),
        ]);
        if (identical(_unoCallCompleter, completer)) {
          _unoCallCompleter = null;
        }
        if (!_isValidSession(token)) return;
      }

      if (!current.unoCalled) {
        // Missed UNO call -> apply 2-card penalty equally to Human and CPU
        // (`checkCallPenalty`, `game.js:2800-2805` & `uno/js/main.js`).
        turn.penalty = true;
        turn.penaltyCards = 2;
        phase = GamePhase.animating;
        _emit(const SoundEvent(GameSound.warning));
        _emit(StatusBannerEvent(
          statusKey: 'penalty',
          title: current.name,
          subtitle: 'PENALTY 2 CARDS',
        ));
        _notify();
        await _delay(_timing.statusLock);
        if (!_isValidSession(token)) return;
        await _loopCardAction(token);
        return;
      }
    }

    turn.penalty = false;
    await _nextPlayerTurn(token, advance: true);
  }

  Future<void> _enterColorPicker(int token) async {
    if (!_isValidSession(token)) return;
    phase = GamePhase.pickingColor;
    _notify();

    if (turn.currentPlayer == 0) {
      return; // wait for selectHumanColor()
    }

    final chosen = _cpuAi.pickColor(
      players[turn.currentPlayer].hand,
      intelligence: _config.intelligenceForSeat(turn.currentPlayer),
    );
    final targetIndex = chosen.index;
    const roundMax = 2;
    for (var round = 0; round <= roundMax + 1; round++) {
      for (var colorIdx = 0; colorIdx < CardColor.values.length; colorIdx++) {
        if (!_isValidSession(token)) return;
        rouletteHighlightedColorIndex = colorIdx;
        _emit(const SoundEvent(GameSound.colorPick));
        _notify();
        if (round > roundMax && colorIdx == targetIndex) {
          await _delay(_timing.colorRouletteHold);
          if (!_isValidSession(token)) return;
          rouletteHighlightedColorIndex = null;
          await _resolvePickedColor(token, chosen);
          return;
        }
        await _delay(_timing.colorRouletteStep);
      }
    }
  }

  Future<void> _resolvePickedColor(int token, CardColor color) async {
    if (!_isValidSession(token)) return;
    match.numberValue = null;
    match.color = color;
    phase = GamePhase.animating;
    if (turn.frozenPick) {
      turn.frozenPick = false;
      turn.frozenColor = true;
      _emit(const SoundEvent(GameSound.freeze));
    }
    if (match.lastColor != match.color && !turn.frozenColor) {
      match.lastColor = match.color;
      _emit(const SoundEvent(GameSound.color));
      _emit(ColorChangedEvent(color: color, isFrozen: turn.frozenColor));
    } else if (turn.frozenColor) {
      // Ensure indicator reflects chosen frozen color when frozen activates.
      match.lastColor = match.color;
      _emit(ColorChangedEvent(color: color, isFrozen: true));
    }
    _notify();
    await _checkRoundEnd(token);
  }

  Future<void> _enterTargetSelection(int token) async {
    if (!_isValidSession(token)) return;
    phase = GamePhase.targetingPlayer;
    guidePrompt =
        turn.currentPlayer == 0 ? 'TARGET A PLAYER' : 'TARGETING PLAYERS';
    _notify();

    if (turn.currentPlayer == 0) {
      return; // wait for selectHumanTarget()
    }

    final targetIndex = _cpuAi.pickTargetOpponent(
      currentPlayer: turn.currentPlayer,
      players: players,
      isReversed: turn.reverse,
      intelligence: _config.intelligenceForSeat(turn.currentPlayer),
    );
    lockedTargetPlayerBadge = targetIndex;
    _emit(const SoundEvent(GameSound.target));
    _emit(TargetLockedEvent(targetPlayerIndex: targetIndex));
    _notify();

    await _delay(_timing.aiThink);
    if (!_isValidSession(token)) return;
    await _resolveTargetSelection(token, targetIndex);
  }

  Future<void> _resolveTargetSelection(int token, int targetPlayerIndex) async {
    if (!_isValidSession(token)) return;
    lockedTargetPlayerBadge = targetPlayerIndex;
    guidePrompt = null;
    _emit(TargetLockedEvent(targetPlayerIndex: targetPlayerIndex));
    _notify();

    if (turn.revealCard) {
      turn.revealCard = false;
      if (turn.currentPlayer == 0) {
        phase = GamePhase.trueSightRevealing;
        revealedOpponentIndex = targetPlayerIndex;
        _emit(const SoundEvent(GameSound.cardFlip));
        _emit(TrueSightRevealEvent(
          targetPlayerIndex: targetPlayerIndex,
          revealed: true,
        ));
        _notify();
        await _delay(_timing.trueSightReveal);
        if (!_isValidSession(token)) return;
        revealedOpponentIndex = null;
        _emit(const SoundEvent(GameSound.cardFlip));
        _emit(TrueSightRevealEvent(
          targetPlayerIndex: targetPlayerIndex,
          revealed: false,
        ));
      }
      lockedTargetPlayerBadge = null;
      await _checkRoundEnd(token);
      return;
    }

    if (turn.giveCard) {
      turn.targetPlayer = targetPlayerIndex;
      if (turn.currentPlayer == 0) {
        phase = GamePhase.selectingCharityCards;
        guidePrompt = 'SELECT TWO CARDS';
        turn.actionEnabled = true;
        turn.played = false;
        _notify();
      } else {
        guidePrompt = 'SELECTING TWO CARDS';
        _notify();
        await _autoGiveCharityCards(token);
      }
      return;
    }

    if (turn.removePlayer) {
      turn.removePlayer = false;
      lockedTargetPlayerBadge = null;
      players[targetPlayerIndex].active = false;
      players[targetPlayerIndex].unoCalled = false;
      _emit(const SoundEvent(GameSound.eliminated));
      _emit(PlayerEliminatedEvent(playerIndex: targetPlayerIndex));
      _notify();
      await _checkRoundEnd(token);
      return;
    }

    // Targeted Draw 2 (`targeteddraw2`).
    lockedTargetPlayerBadge = null;
    turn.currentPlayer = targetPlayerIndex;
    await _nextPlayerTurn(token, advance: false);
  }

  Future<void> _giveCharityCard(int token, CardModel card) async {
    if (!_isValidSession(token)) return;
    final giver = players[turn.currentPlayer];
    final targetIdx = turn.targetPlayer;
    if (targetIdx == null || !giver.hand.contains(card)) return;

    turn.giveCards--;
    giver.hand.remove(card);
    players[targetIdx].hand.add(card);
    players[targetIdx].unoCalled = false;
    _emit(const SoundEvent(GameSound.cardDeal));
    _emit(CardDrawnEvent(
      playerIndex: targetIdx,
      card: card,
      revealToHuman: targetIdx == 0,
    ));
    _notify();

    if (turn.giveCards == 0 || giver.hand.isEmpty) {
      lockedTargetPlayerBadge = null;
      guidePrompt = null;
      turn.giveCard = false;
      turn.actionEnabled = false;
      turn.played = true;
      phase = GamePhase.animating;
      await _checkRoundEnd(token);
    }
  }

  Future<void> _autoGiveCharityCards(int token) async {
    while (_isValidSession(token)) {
      final giver = players[turn.currentPlayer];
      final targetIdx = turn.targetPlayer!;
      final card = _cpuAi.pickCharityCard(
        giver.hand,
        intelligence: _config.intelligenceForSeat(giver.index),
      );
      turn.giveCards--;
      giver.hand.remove(card);
      players[targetIdx].hand.add(card);
      players[targetIdx].unoCalled = false;
      _emit(const SoundEvent(GameSound.cardDeal));
      if (targetIdx == 0) {
        _emit(const SoundEvent(GameSound.cardFlip));
      }
      _emit(CardDrawnEvent(
        playerIndex: targetIdx,
        card: card,
        revealToHuman: targetIdx == 0,
      ));
      _notify();

      await _delay(_timing.charityStep);
      if (!_isValidSession(token)) return;

      if (turn.giveCards == 0 || giver.hand.isEmpty) {
        lockedTargetPlayerBadge = null;
        guidePrompt = null;
        turn.giveCard = false;
        turn.actionEnabled = false;
        turn.played = true;
        await _checkRoundEnd(token);
        return;
      }
    }
  }

  Future<void> _nextPlayerTurn(int token, {required bool advance}) async {
    while (_isValidSession(token)) {
      if (advance) {
        turn.currentPlayer = TurnOrderResolver.findNextPlayer(
          currentPlayer: turn.currentPlayer,
          playerCount: players.length,
          isReversed: turn.reverse,
        );
        turn.lastCardType = null;
      }
      advance = true;

      if (turn.frozenColor && turn.currentPlayer == turn.frozenResetPlayer) {
        turn.frozenColor = false;
        if (match.color != null) {
          match.lastColor = match.color;
          _emit(ColorChangedEvent(color: match.color!, isFrozen: false));
        }
      }

      if (!players[turn.currentPlayer].active) {
        continue;
      }
      if (turn.skip) {
        turn.skip = false;
        continue;
      }
      if (turn.reverseTurn) {
        turn.reverseCount--;
        turn.reverse = !turn.reverse;
        turn.reverseTurn = false;
        _emit(DirectionChangedEvent(isReversed: turn.reverse));
        _emit(SoundEvent(
          turn.reverse ? GameSound.directionReverse : GameSound.direction,
        ));
        continue;
      }
      if (turn.reverseCount > 0) {
        turn.reverseCount--;
        continue;
      }

      await _displayPlayerTurn(token);
      return;
    }
  }

  Future<void> _displayPlayerTurn(
    int token, {
    bool skipInitialDelay = false,
  }) async {
    if (!_isValidSession(token)) return;
    match.active = true;
    turn.beginTurnReset();

    if (turn.queue.isNotEmpty) {
      final queued = turn.queue.removeAt(0);
      if (queued.reverseTurn) turn.reverseTurn = true;
      if (queued.reverseCount > 0) turn.reverseCount = queued.reverseCount;
      if (queued.targetDrawCards > 0) {
        turn.targetDrawCards = queued.targetDrawCards;
      }
      if (queued.targetDrawCard) turn.targetDrawCard = true;
      if (queued.played) turn.played = true;
      if (queued.continuePlay) turn.continuePlay = true;

      if (queued.action == CardType.draw2) {
        turn.targetPlayer = turn.currentPlayer;
      } else if (queued.action == CardType.skip) {
        _setSkipBadge(forNextPlayer: false);
      }

      turn.highlight = true;
      _emit(const SoundEvent(GameSound.alert));
      _notify();
      await _showCardActionBanner(token, queued.action);
      return;
    }

    if (turn.drawCards > 0) {
      turn.highlight = false;
      turn.played = true;
    }

    if (turn.highlight) {
      _emit(const SoundEvent(GameSound.alert));
    }

    if (!turn.played && turn.currentPlayer == 0) {
      if (skipInitialDelay || _timing.playerReadyDelay == Duration.zero) {
        turn.actionEnabled = true;
      } else {
        unawaited(_enableHumanActionAfterDelay(token));
      }
    }

    await _loopCardAction(token);
  }

  Future<void> _enableHumanActionAfterDelay(int token) async {
    await _delay(_timing.playerReadyDelay);
    if (!_isValidSession(token)) return;
    if (turn.currentPlayer == 0 &&
        !turn.played &&
        phase == GamePhase.turnWaiting) {
      turn.actionEnabled = true;
      _notify();
    }
  }

  Future<void> _loopCardAction(int token) async {
    while (_isValidSession(token)) {
      if (turn.penaltyCards > 0) {
        await _drawPlayerCard(token, isForcedDraw: true);
        continue;
      }
      if (turn.drawCards > 0 && !turn.penalty) {
        turn.drawCardsCount++;
        await _drawPlayerCard(token, isForcedDraw: true);
        continue;
      }

      if (turn.drawCardsCount == turn.drawCardsTotal &&
          turn.drawCardsTotal != 0) {
        if (turn.continuePlay) {
          turn.actionEnabled = true;
          turn.continuePlay = false;
        } else {
          turn.loseTurn = true;
        }
      }

      if (turn.played) {
        await _checkRoundEnd(token);
        return;
      }

      final currentPlayer = players[turn.currentPlayer];
      final playable = MatchEvaluator.playableCards(currentPlayer.hand, match);

      if (turn.currentPlayer == 0) {
        if (turn.loseTurn) {
          turn.drawCardEnabled = false;
          await _checkRoundEnd(token);
          return;
        }
        if (playable.isNotEmpty) {
          turn.drawCardEnabled = false;
          phase = GamePhase.turnWaiting;
          _notify();
          return;
        }
        if (turn.drawCount >= 1) {
          turn.drawCardEnabled = false;
          match.active = false;
          _updateEmptyDeckPassStreak();
          await _checkRoundEnd(token);
          return;
        }
        turn.drawCardEnabled = true;
        phase = GamePhase.turnWaiting;
        _notify();
        return;
      } else {
        // CPU turn.
        if (turn.loseTurn) {
          await _checkRoundEnd(token);
          return;
        }
        phase = GamePhase.turnWaiting;
        _notify();
        final delay =
            turn.drawCount > 0 ? _timing.aiPostDrawPlay : _timing.aiThink;
        if (playable.isNotEmpty) {
          await _delay(delay);
          if (!_isValidSession(token)) return;
          final activeCount = activePlayerCount;
          final summaries = CpuAi.buildOpponentSummaries(
            currentPlayer: turn.currentPlayer,
            players: players,
            isReversed: turn.reverse,
          );
          final chosen = _cpuAi.pickCard(
            playable,
            hand: currentPlayer.hand,
            match: match,
            opponents: summaries,
            activePlayerCount: activeCount,
            isFrozenColor: turn.frozenColor,
            intelligence: _config.intelligenceForSeat(turn.currentPlayer),
          );
          await _discardPlayerCard(token, turn.currentPlayer, chosen,
              flipReveal: true);
          return;
        }
        if (turn.drawCount >= 1) {
          _updateEmptyDeckPassStreak();
          await _checkRoundEnd(token);
          return;
        }
        await _delay(delay);
        if (!_isValidSession(token)) return;
        turn.drawCount++;
        await _drawPlayerCard(token, isForcedDraw: false);
      }
    }
  }

  Future<void> _drawPlayerCard(
    int token, {
    required bool isForcedDraw,
  }) async {
    if (!_isValidSession(token)) return;
    phase = GamePhase.animating;
    turn.animating = true;
    players[turn.currentPlayer].unoCalled = false;

    if (isForcedDraw) {
      if (turn.penalty) {
        if (turn.penaltyCards > 0) turn.penaltyCards--;
      } else {
        if (turn.drawCards > 0) turn.drawCards--;
      }
    }

    final drawn = _deckManager.takeNextDrawCard(
      onReshuffled: () => _emit(const SoundEvent(GameSound.cardShuffle)),
    );
    if (drawn != null) {
      turn.emptyDeckPassStreak = 0;
      players[turn.currentPlayer].hand.add(drawn);
      _emit(const SoundEvent(GameSound.cardDeal));
      if (turn.currentPlayer == 0) {
        _emit(const SoundEvent(GameSound.cardFlip));
      }
      _emit(CardDrawnEvent(
        playerIndex: turn.currentPlayer,
        card: drawn,
        revealToHuman: turn.currentPlayer == 0,
      ));
    }
    _notify();

    await _delay(_timing.cardDeal);
    if (!_isValidSession(token)) return;
    turn.animating = false;
  }

  void _updateEmptyDeckPassStreak() {
    if (_deckManager.drawPile.isEmpty && _deckManager.discardPile.length <= 1) {
      turn.emptyDeckPassStreak++;
    } else {
      turn.emptyDeckPassStreak = 0;
    }
  }

  void _setSkipBadge({required bool forNextPlayer}) {
    if (forNextPlayer && match.count != 0) {
      skippedPlayerBadge = TurnOrderResolver.findNextActivePlayer(
        currentPlayer: turn.currentPlayer,
        players: players,
        isReversed: turn.reverse,
      );
    } else {
      skippedPlayerBadge = turn.currentPlayer;
    }
    _emit(PlayerSkippedEvent(playerIndex: skippedPlayerBadge!));
  }

  bool _isValidSession(int token) => !_disposed && token == _sessionToken;

  void _schedulePendingDelay(_PendingDelay wait) {
    if (!_isValidSession(wait.token) ||
        wait.externalCancel?.isCompleted == true) {
      wait.timer?.cancel();
      wait.timer = null;
      wait.stopwatch.stop();
      _pendingDelays.remove(wait);
      if (!wait.completer.isCompleted) {
        wait.completer.complete();
      }
      return;
    }
    if (_paused) return;
    if (wait.remaining <= Duration.zero) {
      _pendingDelays.remove(wait);
      if (!wait.completer.isCompleted) {
        wait.completer.complete();
      }
      return;
    }
    wait.stopwatch
      ..reset()
      ..start();
    wait.timer = Timer(wait.remaining, () {
      wait.stopwatch.stop();
      wait.timer = null;
      _pendingDelays.remove(wait);
      if (!wait.completer.isCompleted) {
        wait.completer.complete();
      }
    });
  }

  Future<void> _waitCancellableDuration(
    Duration duration,
    int token,
    Completer<void> completer,
  ) async {
    if (duration <= Duration.zero) {
      await Future<void>.delayed(Duration.zero);
      return;
    }
    final wait = _PendingDelay(
      remaining: duration,
      token: token,
      externalCancel: completer,
    );
    _pendingDelays.add(wait);
    _schedulePendingDelay(wait);
    await wait.completer.future;
  }

  Future<void> _delay(Duration duration) async {
    if (duration == Duration.zero && !_paused) {
      await Future<void>.delayed(Duration.zero);
      return;
    }
    final wait = _PendingDelay(
      remaining: duration,
      token: _sessionToken,
    );
    _pendingDelays.add(wait);
    _schedulePendingDelay(wait);
    await wait.completer.future;
  }

  void _emit(GameEvent event) => _onEvent?.call(event);

  void _notify() {
    if (_disposed) return;
    _onStateChanged?.call();
    notifyListeners();
  }
}

class _PendingDelay {
  _PendingDelay({
    required this.remaining,
    required this.token,
    this.externalCancel,
  });

  Duration remaining;
  final int token;
  final Completer<void>? externalCancel;
  final Stopwatch stopwatch = Stopwatch();
  final Completer<void> completer = Completer<void>();
  Timer? timer;
}
