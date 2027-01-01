import 'dart:math';

import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/src/game_engine.dart';

/// The rules of a game with cards that the others can't see.
///
/// A state holds what everyone at the table sees, and only those hands that
/// this phone may know. So the same moves can be followed by someone who
/// watches, and a replay never needs what nobody saw.
abstract interface class CardEngine<S extends GameState, M>
    implements GameEngine<S, M> {
  /// [state] with the cards given out, for a phone that is the referee.
  S deal(S state, Random random);
}

extension FollowedCards on CardEngine<GameState, Object?> {
  /// The table of [before] with [move] on it, as far as this phone can tell.
  /// Null when the move doesn't fit: the room has to be read again.
  RoomSnapshot? after(RoomSnapshot before, RoomEvent move) {
    final ready = before.copyWith(
      room: before.room.copyWith(turnSeat: move.seat),
    );
    try {
      final now = read(ready);
      final what = readMove(move.data);
      return what == null || !allows(now, what)
          ? null
          : write(play(now, what).state, ready).copyWith(lastMove: move);
    } on Object {
      return null;
    }
  }
}

/// Seats as they are stored: a list with one number for each of them.
List<int> countsOf(Object? json, int seats, {int fallback = 0}) {
  final list = json as List?;
  return [
    for (var seat = 0; seat < seats; seat++)
      list == null || seat >= list.length
          ? fallback
          : (list[seat] as num?)?.toInt() ?? fallback,
  ];
}

extension ChangedCounts on List<int> {
  List<int> withAt(int at, int value) => [
    for (final (index, one) in indexed) index == at ? value : one,
  ];
}
