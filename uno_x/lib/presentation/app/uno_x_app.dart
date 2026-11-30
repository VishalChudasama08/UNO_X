import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../engine/uno_x_engine.dart';
import '../controllers/game_session_controller.dart';
import '../controllers/match_setup_config.dart';
import '../screens/game_setup_screen.dart';
import '../screens/gameplay_screen.dart';
import '../screens/how_to_play_screen.dart';
import '../screens/main_menu_screen.dart';
import '../screens/results_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/welcome_screen.dart';
import '../settings/feedback_service.dart';
import '../settings/settings_controller.dart';
import '../theme/uno_x_theme.dart';

/// Root Flutter application widget for UNO X.
///
/// Manages top-level navigation, persisted settings, orientation lock
/// (`landscapeLeft` + `landscapeRight`), and lifecycle-safe session creation.
class UnoXApp extends StatefulWidget {
  const UnoXApp({
    super.key,
    this.settingsController,
    this.feedbackService,
    this.delayResolver,
    this.engineRandomSource,
    this.assignmentRandomSource,
    this.cpuDecisionRandomSource,
  });

  final SettingsController? settingsController;
  final FeedbackService? feedbackService;
  final DelayResolver? delayResolver;
  final RandomSource? engineRandomSource;
  final RandomSource? assignmentRandomSource;
  final RandomSource? cpuDecisionRandomSource;

  @override
  State<UnoXApp> createState() => _UnoXAppState();
}

class _UnoXAppState extends State<UnoXApp> with WidgetsBindingObserver {
  final GlobalKey<NavigatorState> _navKey = GlobalKey<NavigatorState>();
  late final SettingsController _settingsController;
  late final FeedbackService _feedbackService;
  late final bool _ownsSettingsController;

  MatchSetupConfig _lastSetupConfig = MatchSetupConfig();
  GameSessionController? _activeSession;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ownsSettingsController = widget.settingsController == null;
    _settingsController = widget.settingsController ?? SettingsController();
    _feedbackService = widget.feedbackService ?? PlatformFeedbackService();

    _settingsController.addListener(_syncSettingsToFeedback);
    if (!_settingsController.isLoaded) {
      _settingsController.initialize();
    } else {
      _syncSettingsToFeedback();
    }

    SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.portraitUp,
    ]);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      _feedbackService.onPauseLifecycle();
    } else if (state == AppLifecycleState.resumed) {
      _feedbackService.onResumeLifecycle();
      SystemChrome.setPreferredOrientations(const [
        DeviceOrientation.portraitUp,
      ]);
    }
  }

  void _syncSettingsToFeedback() {
    _feedbackService.syncSettings(_settingsController.settings);
  }

  void _disposeActiveSession() {
    _activeSession?.dispose();
    _activeSession = null;
  }

  PageRoute<T> _route<T>(Widget child) {
    if (_settingsController.settings.isReducedMotion) {
      return PageRouteBuilder<T>(
        pageBuilder: (context, animation, secondaryAnimation) => child,
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
      );
    }
    return MaterialPageRoute<T>(builder: (_) => child);
  }

  void _openMainMenu({bool replace = false}) {
    _disposeActiveSession();
    final route = _route<void>(
      MainMenuScreen(
        tableTheme: _settingsController.settings.tableTheme,
        onPlay: () => _openGameSetup(preselected: _lastSetupConfig),
        onHowToPlay: _openHowToPlay,
        onSettings: _openSettings,
      ),
    );

    if (replace) {
      _navKey.currentState?.pushReplacement(route);
    } else {
      _navKey.currentState?.pushAndRemoveUntil(route, (r) => false);
    }
  }

  void _openHowToPlay() {
    _navKey.currentState?.push(
      _route<void>(
        HowToPlayScreen(tableTheme: _settingsController.settings.tableTheme),
      ),
    );
  }

  void _openSettings() {
    _navKey.currentState?.push(
      _route<void>(SettingsScreen(controller: _settingsController)),
    );
  }

  void _openGameSetup({required MatchSetupConfig preselected}) {
    _navKey.currentState?.push(
      _route<void>(
        GameSetupScreen(
          tableTheme: _settingsController.settings.tableTheme,
          initialConfig: preselected,
          onStartMatch: _startMatchFromSetup,
        ),
      ),
    );
  }

  void _startMatchFromSetup(MatchSetupConfig config) {
    _lastSetupConfig = config;
    _disposeActiveSession();

    final session = GameSessionController(
      setupConfig: config,
      feedbackService: _feedbackService,
      settings: _settingsController.settings,
      engineRandomSource: widget.engineRandomSource,
      assignmentRandomSource: widget.assignmentRandomSource,
      cpuDecisionRandomSource: widget.cpuDecisionRandomSource,
      delayResolver: widget.delayResolver,
    );
    _activeSession = session;

    _navKey.currentState?.pushAndRemoveUntil(
      _route<void>(
        GameplayScreen(
          sessionController: session,
          settingsController: _settingsController,
          onMatchCompleted: (players, order) =>
              _openResults(players: players, finishedOrder: order),
          onExitToMainMenu: () => _openMainMenu(),
        ),
      ),
      (r) => false,
    );
  }

  void _openResults({
    required List<PlayerSummary> players,
    required List<String> finishedOrder,
  }) {
    final mode = _activeSession?.gameMode ?? _lastSetupConfig.mode;
    final scores = Map<String, int>.from(
      _activeSession?.cumulativeScores ?? const {},
    );
    final goal = _activeSession?.classicGoalPoints;
    _disposeActiveSession();
    _navKey.currentState?.pushAndRemoveUntil(
      _route<void>(
        ResultsScreen(
          tableTheme: _settingsController.settings.tableTheme,
          players: players,
          finishedOrder: finishedOrder,
          gameMode: mode,
          cumulativeScores: scores,
          classicGoalPoints: goal,
          onPlayAgain: () {
            // Return to setup with previous settings preselected so the user
            // starts a fresh game/shuffle/randomization cleanly.
            _openMainMenu();
            _openGameSetup(preselected: _lastSetupConfig);
          },
          onMainMenu: () => _openMainMenu(),
        ),
      ),
      (r) => false,
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _disposeActiveSession();
    _settingsController.removeListener(_syncSettingsToFeedback);
    if (_ownsSettingsController) {
      _settingsController.dispose();
    }
    if (widget.feedbackService == null) {
      _feedbackService.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _settingsController,
      builder: (context, _) {
        final settings = _settingsController.settings;
        return MaterialApp(
          title: 'UNO X',
          debugShowCheckedModeBanner: false,
          navigatorKey: _navKey,
          theme: UnoXTheme.materialTheme(settings.tableTheme),
          home: WelcomeScreen(
            tableTheme: settings.tableTheme,
            animationsEnabled: settings.animationsEnabled,
            onPlayPressed: () {
              _feedbackService.onUserGesture();
              _feedbackService.playButtonClick();
              _openMainMenu(replace: true);
            },
          ),
        );
      },
    );
  }
}
