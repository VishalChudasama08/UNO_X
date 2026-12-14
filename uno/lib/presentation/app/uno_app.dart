import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../audio/audio_service.dart';
import '../../core/configuration/game_config.dart';
import '../../core/constants/game_constants.dart';
import '../../core/theme/uno_theme.dart';
import '../../engine/events/game_event.dart';
import '../../engine/game_controller.dart';
import '../../settings/match_state_store.dart';
import '../../settings/settings_store.dart';
import '../overlays/exit_dialog.dart';
import '../screens/game_screen.dart';
import '../screens/main_menu_screen.dart';
import '../screens/options_screen.dart';
import '../screens/result_screen.dart';
import '../widgets/uno_stage.dart';

/// Root UNO application coordinating screens, GameController, AudioService, persistence, and Back navigation.
class UnoApp extends StatefulWidget {
  const UnoApp({
    super.key,
    this.enableAudio = true,
    this.matchStateStore,
  });

  final bool enableAudio;
  final MatchStateStore? matchStateStore;

  @override
  State<UnoApp> createState() => _UnoAppState();
}

class _UnoAppState extends State<UnoApp> with WidgetsBindingObserver {
  late final SettingsStore _settingsStore;
  late final MatchStateStore _matchStateStore;
  late final AudioService _audioService;
  late final GameController _gameController;
  final GlobalKey<OptionsScreenState> _optionsKey =
      GlobalKey<OptionsScreenState>();

