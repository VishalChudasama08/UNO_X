import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uno/audio/audio_service.dart';
import 'package:uno/engine/events/game_event.dart';
import 'package:uno/settings/settings_store.dart';

class _RecordingPlayer implements AudioPlayerHandle {
  _RecordingPlayer({
    required this.id,
    required this.role,
    required this.initialContext,
    this.initialMode,
    this.initialReleaseMode,
  }) : lastAudioContext = initialContext;

  final int id;
  final String role;
  final AudioContext initialContext;
  final PlayerMode? initialMode;
  final ReleaseMode? initialReleaseMode;

  final StreamController<void> _completeController =
      StreamController<void>.broadcast();

  final List<String> calls = <String>[];
  final List<String> playedAssets = <String>[];
  final List<double> volumes = <double>[];
  final List<AudioContext> audioContexts = <AudioContext>[];

  PlayerState _state = PlayerState.stopped;
  AudioContext lastAudioContext;
  PlayerMode? mode;
  ReleaseMode? releaseMode;
  bool disposed = false;

  @override
  PlayerState get state => _state;

  @override
  Stream<void> get onPlayerComplete => _completeController.stream;

  void simulateComplete() {
    _state = PlayerState.completed;
    _completeController.add(null);
  }

  @override
  Future<void> setAudioContext(AudioContext ctx) async {
    calls.add('setAudioContext:${ctx.android.audioFocus.name}');
    lastAudioContext = ctx;
    audioContexts.add(ctx);
  }

  @override
  Future<void> setReleaseMode(ReleaseMode newMode) async {
    calls.add('setReleaseMode:${newMode.name}');
    releaseMode = newMode;
  }

  @override
  Future<void> setPlayerMode(PlayerMode newMode) async {
    calls.add('setPlayerMode:${newMode.name}');
    mode = newMode;
  }

  @override
  Future<void> setVolume(double volume) async {
    calls.add('setVolume:${volume.toStringAsFixed(2)}');
    volumes.add(volume);
  }

  @override
  Future<void> playAsset(
    String assetPath, {
    double? volume,
    AudioContext? ctx,
  }) async {
    calls.add('play:$assetPath');
    playedAssets.add(assetPath);
    if (volume != null) {
      volumes.add(volume);
    }
    if (ctx != null) {
      lastAudioContext = ctx;
      audioContexts.add(ctx);
    }
    _state = PlayerState.playing;
  }

  @override
  Future<void> pause() async {
    calls.add('pause');
    _state = PlayerState.paused;
  }

  @override
  Future<void> resume() async {
    calls.add('resume');
    _state = PlayerState.playing;
  }

  @override
  Future<void> stop() async {
    calls.add('stop');
    _state = PlayerState.stopped;
  }

  @override
  Future<void> release() async {
    calls.add('release');
    _state = PlayerState.stopped;
  }

  @override
  Future<void> dispose() async {
    calls.add('dispose');
    _state = PlayerState.disposed;
    disposed = true;
    await _completeController.close();
  }
}

class _RecordingAudioBackend implements AudioBackend {
  int _nextId = 1;
  final List<AudioContext> globalAudioContexts = <AudioContext>[];
  final List<_RecordingPlayer> musicPlayers = <_RecordingPlayer>[];
  final List<_RecordingPlayer> sfxPlayers = <_RecordingPlayer>[];
  final List<String> preloadedAssets = <String>[];

  @override
  Future<void> setGlobalAudioContext(AudioContext ctx) async {
    globalAudioContexts.add(ctx);
  }

  @override
  AudioPlayerHandle createMusicPlayer({required AudioContext audioContext}) {
    final p = _RecordingPlayer(
      id: _nextId++,
      role: 'music',
      initialContext: audioContext,
    );
    musicPlayers.add(p);
    return p;
  }

  @override
  AudioPlayerHandle createSfxPlayer({
    required PlayerMode mode,
    required ReleaseMode releaseMode,
    required AudioContext audioContext,
  }) {
    final p = _RecordingPlayer(
      id: _nextId++,
      role: 'sfx',
      initialContext: audioContext,
      initialMode: mode,
      initialReleaseMode: releaseMode,
    );
    sfxPlayers.add(p);
    return p;
  }

