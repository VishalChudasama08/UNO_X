import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'app_settings.dart';

/// Injectable backend seam handling low-latency SFX & background music playback.
abstract interface class AudioBackend {
  Future<void> playSfx(String assetPath, double volume);
  Future<void> updateMusic({
    required bool shouldPlay,
    required double volume,
    required String assetPath,
  });
  Future<void> pauseMusic();
  Future<void> dispose();
}

/// No-op audio backend used cleanly during automated widget tests.
class NoOpAudioBackend implements AudioBackend {
  const NoOpAudioBackend();

  @override
  Future<void> playSfx(String assetPath, double volume) async {}

  @override
  Future<void> updateMusic({
    required bool shouldPlay,
    required double volume,
    required String assetPath,
  }) async {}

  @override
  Future<void> pauseMusic() async {}

  @override
  Future<void> dispose() async {}
}

/// Offline `audioplayers`-backed audio engine playing bundled `.wav` assets
/// cleanly via dedicated music player + pooled SFX players.
class AudioPlayersBackend implements AudioBackend {
  AudioPlayersBackend();

  static const int _poolSize = 4;

  AudioPlayer? _musicPlayer;
  bool _musicLoaded = false;
  bool _musicPlaying = false;
  final List<AudioPlayer> _sfxPool = [];
  int _sfxCursor = 0;

  @override
  Future<void> playSfx(String assetPath, double volume) async {
    try {
      if (_sfxPool.length < _poolSize) {
        final player = AudioPlayer();
        await player.setPlayerMode(PlayerMode.lowLatency);
        _sfxPool.add(player);
      }
      final player = _sfxPool[_sfxCursor % _sfxPool.length];
      _sfxCursor++;
      await player.setVolume(volume.clamp(0.0, 1.0));
      await player.stop();
      await player.play(AssetSource(assetPath));
    } catch (_) {
      // Keep audio failures non-fatal to gameplay.
    }
  }

  @override
  Future<void> updateMusic({
    required bool shouldPlay,
    required double volume,
    required String assetPath,
  }) async {
    try {
      if (!shouldPlay || volume <= 0.0) {
        await pauseMusic();
        return;
      }
      _musicPlayer ??= AudioPlayer();
      await _musicPlayer!.setReleaseMode(ReleaseMode.loop);
      await _musicPlayer!.setVolume(volume.clamp(0.0, 1.0));
      if (!_musicLoaded) {
        _musicLoaded = true;
        _musicPlaying = true;
        await _musicPlayer!.play(AssetSource(assetPath));
      } else if (!_musicPlaying) {
        _musicPlaying = true;
        await _musicPlayer!.resume();
      }
    } catch (_) {
      // Keep audio failures non-fatal.
    }
  }

  @override
  Future<void> pauseMusic() async {
    try {
      if (_musicPlayer != null && _musicPlaying) {
        _musicPlaying = false;
        await _musicPlayer!.pause();
      }
    } catch (_) {}
  }

  @override
  Future<void> dispose() async {
    try {
      await _musicPlayer?.dispose();
      for (final p in _sfxPool) {
        await p.dispose();
      }
    } catch (_) {}
  }
}

/// Abstraction for offline SFX, BGM lifecycle, and haptics.
abstract interface class FeedbackService {
  void syncSettings(AppSettings settings);
  void onUserGesture();
  void onPauseLifecycle();
  void onResumeLifecycle();
  void playButtonClick();
  void playCardSelect();
  void playCardPlayed();
  void playCardDrawn();
  void playShuffle();
  void playColorChanged();
  void playReverseDirection();
  void playSpecialAction();
  void playUnoCall();
  void playRoundWin();
  void playMatchResult();
  void playInvalidAction();
  void dispose();
}

/// Default offline platform implementation combining synthesized WAV audio via
/// [AudioPlayersBackend] with Flutter [HapticFeedback] and lifecycle safety.
class PlatformFeedbackService implements FeedbackService {
  PlatformFeedbackService({AudioBackend? audioBackend})
    : _audioBackend = audioBackend ?? _defaultBackend();

