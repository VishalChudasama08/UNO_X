import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

import '../engine/events/game_event.dart';
import '../settings/settings_store.dart';

/// Platform player abstraction so tests can supply a fake or recording backend.
abstract class AudioPlayerHandle {
  PlayerState get state;
  Stream<void> get onPlayerComplete;

  Future<void> setAudioContext(AudioContext ctx);
  Future<void> setReleaseMode(ReleaseMode mode);
  Future<void> setPlayerMode(PlayerMode mode);
  Future<void> setVolume(double volume);
  Future<void> playAsset(
    String assetPath, {
    double? volume,
    AudioContext? ctx,
  });
  Future<void> pause();
  Future<void> resume();
  Future<void> stop();
  Future<void> release();
  Future<void> dispose();
}

/// Audio backend factory creating dedicated music and pooled SFX players.
abstract class AudioBackend {
  Future<void> setGlobalAudioContext(AudioContext ctx);
  AudioPlayerHandle createMusicPlayer({required AudioContext audioContext});
  AudioPlayerHandle createSfxPlayer({
    required PlayerMode mode,
    required ReleaseMode releaseMode,
    required AudioContext audioContext,
  });
  Future<void> preloadAssets(Iterable<String> assetPaths);
}

class AudioPlayersPlayerHandle implements AudioPlayerHandle {
  AudioPlayersPlayerHandle({
    AudioPlayer? player,
    PlayerMode initialMode = PlayerMode.mediaPlayer,
  })  : _player = player ?? AudioPlayer(),
        _mode = initialMode;

  final AudioPlayer _player;
  final PlayerMode _mode;
  bool _needsLowLatencyRelease = false;

  @override
  PlayerState get state => _player.state;

  @override
  Stream<void> get onPlayerComplete => _player.onPlayerComplete;

  @override
  Future<void> setAudioContext(AudioContext ctx) =>
      _player.setAudioContext(ctx);

  @override
  Future<void> setReleaseMode(ReleaseMode mode) =>
      _player.setReleaseMode(mode);

  @override
  Future<void> setPlayerMode(PlayerMode mode) => _player.setPlayerMode(mode);

  @override
  Future<void> setVolume(double volume) => _player.setVolume(volume);

  @override
  Future<void> playAsset(
    String assetPath, {
    double? volume,
    AudioContext? ctx,
  }) async {
    // Work around audioplayers_android SoundPoolPlayer keeping stale streamId
    // and urlToPlayers entries across source changes when not explicitly released.
    if (_mode == PlayerMode.lowLatency && _needsLowLatencyRelease) {
      _needsLowLatencyRelease = false;
      await _player.release();
    }
    _needsLowLatencyRelease = _mode == PlayerMode.lowLatency;
    await _player.play(
      AssetSource(assetPath),
      volume: volume,
      ctx: ctx,
    );
  }

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> resume() => _player.resume();

  @override
  Future<void> stop() async {
    if (_mode == PlayerMode.lowLatency) {
      _needsLowLatencyRelease = false;
    }
    await _player.stop();
  }

  @override
  Future<void> release() async {
    _needsLowLatencyRelease = false;
    await _player.release();
  }

  @override
  Future<void> dispose() => _player.dispose();
}

/// Real `audioplayers` backend with Android non-exclusive focus support.
class AudioPlayersBackend implements AudioBackend {
  @override
  Future<void> setGlobalAudioContext(AudioContext ctx) {
    return AudioPlayer.global.setAudioContext(ctx);
  }

  @override
  AudioPlayerHandle createMusicPlayer({required AudioContext audioContext}) {
    final player = AudioPlayer();
    return AudioPlayersPlayerHandle(
      player: player,
      initialMode: PlayerMode.mediaPlayer,
    );
  }

  @override
  AudioPlayerHandle createSfxPlayer({
    required PlayerMode mode,
    required ReleaseMode releaseMode,
    required AudioContext audioContext,
  }) {
    final player = AudioPlayer();
    return AudioPlayersPlayerHandle(
      player: player,
      initialMode: mode,
    );
  }

  @override
  Future<void> preloadAssets(Iterable<String> assetPaths) async {
    await AudioCache.instance.loadAll(assetPaths.toList(growable: false));
  }
}

class _NoOpAudioPlayerHandle implements AudioPlayerHandle {
  final StreamController<void> _completeController =
      StreamController<void>.broadcast();
  PlayerState _state = PlayerState.stopped;

