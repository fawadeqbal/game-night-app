import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// The cell whoever plays on this phone just marked, until the referee tells
/// it back. The board and the bar under it both go by it.
final ticTacToeHandProvider = NotifierProvider.autoDispose<TicTacToeHand, int?>(
  TicTacToeHand.new,
);

final class TicTacToeHand extends Notifier<int?> {
  /// The position it is for. On any other there is none.
  (int, int)? _at;

  static (int, int) _placeOf(PlayTable table, TicTacToeState state) =>
      (table.view.room.round, state.position.made);

  @override
  int? build() => null;

  int? on(PlayTable table, TicTacToeState state) =>
      _at == _placeOf(table, state) && state.turn != null ? this.state : null;

  void mark(PlayTable table, TicTacToeState state, int cell) {
    _at = _placeOf(table, state);
    this.state = cell;
  }

  void clear() => state = null;
}