  AppScreen _screen = AppScreen.main;
  GameConfig _config = const GameConfig();
  final ValueNotifier<StatusBannerEvent?> _statusBannerNotifier =
      ValueNotifier<StatusBannerEvent?>(null);
  Timer? _bannerClearTimer;
  Timer? _persistDebounceTimer;
  bool _showExitDialog = false;
  bool _showAppExitDialog = false;
  bool _hintsEnabled = true;
  bool _precached = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _settingsStore = SettingsStore();
    _matchStateStore = widget.matchStateStore ?? MatchStateStore();
    _audioService = AudioService(
      settingsStore: _settingsStore,
      enableAudio: widget.enableAudio,
    );
    _gameController = GameController(
      onStateChanged: _onGameStateChanged,
      onEvent: _onGameEvent,
    );
    unawaited(_initApp());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_precached) {
      _precached = true;
      for (final path in const [
        'assets/images/background_p.png',
        'assets/images/logo_p.png',
        'assets/images/item_options.png',
        'assets/cards/uno_card_back_side.png',
        'assets/cards/theme_shadow.png',
        'assets/cards/theme_highlight.png',
      ]) {
        unawaited(precacheImage(AssetImage(path), context));
      }
    }
  }

  Future<void> _initApp() async {
    await _audioService.init();
    if (mounted) {
      final savedCpu = _settingsStore.cpuIntelligences;
      final savedHints = _settingsStore.hintsEnabled;
      setState(() {
        _config = _config.copyWith(cpuIntelligences: savedCpu);
        _hintsEnabled = savedHints;
      });
    }
    await _restoreSavedMatchIfAny();
    await _audioService.startMusicLoop();
  }

  Future<void> _restoreSavedMatchIfAny() async {
    final snapshot = await _matchStateStore.loadMatchSnapshot();
    if (!mounted || snapshot == null || _screen != AppScreen.main) return;
    final restored = _gameController.restoreFromSnapshot(snapshot);
    if (restored) {
      setState(() {
        _config = _gameController.config;
        _showExitDialog = false;
        _showAppExitDialog = false;
        _screen = AppScreen.game;
      });
    } else {
      await _matchStateStore.clearMatchSnapshot();
    }
  }

  void _schedulePersistActiveMatch() {
    if (_screen != AppScreen.game || !_gameController.shouldPersistSnapshot) {
      return;
    }
    _persistDebounceTimer?.cancel();
    _persistDebounceTimer = Timer(const Duration(milliseconds: 60), () {
      if (mounted) {
        unawaited(_persistActiveMatch());
      }
    });
  }

  Future<void> _persistActiveMatch() async {
    _persistDebounceTimer?.cancel();
    _persistDebounceTimer = null;
    if (_screen != AppScreen.game) return;
    final snapshot = _gameController.exportSnapshot();
    if (snapshot != null) {
      await _matchStateStore.saveMatchSnapshot(snapshot);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      unawaited(_audioService.onAppPaused());
      if (_screen == AppScreen.game &&
          _gameController.phase != GamePhase.idle &&
          _gameController.phase != GamePhase.matchComplete) {
        _gameController.setPaused(true);
        unawaited(_persistActiveMatch());
      }
    } else if (state == AppLifecycleState.resumed) {
      unawaited(_audioService.onAppResumed());
      if (_screen == AppScreen.game && !_showExitDialog) {
        _gameController.setPaused(false);
      }
    }
  }

  void _onGameStateChanged() {
    if (!mounted) return;
    if (_screen == AppScreen.game &&
        _gameController.phase == GamePhase.matchComplete) {
      _persistDebounceTimer?.cancel();
      _persistDebounceTimer = null;
      unawaited(_matchStateStore.clearMatchSnapshot());
      _statusBannerNotifier.value = null;
      setState(() {
        _showExitDialog = false;
        _screen = AppScreen.result;
      });
      return;
    }
    if (_screen == AppScreen.game && _gameController.shouldPersistSnapshot) {
      _schedulePersistActiveMatch();
    }
  }

  void _onGameEvent(GameEvent event) {
    if (!mounted) return;
    switch (event) {
      case SoundEvent():
        unawaited(_audioService.playSfx(event.sound));
      case StatusBannerEvent():
        _bannerClearTimer?.cancel();
        _statusBannerNotifier.value = event;
        _bannerClearTimer = Timer(
          const Duration(milliseconds: GameConstants.statusLockMs),
          () {
            if (mounted) {
              _statusBannerNotifier.value = null;
            }
          },
        );
      default:
        break;
    }
  }

  void _goToScreen(AppScreen next) {
    _statusBannerNotifier.value = null;
    setState(() {
      _screen = next;
      _showExitDialog = false;
      _showAppExitDialog = false;
    });
  }

  void _startMatch() {
    if (_screen != AppScreen.options) return;
    _goToScreen(AppScreen.game);
    unawaited(_gameController.startMatch(_config));
  }

  void _onSettingsOpenChanged(bool open) {
    if (_screen == AppScreen.game && !_showExitDialog) {
      _gameController.setPaused(open);
    }
  }

  void _openGamePauseDialog() {
    if (_screen != AppScreen.game) return;
    _gameController.setPaused(true);
    unawaited(_persistActiveMatch());
    setState(() => _showExitDialog = true);
  }

  void _resumeFromPauseDialog() {
    _audioService.playSfx(GameSound.button);
    setState(() => _showExitDialog = false);
    _gameController.setPaused(false);
  }

  void _confirmExitToMenu() {
    _audioService.playSfx(GameSound.button);
    _bannerClearTimer?.cancel();
    _persistDebounceTimer?.cancel();
    _persistDebounceTimer = null;
    unawaited(_matchStateStore.clearMatchSnapshot());
    _gameController.stopMatch();
    _goToScreen(AppScreen.main);
  }

  void _toggleHints() {
    final next = !_hintsEnabled;
    _audioService.playSfx(GameSound.button);
    setState(() => _hintsEnabled = next);
    unawaited(_settingsStore.setHintsEnabled(next));
  }

  void _handleSystemBack() {
    switch (_screen) {
      case AppScreen.game:
        if (_showExitDialog) {
          _resumeFromPauseDialog();
        } else {
          _audioService.playSfx(GameSound.button);
          _openGamePauseDialog();
        }
      case AppScreen.options:
        final handledInner = _optionsKey.currentState?.handleBack() ?? false;
        if (!handledInner) {
          _audioService.playSfx(GameSound.button);
          _goToScreen(AppScreen.main);
        }
      case AppScreen.result:
        _audioService.playSfx(GameSound.button);
        unawaited(_matchStateStore.clearMatchSnapshot());
        _gameController.stopMatch();
        _goToScreen(AppScreen.main);
      case AppScreen.main:
        _audioService.playSfx(GameSound.button);
        setState(() => _showAppExitDialog = !_showAppExitDialog);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _bannerClearTimer?.cancel();
    _persistDebounceTimer?.cancel();
    _statusBannerNotifier.dispose();
    _gameController.dispose();
    _audioService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'UNO',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: UnoTheme.fontFamily,
        scaffoldBackgroundColor: UnoTheme.backdropBlue,
        useMaterial3: false,
      ),
      home: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) {
            _handleSystemBack();
          }
        },
        child: UnoStage(
          audioService: _audioService,
          inGame: _screen == AppScreen.game,
          showPopScrim: _showExitDialog ||
              _showAppExitDialog ||
              _screen == AppScreen.result,
          gameConfig: _config,
          hintsEnabled: _hintsEnabled,
          onToggleHints: _toggleHints,
          onExitPressed: _openGamePauseDialog,
          onSettingsOpenChanged: _onSettingsOpenChanged,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: GameConstants.pageFadeMs),
            switchInCurve: const Interval(0.45, 1.0, curve: Curves.easeOut),
            switchOutCurve: const Interval(0.0, 0.45, curve: Curves.easeIn),
            child: switch (_screen) {
              AppScreen.main => Stack(
                  key: const ValueKey('screen_main'),
                  fit: StackFit.expand,
                  children: [
                    MainMenuScreen(
                      onPlayPressed: () {
                        if (_screen != AppScreen.main) return;
                        _audioService.playSfx(GameSound.button);
                        _goToScreen(AppScreen.options);
                      },
                    ),
                    if (_showAppExitDialog)
                      ExitDialog(
                        title: 'EXIT UNO',
                        message: 'Are you sure you want\nto exit the app?',
                        onConfirm: () {
                          _audioService.playSfx(GameSound.button);
                          SystemNavigator.pop();
                        },
                        onCancel: () {
                          _audioService.playSfx(GameSound.button);
                          setState(() => _showAppExitDialog = false);
                        },
                      ),
                  ],
                ),
              AppScreen.options => OptionsScreen(
                  key: _optionsKey,
                  config: _config,
                  onConfigChanged: (c) {
                    setState(() => _config = c);
                    unawaited(
                      _settingsStore
                          .setCpuIntelligences(c.normalizedCpuIntelligences),
                    );
                  },
                  onButtonSound: () => _audioService.playSfx(GameSound.button),
                  onFlipSound: () => _audioService.playSfx(GameSound.cardFlip),
                  onStartGame: _startMatch,
                ),
              AppScreen.game => GameScreen(
                  key: const ValueKey('screen_game'),
                  controller: _gameController,
                  statusBannerListenable: _statusBannerNotifier,
                  showExitDialog: _showExitDialog,
                  hintsEnabled: _hintsEnabled,
                  onConfirmExit: _confirmExitToMenu,
                  onCancelExit: _resumeFromPauseDialog,
                ),
              AppScreen.result => ResultScreen(
                  key: const ValueKey('screen_result'),
                  players: _gameController.players,
                  winnerIndex: _gameController.lastRoundResult?.winnerIndex,
                  onContinuePressed: () {
                    if (_screen != AppScreen.result) return;
                    _audioService.playSfx(GameSound.button);
                    unawaited(_matchStateStore.clearMatchSnapshot());
                    _gameController.stopMatch();
                    _goToScreen(AppScreen.main);
                  },
                ),
            },
          ),
        ),
      ),
    );
  }
}