  @override
  PlayerState get state => _state;

  @override
  Stream<void> get onPlayerComplete => _completeController.stream;

  @override
  Future<void> setAudioContext(AudioContext ctx) async {}

  @override
  Future<void> setReleaseMode(ReleaseMode mode) async {}

  @override
  Future<void> setPlayerMode(PlayerMode mode) async {}

  @override
  Future<void> setVolume(double volume) async {}

  @override
  Future<void> playAsset(
    String assetPath, {
    double? volume,
    AudioContext? ctx,
  }) async {
    _state = PlayerState.playing;
  }

  @override
  Future<void> pause() async {
    _state = PlayerState.paused;
  }

  @override
  Future<void> resume() async {
    _state = PlayerState.playing;
  }

  @override
  Future<void> stop() async {
    _state = PlayerState.stopped;
  }

  @override
  Future<void> release() async {
    _state = PlayerState.stopped;
  }

  @override
  Future<void> dispose() async {
    _state = PlayerState.disposed;
    await _completeController.close();
  }
}

/// Zero-overhead no-op backend used in unit and widget tests (`enableAudio: false`).
class NoOpAudioBackend implements AudioBackend {
  @override
  Future<void> setGlobalAudioContext(AudioContext ctx) async {}

  @override
  AudioPlayerHandle createMusicPlayer({required AudioContext audioContext}) =>
      _NoOpAudioPlayerHandle();

  @override
  AudioPlayerHandle createSfxPlayer({
    required PlayerMode mode,
    required ReleaseMode releaseMode,
    required AudioContext audioContext,
  }) =>
      _NoOpAudioPlayerHandle();

  @override
  Future<void> preloadAssets(Iterable<String> assetPaths) async {}
}

class _SfxSlot {
  _SfxSlot({
    required this.player,
    required this.mode,
    required this.releaseMode,
  });

  final AudioPlayerHandle player;
  final PlayerMode mode;
  final ReleaseMode releaseMode;
  StreamSubscription<void>? completeSubscription;
  bool configured = false;
  bool inFlight = false;
  double lastVolume = -1.0;
  String? lastAssetPath;
  int busyUntilMs = 0;
  int playOrder = 0;
  int generation = 0;
}

/// Offline audio service mapping all 21 `uno_vertical/assets/sounds/*.mp3` assets.
///
/// Uses one dedicated looping music player (`AndroidAudioFocus.gain`) isolated from
/// a fixed SFX pool (`AndroidAudioFocus.none` / `mixWithOthers`) so overlapping
/// SFX never cut each other off or steal audio focus from background music.
class AudioService extends ChangeNotifier {
  AudioService({
    required SettingsStore settingsStore,
    bool enableAudio = true,
    AudioBackend? backend,
    int sfxPoolSize = defaultSfxPoolSize,
    bool Function()? canPlayMusic,
  })  : _settings = settingsStore,
        _enableAudio = enableAudio,
        _backend = backend ??
            (enableAudio ? AudioPlayersBackend() : NoOpAudioBackend()),
        _sfxPoolSize = sfxPoolSize.clamp(1, 16),
        _canPlayMusicGuard = canPlayMusic {
    _clock.start();
  }

  static const int defaultSfxPoolSize = 8;
  static const int _preferredLowLatencySlots = 6;

  /// Non-exclusive global context so default players do not steal focus.
  static final AudioContext globalAudioContext = AudioContext(
    android: const AudioContextAndroid(
      isSpeakerphoneOn: false,
      audioMode: AndroidAudioMode.normal,
      stayAwake: false,
      contentType: AndroidContentType.sonification,
      usageType: AndroidUsageType.game,
      audioFocus: AndroidAudioFocus.none,
    ),
    iOS: AudioContextIOS(
      category: AVAudioSessionCategory.playback,
      options: const {AVAudioSessionOptions.mixWithOthers},
    ),
  );

  /// Dedicated music context keeping proper focus negotiation with external apps.
  static final AudioContext musicAudioContext = AudioContext(
    android: const AudioContextAndroid(
      isSpeakerphoneOn: false,
      audioMode: AndroidAudioMode.normal,
      stayAwake: false,
      contentType: AndroidContentType.music,
      usageType: AndroidUsageType.game,
      audioFocus: AndroidAudioFocus.gain,
    ),
    iOS: AudioContextIOS(
      category: AVAudioSessionCategory.playback,
      options: const {AVAudioSessionOptions.mixWithOthers},
    ),
  );

