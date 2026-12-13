import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

import '../engine/events/game_event.dart';
import '../settings/settings_store.dart';

/// Offline audio service mapping all 21 `uno_vertical/assets/sounds/*.mp3` assets.
class AudioService extends ChangeNotifier {
  AudioService({
    required SettingsStore settingsStore,
    this._enableAudio = true,
  }) : _settings = settingsStore;

  final SettingsStore _settings;
  final bool _enableAudio;

  AudioPlayer? _musicPlayer;
  final List<AudioPlayer> _sfxPool = <AudioPlayer>[];
  final List<double> _sfxPoolVolumes = <double>[];
  int _sfxPoolCursor = 0;
  static const int _sfxPoolSize = 4;

  bool _initialized = false;
  bool _disposed = false;
  bool _musicStarted = false;
  bool _appPaused = false;
  double _lastMusicVolumeSet = -1.0;

  bool _sfxEnabled = true;
  bool _musicEnabled = true;
  double _sfxVolume = 1.0;
  double _musicVolume = 1.0;

  bool get sfxEnabled => _sfxEnabled;
  bool get musicEnabled => _musicEnabled;
  double get sfxVolume => _sfxVolume;
  double get musicVolume => _musicVolume;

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

  Future<void> init() async {
    if (_initialized || _disposed) return;
    _initialized = true;
    await _settings.init();
    _sfxEnabled = _settings.sfxEnabled;
    _musicEnabled = _settings.musicEnabled;
    _sfxVolume = _settings.sfxVolume;
    _musicVolume = _settings.musicVolume;
    notifyListeners();
  }

  AudioPlayer _ensureMusicPlayer() {
    return _musicPlayer ??= AudioPlayer()
      ..setReleaseMode(ReleaseMode.loop);
  }

  AudioPlayer _acquireSfxPlayer() {
    if (_sfxPool.length < _sfxPoolSize) {
      final sfxPlayer = AudioPlayer()
        ..setPlayerMode(PlayerMode.lowLatency)
        ..setReleaseMode(ReleaseMode.stop);
      _sfxPool.add(sfxPlayer);
      _sfxPoolVolumes.add(-1.0);
      return sfxPlayer;
    }
    final index = _sfxPoolCursor;
    _sfxPoolCursor = (_sfxPoolCursor + 1) % _sfxPool.length;
    return _sfxPool[index];
  }

  double get _effectiveMusicVolume =>
      (_musicEnabled && !_appPaused) ? _musicVolume : 0.0;

  double get _effectiveSfxVolume =>
      (_sfxEnabled && !_appPaused) ? _sfxVolume : 0.0;

  Future<void> startMusicLoop() async {
    if (_disposed) return;
    if (!_initialized) await init();
    if (!_enableAudio || !_musicEnabled || _appPaused) return;
    final player = _ensureMusicPlayer();
    final targetVol = _effectiveMusicVolume;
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
    _musicStarted = true;
    try {
      _lastMusicVolumeSet = targetVol;
      await player.setVolume(targetVol);
      await player.play(AssetSource(assetPaths[GameSound.musicGame]!));
    } catch (_) {
      // Safe fallback in headless or unsupported test environments.
    }
  }

  Future<void> playSfx(GameSound sound) async {
    if (_disposed || sound == GameSound.musicGame) return;
    if (!_initialized) await init();
    if (!_enableAudio || !_sfxEnabled || _appPaused) {
      return;
    }
    final path = assetPaths[sound];
    if (path == null) return;

    final player = _acquireSfxPlayer();
    final poolIdx = _sfxPool.indexOf(player);
    final targetVol = _effectiveSfxVolume;
    try {
      if (player.state == PlayerState.playing) {
        await player.stop();
      }
      if (poolIdx >= 0 && _sfxPoolVolumes[poolIdx] != targetVol) {
        _sfxPoolVolumes[poolIdx] = targetVol;
        await player.setVolume(targetVol);
      }
      await player.play(AssetSource(path));
    } catch (_) {
      // Safe fallback if audio plugin is unavailable in unit tests.
    }
  }

  Future<void> toggleSfx() async {
    _sfxEnabled = !_sfxEnabled;
    await _settings.setSfxEnabled(_sfxEnabled);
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
    if (_enableAudio && _musicPlayer != null && _musicStarted) {
      try {
        await _musicPlayer!.pause();
      } catch (_) {}
    }
  }

  Future<void> onAppResumed() async {
    _appPaused = false;
    if (_enableAudio && _musicEnabled) {
      await startMusicLoop();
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
    unawaited(_disposePlayers());
    super.dispose();
  }

  Future<void> _disposePlayers() async {
    try {
      await _musicPlayer?.dispose();
    } catch (_) {}
    for (final p in _sfxPool) {
      try {
        await p.dispose();
      } catch (_) {}
    }
  }
}
