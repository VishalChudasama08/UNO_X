import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../cpu/uno_x_cpu.dart';
import '../../engine/uno_x_engine.dart';
import '../controllers/match_setup_config.dart';
import '../settings/app_settings.dart';
import '../theme/table_backdrop.dart';
import '../theme/uno_x_theme.dart';

/// Combined Game Setup & CPU Setup screen:
/// - Total players: 2, 3, or 4 (1 Human + 1–3 CPUs)
/// - CPU difficulty mode: Manual per-CPU, Balanced Random, or Custom %
/// - Never alters custom percentages silently and blocks start on invalid totals
/// - Retains preselected settings when returning via Play Again
class GameSetupScreen extends StatefulWidget {
  const GameSetupScreen({
    super.key,
    required this.tableTheme,
    required this.initialConfig,
    required this.onStartMatch,
  });

  final AppTableTheme tableTheme;
  final MatchSetupConfig initialConfig;
  final ValueChanged<MatchSetupConfig> onStartMatch;

  @override
  State<GameSetupScreen> createState() => _GameSetupScreenState();
}

class _GameSetupScreenState extends State<GameSetupScreen> {
  late GameMode _gameMode;
  late int _classicGoalPoints;
  late int _totalPlayers;
  late CpuSetupModeChoice _cpuMode;
  late Map<String, CpuDifficulty> _manualDifficulties;
  late TextEditingController _easyCtrl;
  late TextEditingController _medCtrl;
  late TextEditingController _hardCtrl;

  @override
  void initState() {
    super.initState();
    _gameMode = widget.initialConfig.mode;
    _classicGoalPoints = widget.initialConfig.classicGoalPoints;
    _totalPlayers = widget.initialConfig.totalPlayers;
    _cpuMode = widget.initialConfig.cpuSetupMode;
    _manualDifficulties = Map<String, CpuDifficulty>.from(
      widget.initialConfig.manualDifficulties,
    );
    _easyCtrl = TextEditingController(
      text: '${widget.initialConfig.easyPercent}',
    );
    _medCtrl = TextEditingController(
      text: '${widget.initialConfig.mediumPercent}',
    );
    _hardCtrl = TextEditingController(
      text: '${widget.initialConfig.hardPercent}',
    );
  }

  @override
  void dispose() {
    _easyCtrl.dispose();
    _medCtrl.dispose();
    _hardCtrl.dispose();
    super.dispose();
  }

  int? _parsePercent(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return null;
    return int.tryParse(trimmed);
  }

  MatchSetupConfig? _buildConfigIfValid() {
    final easy = _parsePercent(_easyCtrl.text);
    final med = _parsePercent(_medCtrl.text);
    final hard = _parsePercent(_hardCtrl.text);

    if (_cpuMode == CpuSetupModeChoice.customDistribution) {
      if (easy == null || med == null || hard == null) return null;
      if (easy < 0 || med < 0 || hard < 0) return null;
      if (easy > 100 || med > 100 || hard > 100) return null;
      if (easy + med + hard != 100) return null;
    }

    return MatchSetupConfig(
      modeConfig: _gameMode == GameMode.classic
          ? GameModeConfig.classic(goalPoints: _classicGoalPoints)
          : const GameModeConfig.unoX(),
      totalPlayers: _totalPlayers,
      cpuSetupMode: _cpuMode,
      manualDifficulties: _manualDifficulties,
      easyPercent: easy ?? widget.initialConfig.easyPercent,
      mediumPercent: med ?? widget.initialConfig.mediumPercent,
      hardPercent: hard ?? widget.initialConfig.hardPercent,
    );
  }

  String? _customValidationMessage() {
    if (_cpuMode != CpuSetupModeChoice.customDistribution) return null;
    final e = _parsePercent(_easyCtrl.text);
    final m = _parsePercent(_medCtrl.text);
    final h = _parsePercent(_hardCtrl.text);
    if (e == null || m == null || h == null) {
      return 'Enter whole percentages (0–100) for Easy, Medium, and Hard.';
    }
    if (e < 0 || m < 0 || h < 0 || e > 100 || m > 100 || h > 100) {
      return 'Each percentage must be between 0% and 100%.';
    }
    final total = e + m + h;
    if (total != 100) {
      return 'Total is $total%. Percentages must equal 100% before starting.';
    }
    return null;
  }