  static AudioBackend _defaultBackend() {
    try {
      final bindingName = WidgetsBinding.instance.runtimeType.toString();
      if (bindingName.contains('Test')) {
        return const NoOpAudioBackend();
      }
    } catch (_) {
      return const NoOpAudioBackend();
    }
    return AudioPlayersBackend();
  }

  static const String _musicAsset = 'audio/music_table_loop.wav';

  final AudioBackend _audioBackend;
  AppSettings _settings = const AppSettings();
  bool _hasUserGesture = false;
  bool _isBackgrounded = false;
  bool _disposed = false;

  bool get _canPlaySfx =>
      !_disposed &&
      _settings.sfxEnabled &&
      _settings.sfxVolume > 0.0 &&
      _hasUserGesture &&
      !_isBackgrounded;

  bool get _shouldPlayMusic =>
      !_disposed &&
      _settings.musicEnabled &&
      _settings.musicVolume > 0.0 &&
      _hasUserGesture &&
      !_isBackgrounded;

  bool get _canVibrate =>
      !_disposed && _settings.vibrationEnabled && !_isBackgrounded;

  void _syncMusic() {
    if (_disposed) return;
    unawaited(
      _audioBackend.updateMusic(
        shouldPlay: _shouldPlayMusic,
        volume: _settings.musicVolume,
        assetPath: _musicAsset,
      ),
    );
  }

  void _sfx(String asset) {
    if (!_canPlaySfx) return;
    unawaited(_audioBackend.playSfx(asset, _settings.sfxVolume));
  }

  @override
  void syncSettings(AppSettings settings) {
    _settings = settings;
    _syncMusic();
  }

  @override
  void onUserGesture() {
    if (!_hasUserGesture) {
      _hasUserGesture = true;
      _syncMusic();
    }
  }

  @override
  void onPauseLifecycle() {
    _isBackgrounded = true;
    unawaited(_audioBackend.pauseMusic());
  }

  @override
  void onResumeLifecycle() {
    _isBackgrounded = false;
    _syncMusic();
  }

  @override
  void playButtonClick() {
    if (_canVibrate) HapticFeedback.selectionClick();
    _sfx('audio/sfx_button_click.wav');
  }

  @override
  void playCardSelect() {
    if (_canVibrate) HapticFeedback.selectionClick();
    _sfx('audio/sfx_card_select.wav');
  }

  @override
  void playCardPlayed() {
    if (_canVibrate) HapticFeedback.lightImpact();
    _sfx('audio/sfx_card_deal.wav');
  }

  @override
  void playCardDrawn() {
    if (_canVibrate) HapticFeedback.selectionClick();
    _sfx('audio/sfx_card_draw.wav');
  }

  @override
  void playShuffle() {
    _sfx('audio/sfx_card_shuffle.wav');
  }

  @override
  void playColorChanged() {
    _sfx('audio/sfx_color_change.wav');
  }

  @override
  void playReverseDirection() {
    if (_canVibrate) HapticFeedback.mediumImpact();
    _sfx('audio/sfx_reverse.wav');
  }

  @override
  void playSpecialAction() {
    if (_canVibrate) HapticFeedback.mediumImpact();
    _sfx('audio/sfx_special_action.wav');
  }

  @override
  void playUnoCall() {
    if (_canVibrate) HapticFeedback.heavyImpact();
    _sfx('audio/sfx_uno_call.wav');
  }

  @override
  void playRoundWin() {
    if (_canVibrate) HapticFeedback.heavyImpact();
    _sfx('audio/sfx_round_score.wav');
  }

  @override
  void playMatchResult() {
    if (_canVibrate) HapticFeedback.heavyImpact();
    _sfx('audio/sfx_win_fanfare.wav');
  }

  @override
  void playInvalidAction() {
    if (_canVibrate) HapticFeedback.vibrate();
    _sfx('audio/sfx_warning.wav');
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_audioBackend.dispose());
  }
}
