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
    this.onExitPressed,
  });

  final AudioService audioService;
  final bool inGame;
  final VoidCallback? onExitPressed;

  @override
  State<SettingsHud> createState() => _SettingsHudState();
}

class _SettingsHudState extends State<SettingsHud> {
  bool _open = false;

  void _toggleDrawer() {
    widget.audioService.playSfx(GameSound.button);
    setState(() => _open = !_open);
  }

  @override
  Widget build(BuildContext context) {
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
            if (_open) ...[
              const SizedBox(height: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _CompactVolumeSlider(
                    value: widget.audioService.sfxVolume,
                    enabled: sfxEnabled,
                    onChanged: (v) => widget.audioService.setSfxVolume(v),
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
              const SizedBox(height: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _CompactVolumeSlider(
                    value: widget.audioService.musicVolume,
                    enabled: musicEnabled,
                    onChanged: (v) => widget.audioService.setMusicVolume(v),
                  ),
                  const SizedBox(width: 6),
                  _HudIconButton(
                    assetPath: musicEnabled
                        ? 'assets/images/button_music_off.png'
                        : 'assets/images/button_music_on.png',
                    tooltip: musicEnabled ? 'Mute Music' : 'Unmute Music',
                    onTap: () {
                      widget.audioService.toggleMusic();
                    },
                  ),
                ],
              ),
              if (widget.inGame) ...[
                const SizedBox(height: 8),
                _HudIconButton(
                  assetPath: 'assets/images/button_exit.png',
                  tooltip: 'Exit Game',
                  onTap: () {
                    widget.audioService.playSfx(GameSound.button);
                    setState(() => _open = false);
                    widget.onExitPressed?.call();
                  },
                ),
              ],
            ],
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
