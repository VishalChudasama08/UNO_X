import '../deck/deck_builder.dart';
import '../models/game_phase.dart';
import '../models/game_state.dart';
import '../models/uno_card.dart';

/// Result of verifying [GameState] invariants.
class InvariantCheckResult {
  const InvariantCheckResult({required this.violations});

  final List<String> violations;

  bool get isValid => violations.isEmpty;
}

/// Validates structural and rule invariants of a [GameState] snapshot.
///
/// Intended for automated tests and debug verification without adding runtime
/// overhead to every production frame.
class GameInvariants {
  const GameInvariants._();

  /// Checks all core invariants on [state] and returns any violations found.
  static InvariantCheckResult check(GameState state) {
    final violations = <String>[];

    // 1. Physical card conservation & uniqueness (exact 116 cards).
    final allCards = <UnoCard>[
      ...state.drawPile,
      ...state.discardPile,
      for (final player in state.players) ...player.hand,
      if (state.pendingLastChanceCard != null) state.pendingLastChanceCard!,
    ];

    if (allCards.length != DeckBuilder.expectedTotalCards) {
      violations.add(
        'Card count mismatch: expected ${DeckBuilder.expectedTotalCards}, '
        'found ${allCards.length}.',
      );
    }

    final seenIds = <String>{};
    for (final card in allCards) {
      if (!seenIds.add(card.id)) {
        violations.add('Duplicate card instance ID in state: ${card.id}.');
      }
    }

    // 2. Discard pile must never be empty after setup.
    if (state.discardPile.isEmpty) {
      violations.add('Discard pile must not be empty.');
    }

    // 3. Finished player invariants.
    final seenPositions = <int>{};
    for (final player in state.players) {
      if (player.isFinished) {
        if (player.hand.isNotEmpty) {
          violations.add(
            'Finished player ${player.id} still holds ${player.hand.length} cards.',
          );
        }
        final pos = player.finishingPosition!;
        if (!seenPositions.add(pos)) {
          violations.add('Duplicate finishing position $pos.');
        }
        if (!state.finishedOrder.contains(player.id)) {
          violations.add(
            'Finished player ${player.id} missing from finishedOrder.',
          );
        }
      } else {
        if (state.finishedOrder.contains(player.id)) {
          violations.add(
            'Active player ${player.id} is listed in finishedOrder.',
          );
        }
      }
    }

    if (state.finishedOrder.length != seenPositions.length) {
      violations.add(
        'finishedOrder length (${state.finishedOrder.length}) does not match '
        'finished players count (${seenPositions.length}).',
      );
    }

    for (var i = 0; i < state.finishedOrder.length; i++) {
      final pid = state.finishedOrder[i];
      final p = state.playerById(pid);
      if (p == null || p.finishingPosition != i + 1) {
        violations.add(
          'Finished player "$pid" expected position ${i + 1}, '
          'found ${p?.finishingPosition}.',
        );
      }
    }

    if (state.stateRevision < 0) {
      violations.add(
        'stateRevision must be non-negative, got ${state.stateRevision}.',
      );
    }

    // 4. Current player & phase consistency.
    if (state.phase == GamePhase.roundComplete) {
      violations.add('roundComplete is invalid for UNO-X state invariants.');
    } else if (state.phase == GamePhase.gameComplete) {
      if (state.currentPlayerId != null) {
        violations.add('currentPlayerId must be null when game is complete.');
      }
      if (state.activePlayers.isNotEmpty) {
        violations.add('No active players may remain when game is complete.');
      }
    } else {
      final pid = state.currentPlayerId;
      if (pid == null) {
        violations.add(
          'currentPlayerId must not be null while game is in ${state.phase.name}.',
        );
      } else {
        final current = state.playerById(pid);
        if (current == null) {
          violations.add('currentPlayerId "$pid" does not match any player.');
        } else if (current.isFinished &&
            state.phase != GamePhase.awaitingWildColour) {
          // Only exception: a player who just emptied their hand with Wild/+4
          // must still select the Wild colour before leaving rotation.
          violations.add(
            'Finished player "$pid" cannot be currentPlayer in ${state.phase.name}.',
          );
        }
      }
    }

    // 5. Pending penalty invariants.
    if (state.phase == GamePhase.awaitingPlusTwoDecision ||
        state.phase == GamePhase.awaitingLastChancePlusTwoDecision) {
      if (state.pendingPlusTwoPenalty <= 0 ||
          state.pendingPlusTwoPenalty % 2 != 0) {
        violations.add(
          'pendingPlusTwoPenalty must be a positive multiple of 2 in '
          '${state.phase.name}, got ${state.pendingPlusTwoPenalty}.',
        );
      }
    } else if (state.pendingPlusTwoPenalty != 0) {
      violations.add(
        'pendingPlusTwoPenalty must be 0 in ${state.phase.name}, '
        'got ${state.pendingPlusTwoPenalty}.',
      );
    }

    if (state.phase == GamePhase.awaitingNormalDrawDecision &&
        state.pendingNormalDrawnCardId == null) {
      violations.add(
        'pendingNormalDrawnCardId must be set in awaitingNormalDrawDecision.',
      );
    }

    if (state.phase == GamePhase.awaitingLastChancePlusTwoDecision &&
        state.pendingLastChanceCard == null) {
      violations.add(
        'pendingLastChanceCard must be set in awaitingLastChancePlusTwoDecision.',
      );
    }

    if (state.phase != GamePhase.awaitingWildColour &&
        state.pendingWildDrawFour) {
      violations.add(
        'pendingWildDrawFour cannot be true outside awaitingWildColour.',
      );
    }

    return InvariantCheckResult(
      violations: List<String>.unmodifiable(violations),
    );
  }
}
