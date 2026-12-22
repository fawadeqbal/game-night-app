import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// All it takes to work out a move.
typedef Thought = ({
  GameEngine<GameState, Object?> engine,
  GameState state,
  BotLevel level,
  int seed,
});

/// The computer's move.
Object? think(Thought thought) => thought.engine.choose(
  thought.state,
  Random(thought.seed),
  level: thought.level,
);

/// [think] away from the screen, which would stand still for a moment
/// otherwise.
Future<Object?> thinkApart(Thought thought) => compute(think, thought);