  @override
  Future<void> preloadAssets(Iterable<String> assetPaths) async {
    preloadedAssets.addAll(assetPaths);
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test(
      'Playing SFX configures non-exclusive contexts and never calls stop/pause/release on music player',
      () async {
    final backend = _RecordingAudioBackend();
    final service = AudioService(
      settingsStore: SettingsStore(),
      backend: backend,
    );

    await service.init();
    await service.startMusicLoop();

    expect(backend.globalAudioContexts, hasLength(1));
    expect(
      backend.globalAudioContexts.single.android.audioFocus,
      AndroidAudioFocus.none,
    );
    expect(backend.musicPlayers, hasLength(1));

    final music = backend.musicPlayers.single;
    expect(music.releaseMode, ReleaseMode.loop);
    expect(music.lastAudioContext.android.audioFocus, AndroidAudioFocus.gain);
    expect(music.state, PlayerState.playing);

    // Fire 12 overlapping SFX across short and long clips (exceeding pool of 8).
    const burst = <GameSound>[
      GameSound.cardShuffle,
      GameSound.cardDeal,
      GameSound.cardFlip,
      GameSound.action,
      GameSound.directionReverse,
      GameSound.color,
      GameSound.call,
      GameSound.alert,
      GameSound.winner,
      GameSound.point,
      GameSound.warning,
      GameSound.result,
    ];
    for (final sound in burst) {
      await service.playSfx(sound);
    }

    expect(music.state, PlayerState.playing);
    expect(
      music.calls.where(
        (c) => c == 'stop' || c == 'pause' || c == 'release' || c == 'dispose',
      ),
      isEmpty,
    );
    expect(music.playedAssets, [AudioService.assetPaths[GameSound.musicGame]]);
    for (final sfx in backend.sfxPlayers) {
      expect(sfx.lastAudioContext.android.audioFocus, AndroidAudioFocus.none);
      expect(
        sfx.lastAudioContext.iOS.options,
        contains(AVAudioSessionOptions.mixWithOthers),
      );
    }

    service.dispose();
  });

  test('Two SFX triggered quickly both play and the second never stops first',
      () async {
    final backend = _RecordingAudioBackend();
    final service = AudioService(
      settingsStore: SettingsStore(),
      backend: backend,
    );
    await service.init();

    // Launch both synchronously before awaiting, just like GameController bursts.
    await Future.wait([
      service.playSfx(GameSound.cardFlip),
      service.playSfx(GameSound.cardDeal),
    ]);

    expect(backend.sfxPlayers, hasLength(2));
    final first = backend.sfxPlayers[0];
    final second = backend.sfxPlayers[1];

    expect(first.state, PlayerState.playing);
    expect(second.state, PlayerState.playing);
    expect(first.calls.where((c) => c == 'stop' || c == 'release'), isEmpty);
    expect(second.calls.where((c) => c == 'stop' || c == 'release'), isEmpty);
    expect(first.playedAssets, [AudioService.assetPaths[GameSound.cardFlip]]);
    expect(second.playedAssets, [AudioService.assetPaths[GameSound.cardDeal]]);

    service.dispose();
  });

  test('Pool exhaustion recycles only the oldest SFX player and never music',
      () async {
    final backend = _RecordingAudioBackend();
    final service = AudioService(
      settingsStore: SettingsStore(),
      backend: backend,
      sfxPoolSize: 3,
    );
    await service.init();
    await service.startMusicLoop();
    final music = backend.musicPlayers.single;

    await service.playSfx(GameSound.button);
    await service.playSfx(GameSound.cardDeal);
    await service.playSfx(GameSound.cardFlip);

    expect(backend.sfxPlayers, hasLength(3));
    for (final p in backend.sfxPlayers) {
      expect(p.calls, isNot(contains('stop')));
    }

    // 4th SFX while all 3 slots are active must evict ONLY slot 0 (oldest).
    await service.playSfx(GameSound.color);
    expect(backend.sfxPlayers, hasLength(3));
    expect(backend.sfxPlayers[0].calls, contains('stop'));
    expect(
      backend.sfxPlayers[0].playedAssets,
      [
        AudioService.assetPaths[GameSound.button],
        AudioService.assetPaths[GameSound.color],
      ],
    );
    expect(backend.sfxPlayers[1].calls, isNot(contains('stop')));
    expect(backend.sfxPlayers[2].calls, isNot(contains('stop')));

    // Music remains completely untouched.
    expect(music.state, PlayerState.playing);
    expect(music.calls.where((c) => c == 'stop' || c == 'pause'), isEmpty);

    // Completing slot 2 lets slot 2 be reused without calling stop() on any slot.
    backend.sfxPlayers[2].simulateComplete();
    await Future<void>.delayed(Duration.zero);
    await service.playSfx(GameSound.alert);
    expect(backend.sfxPlayers[2].playedAssets.last,
        AudioService.assetPaths[GameSound.alert]);
    expect(backend.sfxPlayers[2].calls, isNot(contains('stop')));
    expect(backend.sfxPlayers[1].calls, isNot(contains('stop')));

    service.dispose();
  });

  test(
      'Music keeps looping across 4 simulated games with no duplicate or leaked players',
      () async {
    final backend = _RecordingAudioBackend();
    final service = AudioService(
      settingsStore: SettingsStore(),
      backend: backend,
    );
    await service.init();
    await service.startMusicLoop();

    for (var game = 0; game < 4; game++) {
      // Simulate starting a new match / returning to menu and starting again.
      await service.startMusicLoop();
      await service.playSfx(GameSound.cardShuffle);
      for (var i = 0; i < 6; i++) {
        await service.playSfx(GameSound.cardDeal);
        await service.playSfx(GameSound.cardFlip);
      }
      await service.playSfx(GameSound.action);
      await service.playSfx(GameSound.winner);
      await service.playSfx(GameSound.point);
      await service.playSfx(GameSound.result);

      // Mark mediaPlayer slots complete between games cleanly.
      for (final p in backend.sfxPlayers) {
        if (p.mode == PlayerMode.mediaPlayer) {
          p.simulateComplete();
        }
      }
    }

    expect(backend.musicPlayers, hasLength(1));
    expect(backend.musicPlayers.single.playedAssets, hasLength(1));
    expect(backend.musicPlayers.single.state, PlayerState.playing);
    expect(backend.sfxPlayers.length, lessThanOrEqualTo(8));
    expect(service.sfxPoolLength, backend.sfxPlayers.length);

    service.dispose();
    await Future<void>.delayed(Duration.zero);

    expect(backend.musicPlayers.single.disposed, isTrue);
    expect(backend.sfxPlayers.every((p) => p.disposed), isTrue);
  });

  test('Music and SFX toggles and volumes remain independent', () async {
    final backend = _RecordingAudioBackend();
    final service = AudioService(
      settingsStore: SettingsStore(),
      backend: backend,
    );
    await service.init();
    await service.setMusicVolume(0.4);
    await service.setSfxVolume(0.9);
    await service.startMusicLoop();

    final music = backend.musicPlayers.single;
    expect(music.volumes.last, closeTo(0.4, 0.001));

    await service.playSfx(GameSound.cardDeal);
    final sfx0 = backend.sfxPlayers.single;
    expect(sfx0.volumes.last, closeTo(0.9, 0.001));

    // Adjusting SFX volume & toggling SFX off must not alter music.
    await service.setSfxVolume(0.25);
    expect(sfx0.volumes.last, closeTo(0.25, 0.001));
    expect(music.volumes.last, closeTo(0.4, 0.001));

    await service.toggleSfx();
    expect(service.sfxEnabled, isFalse);
    expect(sfx0.state, PlayerState.stopped);
    expect(music.state, PlayerState.playing);

    final callsBeforeDisabledPlay = sfx0.playedAssets.length;
    await service.playSfx(GameSound.button);
    expect(sfx0.playedAssets.length, callsBeforeDisabledPlay);

    // Re-enable SFX, mute Music -> SFX keeps working while Music pauses.
    await service.toggleSfx();
    await service.toggleMusic();
    expect(service.musicEnabled, isFalse);
    expect(music.state, PlayerState.paused);

    await service.playSfx(GameSound.button);
    expect(backend.sfxPlayers.last.state, PlayerState.playing);
    expect(music.state, PlayerState.paused);

    // Unmuting Music resumes without duplicating players.
    await service.toggleMusic();
    expect(service.musicEnabled, isTrue);
    expect(music.state, PlayerState.playing);
    expect(backend.musicPlayers, hasLength(1));

    service.dispose();
  });

  test('App pause suspends music & SFX; resume restores only if enabled & active',
      () async {
    var allowMusic = true;
    final backend = _RecordingAudioBackend();
    final service = AudioService(
      settingsStore: SettingsStore(),
      backend: backend,
      canPlayMusic: () => allowMusic,
    );
    await service.init();
    await service.startMusicLoop();
    await service.playSfx(GameSound.winner);

    final music = backend.musicPlayers.single;
    final sfx = backend.sfxPlayers.single;
    expect(music.state, PlayerState.playing);
    expect(sfx.state, PlayerState.playing);

    // Pause suspends both music and active SFX.
    await service.onAppPaused();
    expect(music.state, PlayerState.paused);
    expect(sfx.state, PlayerState.stopped);

    // Ignored while backgrounded.
    await service.playSfx(GameSound.button);
    expect(sfx.playedAssets, [AudioService.assetPaths[GameSound.winner]]);

    // Resume restores music (without creating duplicate player).
    await service.onAppResumed();
    expect(music.state, PlayerState.playing);
    expect(music.calls, contains('resume'));
    expect(backend.musicPlayers, hasLength(1));

    // Respect `canPlayMusic` guard on resume.
    allowMusic = false;
    await service.onAppPaused();
    await service.onAppResumed();
    expect(music.state, PlayerState.paused);

    // Respect muted music on resume.
    allowMusic = true;
    await service.toggleMusic(); // false
    await service.onAppPaused();
    await service.onAppResumed();
    expect(music.state, PlayerState.paused);

    service.dispose();
  });
}