  int _computedTotal() {
    final e = _parsePercent(_easyCtrl.text) ?? 0;
    final m = _parsePercent(_medCtrl.text) ?? 0;
    final h = _parsePercent(_hardCtrl.text) ?? 0;
    return e + m + h;
  }

  @override
  Widget build(BuildContext context) {
    final bg = UnoXTheme.tableBackground(widget.tableTheme);
    final panel = UnoXTheme.surfacePanel(widget.tableTheme);
    final config = _buildConfigIfValid();
    final validationError = _customValidationMessage();

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Match & CPU Setup'),
      ),
      body: TableBackdrop(
        tableTheme: widget.tableTheme,
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 600) {
                return _buildPortraitLayout(
                  panel: panel,
                  config: config,
                  validationError: validationError,
                );
              }
              return _buildLandscapeLayout(
                panel: panel,
                config: config,
                validationError: validationError,
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildPortraitLayout({
    required Color panel,
    required MatchSetupConfig? config,
    required String? validationError,
  }) {
    Widget panelCard({required Widget child}) => Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: panel.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: UnoXTheme.panelBorderLight.withValues(alpha: 0.42),
          width: 1.4,
        ),
      ),
      child: child,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                panelCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Game Mode',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: UnoXTheme.accentGold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _ModeChoiceCard(
                              cardKey: const ValueKey('mode_classic_chip'),
                              title: 'Classic UNO',
                              subtitle: '108 cards • Point goal',
                              selected: _gameMode == GameMode.classic,
                              onTap: () =>
                                  setState(() => _gameMode = GameMode.classic),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _ModeChoiceCard(
                              cardKey: const ValueKey('mode_unox_chip'),
                              title: 'UNO X Custom',
                              subtitle: '116 cards • +2 Stack',
                              selected: _gameMode == GameMode.unoX,
                              onTap: () =>
                                  setState(() => _gameMode = GameMode.unoX),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _gameMode.tagline,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: UnoXTheme.textSecondary,
                        ),
                      ),
                      if (_gameMode == GameMode.classic) ...[
                        const SizedBox(height: 12),
                        const Text(
                          'Target Score (Classic)',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: UnoXTheme.accentGold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            for (final pts
                                in GameModeConfig.allowedClassicGoalPoints)
                              ChoiceChip(
                                key: ValueKey('classic_goal_$pts'),
                                label: Text('$pts pts'),
                                selected: _classicGoalPoints == pts,
                                onSelected: (_) =>
                                    setState(() => _classicGoalPoints = pts),
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                panelCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Players (You + CPUs)',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: UnoXTheme.accentGold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final count in [2, 3, 4])
                            ChoiceChip(
                              key: ValueKey('player_count_$count'),
                              label: Text(
                                '$count Players (${count - 1} CPU${count - 1 == 1 ? '' : 's'})',
                              ),
                              selected: _totalPlayers == count,
                              onSelected: (_) =>
                                  setState(() => _totalPlayers = count),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'CPU Difficulty Mode',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: UnoXTheme.accentGold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          ChoiceChip(
                            key: const ValueKey('cpu_mode_manual'),
                            label: const Text('Manual'),
                            selected: _cpuMode == CpuSetupModeChoice.manual,
                            onSelected: (_) => setState(
                              () => _cpuMode = CpuSetupModeChoice.manual,
                            ),
                          ),
                          ChoiceChip(
                            key: const ValueKey('cpu_mode_balanced'),
                            label: const Text('Balanced Random'),
                            selected:
                                _cpuMode == CpuSetupModeChoice.balancedRandom,
                            onSelected: (_) => setState(
                              () =>
                                  _cpuMode = CpuSetupModeChoice.balancedRandom,
                            ),
                          ),
                          ChoiceChip(
                            key: const ValueKey('cpu_mode_custom'),
                            label: const Text('Custom %'),
                            selected:
                                _cpuMode ==
                                CpuSetupModeChoice.customDistribution,
                            onSelected: (_) => setState(
                              () => _cpuMode =
                                  CpuSetupModeChoice.customDistribution,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _buildModeDetails(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (validationError != null) ...[
                Text(
                  validationError,
                  key: const ValueKey('custom_dist_error_text'),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFFF8A80),
                  ),
                ),
                const SizedBox(height: 6),
              ],
              ElevatedButton.icon(
                key: const ValueKey('start_match_button'),
                onPressed: config != null
                    ? () => widget.onStartMatch(config)
                    : null,
                icon: const Icon(Icons.play_arrow_rounded),
                label: const Text(
                  'Start Match',
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLandscapeLayout({
    required Color panel,
    required MatchSetupConfig? config,
    required String? validationError,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
              // Compact Mode & Classic Target Score strip (fits within 844x390
              // without horizontal overflow or pushing left-column chips offscreen)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                margin: const EdgeInsets.only(bottom: 6),
                decoration: BoxDecoration(
                  color: panel,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white12),
                ),
                child: Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const Text(
                      'Mode:',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: UnoXTheme.accentGold,
                      ),
                    ),
                    ChoiceChip(
                      key: const ValueKey('mode_classic_chip'),
                      label: const Text('Classic UNO', style: TextStyle(fontSize: 12)),
                      labelPadding: const EdgeInsets.symmetric(horizontal: 6),
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.compact,
                      selected: _gameMode == GameMode.classic,
                      onSelected: (_) =>
                          setState(() => _gameMode = GameMode.classic),
                    ),
                    ChoiceChip(
                      key: const ValueKey('mode_unox_chip'),
                      label: const Text('UNO X Custom', style: TextStyle(fontSize: 12)),
                      labelPadding: const EdgeInsets.symmetric(horizontal: 6),
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.compact,
                      selected: _gameMode == GameMode.unoX,
                      onSelected: (_) =>
                          setState(() => _gameMode = GameMode.unoX),
                    ),
                    if (_gameMode == GameMode.classic) ...[
                      const SizedBox(width: 8),
                      const Text(
                        'Goal:',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: UnoXTheme.accentGold,
                        ),
                      ),
                      for (final pts
                          in GameModeConfig.allowedClassicGoalPoints)
                        ChoiceChip(
                          key: ValueKey('classic_goal_$pts'),
                          label: Text('$pts', style: const TextStyle(fontSize: 11.5)),
                          labelPadding: const EdgeInsets.symmetric(horizontal: 6),
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                          visualDensity: VisualDensity.compact,
                          selected: _classicGoalPoints == pts,
                          onSelected: (_) =>
                              setState(() => _classicGoalPoints = pts),
                        ),
                    ] else
                      Padding(
                        padding: const EdgeInsets.only(left: 6),
                        child: Text(
                          _gameMode.tagline,
                          style: const TextStyle(
                            fontSize: 11,
                            color: UnoXTheme.textSecondary,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Left column: Player count & Assignment Mode
                    Expanded(
                      flex: 5,
                      child: SingleChildScrollView(
                        child: Container(
                          padding: const EdgeInsets.all(11),
                          decoration: BoxDecoration(
                            color: panel,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.white12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Players (You + CPUs)',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w800,
                                  color: UnoXTheme.accentGold,
                                ),
                              ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            for (final count in [2, 3, 4])
                              ChoiceChip(
                                key: ValueKey('player_count_$count'),
                                materialTapTargetSize:
                                    MaterialTapTargetSize.shrinkWrap,
                                visualDensity: VisualDensity.compact,
                                label: Text(
                                  '$count Players (${count - 1} CPU${count - 1 == 1 ? '' : 's'})',
                                ),
                                selected: _totalPlayers == count,
                                onSelected: (_) =>
                                    setState(() => _totalPlayers = count),
                              ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'CPU Difficulty Mode',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: UnoXTheme.accentGold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            ChoiceChip(
                              key: const ValueKey('cpu_mode_manual'),
                              materialTapTargetSize:
                                  MaterialTapTargetSize.shrinkWrap,
                              visualDensity: VisualDensity.compact,
                              label: const Text('Manual'),
                              selected: _cpuMode == CpuSetupModeChoice.manual,
                              onSelected: (_) => setState(
                                () => _cpuMode = CpuSetupModeChoice.manual,
                              ),
                            ),
                            ChoiceChip(
                              key: const ValueKey('cpu_mode_balanced'),
                              label: const Text('Balanced Random'),
                              selected:
                                  _cpuMode == CpuSetupModeChoice.balancedRandom,
                              onSelected: (_) => setState(
                                () => _cpuMode =
                                    CpuSetupModeChoice.balancedRandom,
                              ),
                            ),
                            ChoiceChip(
                              key: const ValueKey('cpu_mode_custom'),
                              label: const Text('Custom %'),
                              selected:
                                  _cpuMode ==
                                  CpuSetupModeChoice.customDistribution,
                              onSelected: (_) => setState(
                                () => _cpuMode =
                                    CpuSetupModeChoice.customDistribution,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'CPU difficulty is hidden once the match begins.',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: UnoXTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              // Right column: Mode-specific CPU Setup + Start Match button
              Expanded(
                flex: 6,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: panel,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.white12),
                          ),
                          child: _buildModeDetails(),
                        ),
                      ),
                    ),
                    if (validationError != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        validationError,
                        key: const ValueKey('custom_dist_error_text'),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFFF8A80),
                        ),
                      ),
                    ],
                    const SizedBox(height: 10),
                    ElevatedButton.icon(
                      key: const ValueKey('start_match_button'),
                      onPressed: config != null
                          ? () => widget.onStartMatch(config)
                          : null,
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: const Text(
                        'Start Match',
                        style: TextStyle(fontSize: 15),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
            ],
          ),
        );
  }

  Widget _buildModeDetails() {
    switch (_cpuMode) {
      case CpuSetupModeChoice.manual:
        final cpuCount = _totalPlayers - 1;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Per-CPU Difficulty',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 10),
            for (var i = 1; i <= cpuCount; i++) ...[
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    SizedBox(
                      width: 62,
                      child: Text(
                        'CPU $i',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Wrap(
                        spacing: 6,
                        children: [
                          for (final diff in CpuDifficulty.values)
                            ChoiceChip(
                              key: ValueKey('manual_cpu_${i}_${diff.name}'),
                              label: Text(
                                diff.name[0].toUpperCase() +
                                    diff.name.substring(1),
                              ),
                              selected:
                                  (_manualDifficulties['cpu_$i'] ??
                                      CpuDifficulty.medium) ==
                                  diff,
                              onSelected: (_) {
                                setState(() {
                                  _manualDifficulties['cpu_$i'] = diff;
                                });
                              },
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        );

      case CpuSetupModeChoice.balancedRandom:
        return const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Balanced Random Assignment',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Each CPU independently receives Easy (33.33%), Medium (33.33%), or Hard (33.34%) before the match starts.\n\nNo group quota is enforced — all CPUs may roll the same or mixed difficulties, freshly randomized each match.',
              style: TextStyle(
                fontSize: 12.5,
                color: UnoXTheme.textSecondary,
                height: 1.4,
              ),
            ),
          ],
        );

      case CpuSetupModeChoice.customDistribution:
        final total = _computedTotal();
        final isValidTotal = _customValidationMessage() == null;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Flexible(
                  child: Text(
                    'Custom Probability (%)',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Total: $total%',
                  key: const ValueKey('custom_dist_total_text'),
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: isValidTotal
                        ? UnoXTheme.cardGreen
                        : const Color(0xFFFF8A80),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _PercentField(
                    fieldKey: const ValueKey('custom_easy_input'),
                    label: 'Easy %',
                    controller: _easyCtrl,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _PercentField(
                    fieldKey: const ValueKey('custom_medium_input'),
                    label: 'Medium %',
                    controller: _medCtrl,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _PercentField(
                    fieldKey: const ValueKey('custom_hard_input'),
                    label: 'Hard %',
                    controller: _hardCtrl,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            const Text(
              'Applies independently to each CPU seat. Percentages are never silently altered.',
              style: TextStyle(fontSize: 11.5, color: UnoXTheme.textSecondary),
            ),
          ],
        );
    }
  }
}

class _PercentField extends StatelessWidget {
  const _PercentField({
    required this.fieldKey,
    required this.label,
    required this.controller,
    required this.onChanged,
  });

  final Key fieldKey;
  final String label;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      key: fieldKey,
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        isDense: true,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}

class _ModeChoiceCard extends StatelessWidget {
  const _ModeChoiceCard({
    required this.cardKey,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final Key cardKey;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: cardKey,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: selected
              ? UnoXTheme.accentGold.withValues(alpha: 0.22)
              : Colors.black.withValues(alpha: 0.26),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? UnoXTheme.accentGold : Colors.white24,
            width: selected ? 2.0 : 1.1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w900,
                      color: selected ? UnoXTheme.accentGold : Colors.white,
                    ),
                  ),
                ),
                if (selected)
                  const Icon(
                    Icons.check_circle_rounded,
                    size: 16,
                    color: UnoXTheme.accentGold,
                  ),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 11,
                color: UnoXTheme.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
