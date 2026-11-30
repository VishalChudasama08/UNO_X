/// Pure Dart UNO X game engine and domain model library.
///
/// This library has zero dependencies on `package:flutter/...` and serves as the
/// single source of truth for game rules, state transitions, and domain events.
library;

export 'abstractions/first_player_policy.dart';
export 'abstractions/game_clock.dart';
export 'abstractions/insufficient_cards_policy.dart';
export 'abstractions/random_source.dart';
export 'actions/action_result.dart';
export 'actions/game_action.dart';
export 'deck/deck_builder.dart';
export 'events/game_event.dart';
export 'game_engine.dart';
export 'mode/game_mode.dart';
export 'mode/game_mode_config.dart';
export 'mode/session_engine.dart';
export 'classic/classic_deck_builder.dart';
export 'classic/classic_game_engine.dart';
export 'classic/classic_scoring.dart';
export 'models/card_colour.dart';
export 'models/card_type.dart';
export 'models/game_config.dart';
export 'models/game_phase.dart';
export 'models/game_state.dart';
export 'models/player.dart';
export 'models/turn_direction.dart';
export 'models/uno_card.dart';
export 'rules/card_matcher.dart';
export 'rules/draw_pile_manager.dart';
export 'rules/game_invariants.dart';
export 'rules/turn_manager.dart';
