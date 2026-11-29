import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../cpu/uno_x_cpu.dart';
import '../controllers/match_setup_config.dart';
import '../settings/app_settings.dart';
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
  late int _totalPlayers;
  late CpuSetupModeChoice _cpuMode;
  late Map<String, CpuDifficulty> _manualDifficulties;
  late TextEditingController _easyCtrl;
  late TextEditingController _medCtrl;
  late TextEditingController _hardCtrl;

  @override
  void initState() {
    super.initState();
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
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Left column: Player count & Assignment Mode
              Expanded(
                flex: 5,
                child: SingleChildScrollView(
                  child: Container(
                    padding: const EdgeInsets.all(14),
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
                        const SizedBox(height: 14),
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