  /// Non-exclusive SFX context so rapid sound effects mix over BGM seamlessly.
  static final AudioContext sfxAudioContext = AudioContext(
    android: const AudioContextAndroid(
      isSpeakerphoneOn: false,
      audioMode: AndroidAudioMode.normal,
      stayAwake: false,
      contentType: AndroidContentType.sonification,
      usageType: AndroidUsageType.game,
      audioFocus: AndroidAudioFocus.none,
    ),
    iOS: AudioContextIOS(
      category: AVAudioSessionCategory.playback,
      options: const {AVAudioSessionOptions.mixWithOthers},
    ),
  );

  final SettingsStore _settings;
  final bool _enableAudio;
  final AudioBackend _backend;
  final int _sfxPoolSize;
  final bool Function()? _canPlayMusicGuard;
  final Stopwatch _clock = Stopwatch();

  AudioPlayerHandle? _musicPlayer;
  bool _musicConfigured = false;
  bool _musicStarted = false;
  bool _musicStartInFlight = false;
  double _lastMusicVolumeSet = -1.0;

  final List<_SfxSlot> _sfxPool = <_SfxSlot>[];
  int _playOrderSeq = 0;

  bool _initialized = false;
  bool _disposed = false;
  bool _appPaused = false;
  bool _preloadStarted = false;

  bool _sfxEnabled = true;
  bool _musicEnabled = true;
  double _sfxVolume = 1.0;
  double _musicVolume = 1.0;

  bool get sfxEnabled => _sfxEnabled;
  bool get musicEnabled => _musicEnabled;
  double get sfxVolume => _sfxVolume;
  double get musicVolume => _musicVolume;
  bool get isAppPaused => _appPaused;
  bool get isDisposed => _disposed;
  int get sfxPoolLength => _sfxPool.length;

  static const Map<GameSound, String> assetPaths = {
    GameSound.musicGame: 'audio/music_game.mp3',
    GameSound.button: 'audio/sound_click.mp3',
    GameSound.cardDeal: 'audio/sound_card_deal.mp3',
    GameSound.cardFlip: 'audio/sound_card_flip.mp3',
    GameSound.cardDraw: 'audio/sound_card_draw.mp3',
    GameSound.cardShuffle: 'audio/sound_card_shuffle.mp3',
    GameSound.point: 'audio/sound_point.mp3',
    GameSound.round: 'audio/sound_round.mp3',
    GameSound.winner: 'audio/sound_winner.mp3',
    GameSound.result: 'audio/sound_result.mp3',
    GameSound.warning: 'audio/sound_warning.mp3',
    GameSound.alert: 'audio/sound_alert.mp3',
    GameSound.action: 'audio/sound_action.mp3',
    GameSound.color: 'audio/sound_color.mp3',
    GameSound.colorPick: 'audio/sound_color_pick.mp3',
    GameSound.call: 'audio/sound_call.mp3',
    GameSound.target: 'audio/sound_target.mp3',
    GameSound.freeze: 'audio/sound_freeze.mp3',
    GameSound.eliminated: 'audio/sound_eliminated.mp3',
    GameSound.direction: 'audio/sound_direction.mp3',
    GameSound.directionReverse: 'audio/sound_direction_reverse.mp3',
  };

  /// Measured clip playback windows (ms) so fixed-size SoundPool slots know when
  /// they are still busy without polling timers.
  static const Map<GameSound, int> _sfxDurationMs = {
    GameSound.button: 250,
    GameSound.cardDeal: 260,
    GameSound.cardFlip: 760,
    GameSound.cardDraw: 380,
    GameSound.cardShuffle: 950,
    GameSound.color: 620,
    GameSound.colorPick: 280,
    GameSound.direction: 720,
    GameSound.directionReverse: 480,
    GameSound.target: 450,
    GameSound.alert: 820,
    GameSound.eliminated: 900,
    GameSound.call: 1080,
    GameSound.freeze: 1150,
    GameSound.warning: 1500,
    GameSound.point: 1550,
    GameSound.action: 2050,
    GameSound.winner: 3300,
    GameSound.round: 3500,
    GameSound.result: 5500,
  };

