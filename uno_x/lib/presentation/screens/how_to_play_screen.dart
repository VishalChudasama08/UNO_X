import 'package:flutter/material.dart';

import '../../engine/uno_x_engine.dart';
import '../settings/app_settings.dart';
import '../theme/uno_x_theme.dart';

/// Structured, scrollable guide covering both UNO-X Custom and Classic UNO rules.
class HowToPlayScreen extends StatefulWidget {
  const HowToPlayScreen({super.key, required this.tableTheme});

  final AppTableTheme tableTheme;

  @override
  State<HowToPlayScreen> createState() => _HowToPlayScreenState();
}

class _HowToPlayScreenState extends State<HowToPlayScreen> {
  GameMode _selectedMode = GameMode.unoX;

  @override
  Widget build(BuildContext context) {
    final bg = UnoXTheme.tableBackground(widget.tableTheme);
    final panel = UnoXTheme.surfacePanel(widget.tableTheme);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('How to Play UNO X'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ChoiceChip(
                  key: const ValueKey('howto_unox_tab'),
                  label: const Text('UNO X Custom'),
                  selected: _selectedMode == GameMode.unoX,
                  onSelected: (_) =>
                      setState(() => _selectedMode = GameMode.unoX),
                ),
                const SizedBox(width: 6),
                ChoiceChip(
                  key: const ValueKey('howto_classic_tab'),
                  label: const Text('Classic UNO'),
                  selected: _selectedMode == GameMode.classic,
                  onSelected: (_) =>
                      setState(() => _selectedMode = GameMode.classic),
                ),
              ],
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: _selectedMode == GameMode.unoX
            ? ListView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                children: [
                  _RuleSection(
                    panelColor: panel,
                    title: '1. Objective & Finishing Order',
                    bullets: const [
                      'Play with 2–4 players (1 Human + 1–3 CPUs). Everyone starts with 7 cards from the 116-card deck.',
                      'There are NO points. Players are ranked 1st, 2nd, 3rd, and 4th in the order they empty their hands.',
                      'The first finisher leaves active play and remaining players continue. If you finish while CPUs remain, choose WATCH (spectator mode) or LEAVE.',
                    ],
                  ),
                  _RuleSection(
                    panelColor: panel,
                    title: '2. Card Matching & One-Card-Per-Turn',
                    bullets: const [
                      'Match the current active colour OR the number / action symbol on top of the discard pile (or play a Wild / Wild +4).',
                      'Play at most ONE card per turn. Effects that give another turn start a separate new turn.',
                      'Tap a card once to select it, then tap it again or swipe upward to play. Horizontal swipes change selection safely.',
                    ],
                  ),
                  _RuleSection(
                    panelColor: panel,
                    title: '3. Normal Draw Rules (Two Distinct Cases)',
                    bullets: const [
                      'Case A (No playable card): Draw 1 card. If it is playable, you may play ONLY that newly drawn card immediately or keep it and end your turn.',
                      'Case B (Playable card held, but you choose to draw): Draw 1 card, keep it, and end your turn immediately — no card may be played that turn.',
                    ],
                  ),
                  _RuleSection(
                    panelColor: panel,
                    title: '4. Wild & Strict Wild +4',
                    bullets: const [
                      'Ordinary Wild: Play anytime and pick Red, Green, Blue, or Yellow. No draw penalty and no skip.',
                      'Wild Draw Four (+4): Pick a colour. The next active player automatically draws 4 cards and is skipped — NO stacking, NO challenge, NO escape.',
                      'If your final card is +4, you receive your finishing rank immediately while the +4 penalty still applies to the next player.',
                    ],
                  ),
                  _RuleSection(
                    panelColor: panel,
                    title: '5. Flexible +2 Stacking & Last-Chance Draw',
                    bullets: const [
                      'Any colour +2 may stack on any other +2. Each +2 adds +2 to the accumulated penalty.',
                      'When challenged: (A) Play any +2 from hand to pass the stack, (B) Accept and draw the full accumulated penalty + skip, or (C) Take an optional Last-Chance Draw (1 card), even if you hold a +2.',
                      'Last-Chance Draw result: If NOT a +2, keep it AND draw the full penalty, then skip. If it IS a +2, choose PLAY (pass stack +2) or KEEP (keep the +2, draw the penalty, and skip).',
                    ],
                  ),
                  _RuleSection(
                    panelColor: panel,
                    title: '6. Skip, Reverse & Custom Skip Everyone',
                    bullets: const [
                      'Skip: Skips the next active player (grants another turn when only 2 active players remain).',
                      'Reverse: Flips turn direction. With 2 active players, Reverse behaves like Skip and gives you another turn.',
                      'Skip Everyone (8 cards, circular 1-arrow symbol): Skips EVERY other active player regardless of direction and grants you a separate new turn.',
                    ],
                  ),
                  _RuleSection(
                    panelColor: panel,
                    title: '7. UNO Declaration & Empty Draw Pile',
                    bullets: const [
                      'When you drop from 2 cards to 1, an internal ~2.5-second window opens with NO visible countdown. Tap the UNO button in time or receive 2 penalty cards.',
                      'CPUs automatically declare UNO at 1 card. Emptying your hand awards your rank immediately.',
                      'When the draw pile empties, the top discard card stays and all other discards shuffle into a new draw pile while preserving active colour, direction, and pending stacks.',
                    ],
                  ),
                ],
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                children: [
                  _RuleSection(
                    panelColor: panel,
                    title: '1. Classic 108-Card Deck & Goal Scoring',
                    bullets: const [
                      'Standard 108-card deck (no Skip Everyone cards). Each round ends immediately when the first player empties their hand.',
                      'The round winner scores all opponents’ remaining cards: Numbers 0–9 = face value, Skip/Reverse/+2 = 20 pts, Wild/Wild+4 = 50 pts.',
                      'Play multiple rounds until a player reaches the configured target score (100, 200, 300, 400, or 500 pts).',
                    ],
                  ),
                  _RuleSection(
                    panelColor: panel,
                    title: '2. Opening Discard Effects & Drawing',
                    bullets: const [
                      'Opening discard never starts with Wild +4. If the opening card is Skip, Reverse, Draw Two, or Wild, its effect applies to Player 1 before the first normal turn.',
                      'You may draw only when holding zero playable cards. If your newly drawn card is playable, you MUST play it immediately (no Keep/Pass).',
                    ],
                  ),
                  _RuleSection(
                    panelColor: panel,
                    title: '3. Action Cards, Wild +4 & UNO Window',
                    bullets: const [
                      'Wild +4 may be played anytime even if you hold another matching card. Next player draws 4 and is skipped.',
                      'Draw Two makes the next player draw 2 cards and lose their turn (no +2 stacking in Classic mode).',
                      'Tap UNO within 2 seconds when dropping to 1 card or draw 2 penalty cards.',
                    ],
                  ),
                ],
              ),
      ),
    );
  }
}

class _RuleSection extends StatelessWidget {
  const _RuleSection({
    required this.panelColor,
    required this.title,
    required this.bullets,
  });

  final Color panelColor;
  final String title;
  final List<String> bullets;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: panelColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: UnoXTheme.accentGold,
            ),
          ),
          const SizedBox(height: 6),
          for (final b in bullets)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('• ', style: TextStyle(color: Colors.white70)),
                  Expanded(
                    child: Text(
                      b,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: UnoXTheme.textPrimary,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
