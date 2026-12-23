import 'dart:math';

import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/src/carrom/carrom_board.dart';
import 'package:gn_game_engines/src/carrom/carrom_brain.dart';
import 'package:gn_game_engines/src/carrom/carrom_game.dart';
import 'package:gn_game_engines/src/carrom/carrom_physics.dart';
import 'package:gn_game_engines/src/carrom/carrom_state.dart';
import 'package:gn_game_engines/src/game_engine.dart';

/// "What would the computer shoot here?" as plain maps, for asking it on
/// another thread where only JSON gets across, such as a browser's worker.
abstract final class CarromQuestion {
  static Map<String, Object?> ask(
    CarromState state, {
    required int seed,
    required BotLevel level,
  }) => {
    'game': state.game.toMap(),
    'pieces': CarromBoard.writePieces(state.pieces),
    'seats': [...state.order],
    'turn': state.turn,
    'seed': seed,
    'level': level.name,
  };

  /// The shot, as [CarromShot.toMap] has it. The same one that
  /// `CarromEngine.choose` takes with a `Random` of the same seed.
  static Map<String, Object?> answer(Map<String, Object?> question) =>
      CarromBrain(
        CarromState(
          // How long a turn takes and the like, which no shot depends on.
          rules: const CarromRules(),
          game: CarromGame.fromMap((question['game']! as Map).cast()),
          pieces: CarromBoard.readPieces(question['pieces']),
          seats: [
            for (final seat in question['seats']! as List<Object?>)
              CarromSeat(seat: (seat! as num).toInt()),
          ],
          turn: (question['turn']! as num).toInt(),
        ),
        Random((question['seed']! as num).toInt()),
        BotLevel.values.byName(question['level']! as String),
      ).choose().toMap();
}