  /// Longer fanfares exceed Android SoundPool's crisp one-shot sweet spot and
  /// benefit from MediaPlayer's native completion callbacks.
  static bool _usesMediaPlayer(GameSound sound) {
    return switch (sound) {
      GameSound.action ||
      GameSound.point ||
      GameSound.round ||
      GameSound.winner ||
      GameSound.result =>
        true,
      _ => false,
    };
  }

  Future<void> init() async {
    if (_initialized || _disposed) return;
    _initialized = true;
    await _settings.init();
    _sfxEnabled = _settings.sfxEnabled;
    _musicEnabled = _settings.musicEnabled;
    _sfxVolume = _settings.sfxVolume;
    _musicVolume = _settings.musicVolume;
    if (_enableAudio) {
      try {
        await _backend.setGlobalAudioContext(globalAudioContext);
      } catch (_) {
        // Safe fallback if audio plugin is unavailable.
      }
      if (_sfxEnabled) {
        _scheduleSfxPreload();
      }
    }
    notifyListeners();
  }

  void _scheduleSfxPreload() {
    if (_preloadStarted || !_enableAudio || _disposed) return;
    _preloadStarted = true;
    final sfxPaths = assetPaths.entries
        .where((e) => e.key != GameSound.musicGame)
        .map((e) => e.value);
    unawaited(_safePreload(sfxPaths));
  }

  Future<void> _safePreload(Iterable<String> paths) async {
    try {
      await _backend.preloadAssets(paths);
    } catch (_) {
      // Non-fatal: AudioCache extracts lazily on first play if preload skips.
    }
  }

  AudioPlayerHandle _ensureMusicPlayer() {
    return _musicPlayer ??= _backend.createMusicPlayer(
      audioContext: musicAudioContext,
    );
  }

  Future<void> _configureMusicPlayer(AudioPlayerHandle player) async {
    if (_musicConfigured) return;
    _musicConfigured = true;
    await player.setPlayerMode(PlayerMode.mediaPlayer);
    await player.setReleaseMode(ReleaseMode.loop);
    await player.setAudioContext(musicAudioContext);
  }

  int _lowLatencyCount() =>
      _sfxPool.where((s) => s.mode == PlayerMode.lowLatency).length;

  int _mediaPlayerCount() =>
      _sfxPool.where((s) => s.mode == PlayerMode.mediaPlayer).length;

  bool _isSlotBusy(_SfxSlot slot, int nowMs) {
    if (slot.inFlight) return true;
    final state = slot.player.state;
    if (state == PlayerState.completed || state == PlayerState.stopped) {
      return false;
    }
    if (slot.mode == PlayerMode.mediaPlayer && state == PlayerState.playing) {
      return true;
    }
    return slot.busyUntilMs > nowMs;
  }

  _SfxSlot _createSfxSlot(PlayerMode mode) {
    final releaseMode =
        mode == PlayerMode.lowLatency ? ReleaseMode.release : ReleaseMode.stop;
    final player = _backend.createSfxPlayer(
      mode: mode,
      releaseMode: releaseMode,
      audioContext: sfxAudioContext,
    );
    final slot = _SfxSlot(
      player: player,
      mode: mode,
      releaseMode: releaseMode,
    );
    slot.completeSubscription = player.onPlayerComplete.listen((_) {
      slot.inFlight = false;
      slot.busyUntilMs = 0;
    });
    _sfxPool.add(slot);
    return slot;
  }

