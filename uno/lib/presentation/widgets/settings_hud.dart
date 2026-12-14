import 'package:flutter/material.dart';

import '../../audio/audio_service.dart';
import '../../core/theme/uno_theme.dart';
import '../../engine/events/game_event.dart';

/// Top-right Settings gear and expandable Sound / Music / Exit HUD (`canvas.js:673-719`).
class SettingsHud extends StatefulWidget {
  const SettingsHud({
    super.key,
    required this.audioService,
    required this.inGame,
    this.hintsEnabled = true,
    this.onToggleHints,
    this.onExitPressed,
    this.onOpenChanged,
  });

  final AudioService audioService;
  final bool inGame;
  final bool hintsEnabled;
  final VoidCallback? onToggleHints;
  final VoidCallback? onExitPressed;
  final ValueChanged<bool>? onOpenChanged;

  @override
  State<SettingsHud> createState() => _SettingsHudState();
}

class _SettingsHudState extends State<SettingsHud> {
  bool _open = false;

  void _setOpen(bool next) {
    if (_open == next) return;
    setState(() => _open = next);
    widget.onOpenChanged?.call(next);
  }

  void _toggleDrawer() {
    widget.audioService.playSfx(GameSound.button);
    _setOpen(!_open);
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return AnimatedBuilder(
      animation: widget.audioService,
      builder: (context, _) {
        final sfxEnabled = widget.audioService.sfxEnabled;
        final musicEnabled = widget.audioService.musicEnabled;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            _HudIconButton(
              assetPath: 'assets/images/button_settings.png',
              tooltip: 'Settings',
              onTap: _toggleDrawer,
            ),
            if (_open)
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0.94, end: 1.0),
                duration: reduceMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 140),
                curve: Curves.easeOutCubic,
                builder: (context, scale, child) => Transform.scale(
                  scale: scale,
                  alignment: Alignment.topRight,
                  child: child,
                ),
                child: Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: UnoTheme.panelDarkBlue.withValues(alpha: 0.96),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.white38,
                        width: 1.5,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x77000000),
                          blurRadius: 12,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _CompactVolumeSlider(
                              value: widget.audioService.sfxVolume,
                              enabled: sfxEnabled,
                              onChanged: (v) =>
                                  widget.audioService.setSfxVolume(v),
                            ),
                            const SizedBox(width: 6),
                            _HudIconButton(
                              assetPath: sfxEnabled
                                  ? 'assets/images/button_sound_off.png'
                                  : 'assets/images/button_sound_on.png',
                              tooltip: sfxEnabled ? 'Mute SFX' : 'Unmute SFX',
                              onTap: () {
                                widget.audioService.toggleSfx();
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _CompactVolumeSlider(
                              value: widget.audioService.musicVolume,
                              enabled: musicEnabled,
                              onChanged: (v) =>
                                  widget.audioService.setMusicVolume(v),
                            ),
                            const SizedBox(width: 6),
                            _HudIconButton(
                              assetPath: musicEnabled
                                  ? 'assets/images/button_music_off.png'
                                  : 'assets/images/button_music_on.png',
                              tooltip:
                                  musicEnabled ? 'Mute Music' : 'Unmute Music',
                              onTap: () {
                                widget.audioService.toggleMusic();
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        _HintToggleRow(
                          enabled: widget.hintsEnabled,
                          onTap: () {
                            if (widget.onToggleHints != null) {
                              widget.onToggleHints!();
                            } else {
                              widget.audioService.playSfx(GameSound.button);
                            }
                          },
                        ),
                        if (widget.inGame) ...[
                          const SizedBox(height: 6),
                          _HudIconButton(
                            assetPath: 'assets/images/button_exit.png',
                            tooltip: 'Exit Game',
                            onTap: () {
                              widget.audioService.playSfx(GameSound.button);
                              _setOpen(false);
                              widget.onExitPressed?.call();
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _HudIconButton extends StatelessWidget {
  const _HudIconButton({
    required this.assetPath,
    required this.tooltip,
    required this.onTap,
  });

  final String assetPath;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: Image.asset(
          assetPath,
          width: 44,
          height: 44,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}

class _CompactVolumeSlider extends StatelessWidget {
  const _CompactVolumeSlider({
    required this.value,
    required this.enabled,
    required this.onChanged,
  });

  final double value;
  final bool enabled;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 96,
      height: 30,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: UnoTheme.panelDarkBlue.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white54, width: 1.5),
      ),
      child: SliderTheme(
        data: SliderTheme.of(context).copyWith(
          trackHeight: 3,
          thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
          overlayShape: const RoundSliderOverlayShape(overlayRadius: 10),
          activeTrackColor: enabled ? UnoTheme.highlightOrange : Colors.white38,
          inactiveTrackColor: Colors.white24,
          thumbColor: Colors.white,
        ),
        child: Slider(
          value: value,
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class _HintToggleRow extends StatelessWidget {
  const _HintToggleRow({
    required this.enabled,
    required this.onTap,
  });

  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      toggled: enabled,
      label: enabled ? 'Disable Hints' : 'Enable Hints',
      child: GestureDetector(
        key: const ValueKey('settings_hint_button'),
        onTap: onTap,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 30,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: UnoTheme.panelDarkBlue.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                  color: enabled ? UnoTheme.highlightOrange : Colors.white54,
                  width: 1.5,
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                enabled ? 'HINT ON' : 'HINT OFF',
                maxLines: 1,
                style: UnoTheme.textStyle(
                  fontSize: 13,
                  color: enabled ? Colors.white : Colors.white60,
                ),
              ),
            ),
            const SizedBox(width: 6),
            SizedBox(
              width: 44,
              height: 44,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CustomPaint(
                    size: const Size(44, 44),
                    painter: const _HudDiscPainter(),
                  ),
                  Icon(
                    enabled
                        ? Icons.lightbulb_rounded
                        : Icons.lightbulb_outline_rounded,
                    size: 22,
                    color: enabled ? UnoTheme.highlightOrange : Colors.white70,
                  ),
                  if (!enabled)
                    Transform.rotate(
                      angle: -0.785398, // -45 deg slash matching muted icons
                      child: Container(
                        width: 24,
                        height: 2.5,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HudDiscPainter extends CustomPainter {
  const _HudDiscPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    canvas.drawCircle(center, radius - 0.5, Paint()..color = Colors.white);
    canvas.drawCircle(
      center,
      radius - 3.5,
      Paint()..color = const Color(0xFF062758),
    );

    final innerRect = Rect.fromCircle(center: center, radius: radius - 5.0);
    canvas.save();
    canvas.clipPath(Path()..addOval(innerRect));
    canvas.drawRect(
      innerRect,
      Paint()..color = const Color(0xFF0A4086),
    );
    final upperLeft = Path()
      ..moveTo(innerRect.left, innerRect.top)
      ..lineTo(innerRect.right, innerRect.top)
      ..lineTo(innerRect.left, innerRect.bottom)
      ..close();
    canvas.drawPath(upperLeft, Paint()..color = const Color(0xFF1265C4));
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _HudDiscPainter oldDelegate) => false;
}
