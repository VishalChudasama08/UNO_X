import 'package:flutter/material.dart';

import '../settings/app_settings.dart';
import '../settings/settings_controller.dart';
import '../theme/uno_x_theme.dart';

/// Settings screen managing persisted local toggles (music, SFX, vibration,
/// animations / reduced-motion, and table theme).
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.controller});

  final SettingsController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final s = controller.settings;
        final bg = UnoXTheme.tableBackground(s.tableTheme);
        final panel = UnoXTheme.surfacePanel(s.tableTheme);

        return Scaffold(
          backgroundColor: bg,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            title: const Text('Settings'),
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              children: [
                _SettingsCard(
                  color: panel,
                  child: Column(
                    children: [
                      SwitchListTile(
                        key: const ValueKey('settings_music_switch'),
                        title: const Text('Background Music'),
                        subtitle: const Text(
                          'Toggle table music (placeholder hook ready for audio assets)',
                        ),
                        value: s.musicEnabled,
                        onChanged: controller.setMusicEnabled,
                      ),
                      const Divider(height: 1, color: Colors.white12),
                      SwitchListTile(
                        key: const ValueKey('settings_sfx_switch'),
                        title: const Text('Sound Effects'),
                        subtitle: const Text(
                          'Tactile card & action sound cues',
                        ),
                        value: s.sfxEnabled,
                        onChanged: controller.setSfxEnabled,
                      ),
                      const Divider(height: 1, color: Colors.white12),
                      SwitchListTile(
                        key: const ValueKey('settings_vibration_switch'),
                        title: const Text('Vibration / Haptics'),
                        subtitle: const Text(
                          'Subtle feedback for selection, play, and alerts',
                        ),
                        value: s.vibrationEnabled,
                        onChanged: controller.setVibrationEnabled,
                      ),
                      const Divider(height: 1, color: Colors.white12),
                      SwitchListTile(
                        key: const ValueKey('settings_animations_switch'),
                        title: const Text('Animations'),
                        subtitle: const Text(
                          'Turn off for Reduced-Motion mode (all feedback preserved)',
                        ),
                        value: s.animationsEnabled,
                        onChanged: controller.setAnimationsEnabled,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                _SettingsCard(
                  color: panel,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Table Theme',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 10,
                          runSpacing: 8,
                          children: [
                            for (final theme in AppTableTheme.values)
                              ChoiceChip(
                                key: ValueKey('theme_chip_${theme.name}'),
                                label: Text(theme.displayName),
                                selected: s.tableTheme == theme,
                                onSelected: (_) =>
                                    controller.setTableTheme(theme),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.color, required this.child});

  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Colors.white12),
      ),
      child: child,
    );
  }
}