  (_SfxSlot slot, bool evictedBusy) _acquireSfxSlot(
    GameSound sound,
    String assetPath,
    int nowMs,
  ) {
    final preferredMode = _usesMediaPlayer(sound)
        ? PlayerMode.mediaPlayer
        : PlayerMode.lowLatency;

    // 1. Reuse an idle slot of the preferred mode (same asset first).
    _SfxSlot? fallbackIdlePreferred;
    for (final slot in _sfxPool) {
      if (slot.mode != preferredMode || _isSlotBusy(slot, nowMs)) continue;
      if (slot.lastAssetPath == assetPath) return (slot, false);
      fallbackIdlePreferred ??= slot;
    }
    if (fallbackIdlePreferred != null) return (fallbackIdlePreferred, false);

    // 2. Grow pool lazily within preferred mode budgets before stealing.
    if (_sfxPool.length < _sfxPoolSize) {
      final canGrowPreferred = preferredMode == PlayerMode.lowLatency
          ? _lowLatencyCount() < _preferredLowLatencySlots ||
              _sfxPoolSize <= _preferredLowLatencySlots
          : _mediaPlayerCount() <
              (_sfxPoolSize - _preferredLowLatencySlots).clamp(1, _sfxPoolSize);
      if (canGrowPreferred) {
        return (_createSfxSlot(preferredMode), false);
      }
    }

    // 3. Use an idle slot of the alternate mode before creating overflow slots.
    for (final slot in _sfxPool) {
      if (!_isSlotBusy(slot, nowMs)) {
        return (slot, false);
      }
    }

    // 4. Grow remaining capacity up to `_sfxPoolSize` so concurrent SFX never clip.
    if (_sfxPool.length < _sfxPoolSize) {
      return (_createSfxSlot(preferredMode), false);
    }

    // 5. Pool exhausted: evict the single oldest active SFX slot, never music.
    _SfxSlot? oldestPreferred;
    _SfxSlot? oldestAny;
    for (final slot in _sfxPool) {
      if (oldestAny == null || slot.playOrder < oldestAny.playOrder) {
        oldestAny = slot;
      }
      if (slot.mode == preferredMode &&
          (oldestPreferred == null ||
              slot.playOrder < oldestPreferred.playOrder)) {
        oldestPreferred = slot;
      }
    }
    return (oldestPreferred ?? oldestAny!, true);
  }

  double get _effectiveMusicVolume =>
      (_musicEnabled && !_appPaused) ? _musicVolume : 0.0;

  double get _effectiveSfxVolume =>
      (_sfxEnabled && !_appPaused) ? _sfxVolume : 0.0;

  /// Starts or resumes the single looping background music player.
  Future<void> startMusicLoop() async {
    if (_disposed) return;
    if (!_initialized) await init();
    if (_disposed ||
        !_enableAudio ||
        !_musicEnabled ||
        _appPaused ||
        !(_canPlayMusicGuard?.call() ?? true)) {
      return;
    }
    if (_musicStartInFlight) return;

    final player = _ensureMusicPlayer();
    final targetVol = _effectiveMusicVolume;
    _musicStartInFlight = true;
    try {
      await _configureMusicPlayer(player);
      if (_disposed ||
          !_musicEnabled ||
          _appPaused ||
          !(_canPlayMusicGuard?.call() ?? true)) {
        return;
      }
      if (_musicStarted) {
        if (_lastMusicVolumeSet != targetVol) {
          _lastMusicVolumeSet = targetVol;
          await player.setVolume(targetVol);
        }
        if (player.state != PlayerState.playing) {
          await player.resume();
        }
        return;
      }

      _lastMusicVolumeSet = targetVol;
      await player.setVolume(targetVol);
      await player.playAsset(
        assetPaths[GameSound.musicGame]!,
        volume: targetVol,
        ctx: musicAudioContext,
      );
      _musicStarted = true;
    } catch (_) {
      // Safe fallback if audio plugin is unavailable in tests.
    } finally {
      _musicStartInFlight = false;
    }
  }

  /// Explicitly stops and resets the music loop while preserving the dedicated player.
  Future<void> stopMusicLoop() async {
    if (_disposed || !_enableAudio || _musicPlayer == null) return;
    _musicStarted = false;
    try {
      await _musicPlayer!.stop();
    } catch (_) {}
  }

  /// Plays an SFX on an idle or newly allocated pool slot without touching music.
  Future<void> playSfx(GameSound sound) async {
    if (_disposed || sound == GameSound.musicGame) return;
    if (!_initialized) await init();
    if (_disposed || !_enableAudio || !_sfxEnabled || _appPaused) {
      return;
    }
    final path = assetPaths[sound];
    if (path == null) return;

    _scheduleSfxPreload();

    final nowMs = _clock.elapsedMilliseconds;
    final (slot, evictedBusy) = _acquireSfxSlot(sound, path, nowMs);
    final generation = ++slot.generation;
    slot.inFlight = true;
    slot.playOrder = ++_playOrderSeq;
    slot.busyUntilMs = nowMs + (_sfxDurationMs[sound] ?? 500);
    slot.lastAssetPath = path;

    final targetVol = _effectiveSfxVolume;
    try {
      if (!slot.configured) {
        slot.configured = true;
        await slot.player.setPlayerMode(slot.mode);
        await slot.player.setReleaseMode(slot.releaseMode);
        await slot.player.setAudioContext(sfxAudioContext);
      } else if (evictedBusy) {
        await slot.player.stop();
      }
      if (_disposed || _appPaused || !_sfxEnabled || slot.generation != generation) {
        if (slot.generation == generation) slot.inFlight = false;
        return;
      }
      if (slot.lastVolume != targetVol) {
        slot.lastVolume = targetVol;
        await slot.player.setVolume(targetVol);
      }
      if (_disposed || _appPaused || !_sfxEnabled || slot.generation != generation) {
        if (slot.generation == generation) slot.inFlight = false;
        return;
      }
      await slot.player.playAsset(
        path,
        volume: targetVol,
        ctx: sfxAudioContext,
      );
      if (slot.generation == generation) {
        slot.inFlight = false;
      }
    } catch (_) {
      // Safe fallback if audio plugin is unavailable in unit tests.
      if (slot.generation == generation) {
        slot.inFlight = false;
        slot.busyUntilMs = 0;
      }
    }
  }

