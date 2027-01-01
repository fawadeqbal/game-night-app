import 'package:game_night/features/play/play_game.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// The table for the move after [move], when more are waiting to be shown.
///
/// Cards don't lie still: the next one is played on the table as the last one
/// left it. On a board the move itself says everything.
RoomSnapshot tableAfter(PlayGame game, RoomSnapshot shown, RoomEvent move) {
  final engine = game.engine;
  return engine is CardEngine<GameState, Object?>
      ? engine.after(shown, move) ?? shown
      : shown;
}
