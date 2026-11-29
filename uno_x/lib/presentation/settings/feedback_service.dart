import 'package:flutter/services.dart';

import 'app_settings.dart';

/// Abstraction for lightweight SFX, BGM lifecycle, and haptics.
///
/// NOTE: Custom BGM/SFX audio asset files are not bundled in Stage 3; audio
/// uses system click/lifecycle hooks and clean abstractions ready for Stage 4
/// asset integration without making audio mandatory for gameplay clarity.
abstract interface class FeedbackService {
  void syncSettings(AppSettings settings);
  void onUserGesture();
  void onPauseLifecycle();
  void onResumeLifecycle();
  void playCardSelect();
  void playCardPlayed();
  void playCardDrawn();
  void playSpecialAction();
  void playUnoCall();
  void playInvalidAction();
}

/// Default platform implementation using Flutter [HapticFeedback] and gated
/// [SystemSound] feedback.
class PlatformFeedbackService implements FeedbackService {
  PlatformFeedbackService();

  AppSettings _settings = const AppSettings();
  bool _hasUserGesture = false;
  bool _isBackgrounded = false;

  @override
  void syncSettings(AppSettings settings) {
    _settings = settings;
  }

  @override
  void onUserGesture() {
    _hasUserGesture = true;
  }

  @override
  void onPauseLifecycle() {
    _isBackgrounded = true;
  }

  @override
  void onResumeLifecycle() {
    _isBackgrounded = false;
  }

  bool get _canPlaySfx =>
      _settings.sfxEnabled && _hasUserGesture && !_isBackgrounded;

  bool get _canVibrate => _settings.vibrationEnabled && !_isBackgrounded;

  @override
  void playCardSelect() {
    if (_canVibrate) {
      HapticFeedback.selectionClick();
    }
  }

  @override
  void playCardPlayed() {
    if (_canVibrate) {
      HapticFeedback.lightImpact();
    }
    if (_canPlaySfx) {
      SystemSound.play(SystemSoundType.click);
    }
  }

  @override
  void playCardDrawn() {
    if (_canVibrate) {
      HapticFeedback.selectionClick();
    }
  }

  @override
  void playSpecialAction() {
    if (_canVibrate) {
      HapticFeedback.mediumImpact();
    }
    if (_canPlaySfx) {
      SystemSound.play(SystemSoundType.click);
    }
  }

  @override
  void playUnoCall() {
    if (_canVibrate) {
      HapticFeedback.heavyImpact();
    }
    if (_canPlaySfx) {
      SystemSound.play(SystemSoundType.click);
    }
  }

  @override
  void playInvalidAction() {
    if (_canVibrate) {
      HapticFeedback.vibrate();
    }
  }
}
