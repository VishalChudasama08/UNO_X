import 'dart:async';

import 'package:flutter/material.dart';

import '../../audio/audio_service.dart';
import '../../core/configuration/game_config.dart';
import '../../core/constants/game_constants.dart';
import '../../core/theme/uno_theme.dart';
import '../../engine/events/game_event.dart';
import '../../engine/game_controller.dart';
import '../../settings/settings_store.dart';
import '../screens/game_screen.dart';
import '../screens/main_menu_screen.dart';
import '../screens/options_screen.dart';
import '../screens/result_screen.dart';
import '../widgets/uno_stage.dart';

/// Root UNO application coordinating screens, GameController, AudioService, and app lifecycle.
class UnoApp extends StatefulWidget {
  const UnoApp({
    super.key,
    this.enableAudio = true,
  });

  final bool enableAudio;

  @override
  State<UnoApp> createState() => _UnoAppState();
}

class _UnoAppState extends State<UnoApp> with WidgetsBindingObserver {
  late final SettingsStore _settingsStore;
  late final AudioService _audioService;
  late final GameController _gameController;

  AppScreen _screen = AppScreen.main;
  GameConfig _config = const GameConfig();
  StatusBannerEvent? _activeStatusBanner;
  Timer? _bannerClearTimer;
  bool _showExitDialog = false;
  bool _precached = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _settingsStore = SettingsStore();
    _audioService = AudioService(
      settingsStore: _settingsStore,
      enableAudio: widget.enableAudio,
    );
    _gameController = GameController(
      onStateChanged: _onGameStateChanged,
      onEvent: _onGameEvent,
    );
    unawaited(_initAudio());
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
        'assets/cards/theme_front.png',
        'assets/cards/theme_shadow.png',
        'assets/cards/theme_highlight.png',
      ]) {
        unawaited(precacheImage(AssetImage(path), context));
      }
    }
  }

  Future<void> _initAudio() async {
    await _audioService.init();
    await _audioService.startMusicLoop();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      unawaited(_audioService.onAppPaused());
    } else if (state == AppLifecycleState.resumed) {
      unawaited(_audioService.onAppResumed());
    }
  }

  void _onGameStateChanged() {
    if (!mounted) return;
    if (_screen == AppScreen.game &&
        _gameController.phase == GamePhase.matchComplete) {
      setState(() {
        _showExitDialog = false;
        _activeStatusBanner = null;
        _screen = AppScreen.result;
      });
      return;
    }
    setState(() {});
  }

  void _onGameEvent(GameEvent event) {
    if (!mounted) return;
    switch (event) {
      case SoundEvent():
        unawaited(_audioService.playSfx(event.sound));
      case StatusBannerEvent():
        _bannerClearTimer?.cancel();
        setState(() => _activeStatusBanner = event);
        _bannerClearTimer = Timer(
          const Duration(milliseconds: GameConstants.statusLockMs),
          () {
            if (mounted) {
              setState(() => _activeStatusBanner = null);
            }
          },
        );
      default:
        break;
    }
  }

  void _goToScreen(AppScreen next) {
    setState(() {
      _screen = next;
      _showExitDialog = false;
      _activeStatusBanner = null;
    });
  }

  void _startMatch() {
    if (_screen != AppScreen.options) return;
    _goToScreen(AppScreen.game);
    unawaited(_gameController.startMatch(_config));
  }

  void _confirmExitToMenu() {
    _audioService.playSfx(GameSound.button);
    _bannerClearTimer?.cancel();
    _gameController.stopMatch();
    _goToScreen(AppScreen.main);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _bannerClearTimer?.cancel();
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
      home: UnoStage(
        audioService: _audioService,
        inGame: _screen == AppScreen.game,
        showPopScrim: _showExitDialog || _screen == AppScreen.result,
        onExitPressed: () {
          setState(() => _showExitDialog = true);
        },
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: GameConstants.pageFadeMs),
          child: switch (_screen) {
            AppScreen.main => MainMenuScreen(
                key: const ValueKey('screen_main'),
                onPlayPressed: () {
                  if (_screen != AppScreen.main) return;
                  _audioService.playSfx(GameSound.button);
                  _goToScreen(AppScreen.options);
                },
              ),
            AppScreen.options => OptionsScreen(
                key: const ValueKey('screen_options'),
                config: _config,
                onConfigChanged: (c) => setState(() => _config = c),
                onButtonSound: () => _audioService.playSfx(GameSound.button),
                onFlipSound: () => _audioService.playSfx(GameSound.cardFlip),
                onStartGame: _startMatch,
              ),
            AppScreen.game => GameScreen(
                key: const ValueKey('screen_game'),
                controller: _gameController,
                activeStatusBanner: _activeStatusBanner,
                showExitDialog: _showExitDialog,
                onConfirmExit: _confirmExitToMenu,
                onCancelExit: () {
                  _audioService.playSfx(GameSound.button);
                  setState(() => _showExitDialog = false);
                },
              ),
            AppScreen.result => ResultScreen(
                key: const ValueKey('screen_result'),
                humanScore: _gameController.players.isNotEmpty
                    ? _gameController.players[0].score
                    : 0,
                onContinuePressed: () {
                  if (_screen != AppScreen.result) return;
                  _audioService.playSfx(GameSound.button);
                  _gameController.stopMatch();
                  _goToScreen(AppScreen.main);
                },
              ),
          },
        ),
      ),
    );
  }
}