  Future<void> toggleSfx() async {
    _sfxEnabled = !_sfxEnabled;
    await _settings.setSfxEnabled(_sfxEnabled);
    if (_enableAudio) {
      if (!_sfxEnabled) {
        await _stopAllSfx();
      } else {
        _scheduleSfxPreload();
      }
    }
    notifyListeners();
  }

  Future<void> toggleMusic() async {
    _musicEnabled = !_musicEnabled;
    await _settings.setMusicEnabled(_musicEnabled);
    if (_enableAudio) {
      if (!_musicEnabled) {
        if (_musicPlayer != null && _musicStarted) {
          try {
            await _musicPlayer!.pause();
          } catch (_) {}
        }
      } else if (!_appPaused) {
        await startMusicLoop();
      }
    }
    notifyListeners();
  }

  Future<void> setSfxVolume(double volume) async {
    _sfxVolume = volume.clamp(0.0, 1.0);
    await _settings.setSfxVolume(_sfxVolume);
    if (_enableAudio && _sfxEnabled && !_appPaused) {
      final nowMs = _clock.elapsedMilliseconds;
      for (final slot in _sfxPool) {
        if (_isSlotBusy(slot, nowMs) && slot.lastVolume != _sfxVolume) {
          slot.lastVolume = _sfxVolume;
          try {
            await slot.player.setVolume(_sfxVolume);
          } catch (_) {}
        }
      }
    }
    notifyListeners();
  }

  Future<void> setMusicVolume(double volume) async {
    _musicVolume = volume.clamp(0.0, 1.0);
    await _settings.setMusicVolume(_musicVolume);
    if (_musicStarted && _musicEnabled && !_appPaused) {
      await _syncMusicVolume();
    }
    notifyListeners();
  }

  Future<void> onAppPaused() async {
    _appPaused = true;
    if (_enableAudio) {
      if (_musicPlayer != null && _musicStarted) {
        try {
          await _musicPlayer!.pause();
        } catch (_) {}
      }
      await _stopAllSfx();
    }
  }

  Future<void> onAppResumed() async {
    _appPaused = false;
    if (_enableAudio && _musicEnabled && (_canPlayMusicGuard?.call() ?? true)) {
      await startMusicLoop();
    }
  }

  Future<void> _stopAllSfx() async {
    final nowMs = _clock.elapsedMilliseconds;
    for (final slot in _sfxPool) {
      final wasActive =
          _isSlotBusy(slot, nowMs) || slot.player.state == PlayerState.playing;
      slot.generation++;
      slot.inFlight = false;
      slot.busyUntilMs = 0;
      if (wasActive) {
        try {
          await slot.player.stop();
        } catch (_) {}
      }
    }
  }

  Future<void> _syncMusicVolume() async {
    if (_enableAudio && _musicPlayer != null) {
      final targetVol = _effectiveMusicVolume;
      if (_lastMusicVolumeSet == targetVol) return;
      _lastMusicVolumeSet = targetVol;
      try {
        await _musicPlayer!.setVolume(targetVol);
      } catch (_) {}
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _clock.stop();
    unawaited(_disposePlayers());
    super.dispose();
  }

  Future<void> _disposePlayers() async {
    try {
      await _musicPlayer?.dispose();
    } catch (_) {}
    for (final slot in _sfxPool) {
      try {
        await slot.completeSubscription?.cancel();
      } catch (_) {}
      try {
        await slot.player.dispose();
      } catch (_) {}
    }
    _sfxPool.clear();
  }
}
