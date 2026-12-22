import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/gn_game_render.dart';

/// Why a tap did nothing.
enum KatNudge {
  notEmpty,
  notMiddle,
  stuck,
  ownFirst,
  tooFar,
  flyEmpty,
  notThat,
}

/// What a tap did.
enum KatTap {
  /// Nothing, or [KatHand.nudge] says why not.
  nothing,
  chosen,

  /// A piece went where it was tapped, and the move is whole.
  moved,

  /// It closed a row, so now something can be taken.
  closed,
  taken,
  undone,
}

/// A move while the player makes it: a piece chosen, moved, and what it takes.
/// It is on the board at once, and goes to the referee when it is whole.
@immutable
final class KatHand {
  const KatHand({this.chosen, this.move, this.isWhole = false, this.nudge});

  static const empty = KatHand();

  /// The piece that goes next.
  final int? chosen;

  /// What has been done of the move.
  final KatMove? move;

  /// The move is with the referee.
  final bool isWhole;
  final KatNudge? nudge;

  /// A row closed and something can still be taken.
  bool get isTaking => move != null && !isWhole;

  /// The pieces on [state]'s board with this move on it, light and dark.
  (int, int) piecesOn(KatState state) {
    final position = state.position;
    final move = this.move;
    if (move == null) return position.pieces;
    final mine = _mineAfter(position, move);
    final theirs = _theirsAfter(position, move.takes);
    return position.side == KatSide.light ? (mine, theirs) : (theirs, mine);
  }

  static int _mineAfter(KatPosition position, KatMove move) {
    final mine = position.of(position.side) | 1 << move.to;
    return switch (move.from) {
      null => mine,
      final from => mine & ~(1 << from),
    };
  }

  static int _theirsAfter(KatPosition position, List<int> takes) => takes.fold(
    position.of(position.side.other),
    (left, point) => left & ~(1 << point),
  );

  /// Rows this move closed.
  int millsOn(KatState state) => switch (move) {
    null => 0,
    final move => state.book.board.millsAt(
      move.to,
      _mineAfter(state.position, move),
    ),
  };

  /// The pieces that can be taken now.
  int takeableOn(KatState state) => switch (move) {
    final move? when isTaking => state.book.takeable(
      _theirsAfter(state.position, move.takes),
    ),
    _ => 0,
  };

  /// What glows on the board. A row has to close first ([isLanded]) before
  /// what it can take lights up.
  KatMarks marksOn(KatState state, {required bool isLanded}) {
    final KatState(:book, :position) = state;
    if (move != null) {
      return (
        open: 0,
        movable: 0,
        takeable: isLanded ? takeableOn(state) : 0,
        chosen: null,
      );
    }
    final isPlacing = position.handOf(position.side) > 0;
    return (
      open: isPlacing
          ? book.placesFor(position)
          : chosen == null
          ? 0
          : book.targetsOf(position, chosen!),
      movable: isPlacing
          ? 0
          : [
              for (final from in pointsIn(position.of(position.side)))
                if (book.targetsOf(position, from) != 0) 1 << from,
            ].fold(0, (all, bit) => all | bit),
      takeable: 0,
      chosen: chosen,
    );
  }

  /// A tap on [point] by the player on turn.
  (KatHand, KatTap) tap(KatState state, int point) {
    if (isWhole) return (this, KatTap.nothing);
    return move == null ? _go(state, point) : _take(state, point);
  }

  (KatHand, KatTap) _no(KatNudge nudge, {int? chosen}) =>
      (KatHand(chosen: chosen, move: move, nudge: nudge), KatTap.nothing);

  (KatHand, KatTap) _go(KatState state, int point) {
    final KatState(:position, :book) = state;
    bool isIn(int points) => points >> point & 1 == 1;
    if (position.handOf(position.side) > 0) {
      if (isIn(book.placesFor(position))) return _begin(state, KatMove(point));
      return _no(isIn(position.taken) ? KatNudge.notEmpty : KatNudge.notMiddle);
    }
    if (isIn(position.of(position.side))) {
      if (book.targetsOf(position, point) == 0) return _no(KatNudge.stuck);
      return (chosen == point ? empty : KatHand(chosen: point), KatTap.chosen);
    }
    final from = chosen;
    if (from == null) return _no(KatNudge.ownFirst);
    if (isIn(book.targetsOf(position, from))) {
      return _begin(state, KatMove(point, from: from));
    }
    return _no(
      book.canFly(position, position.side)
          ? KatNudge.flyEmpty
          : KatNudge.tooFar,
      chosen: from,
    );
  }

  (KatHand, KatTap) _begin(KatState state, KatMove move) {
    final begun = KatHand(move: move);
    final prize = state.book.prizeFor(begun.millsOn(state));
    return prize > 0 && begun.takeableOn(state) != 0
        ? (begun, KatTap.closed)
        : (KatHand(move: move, isWhole: true), KatTap.moved);
  }

  (KatHand, KatTap) _take(KatState state, int point) {
    final KatMove(:to, :from, :takes) = move!;
    if (point == to && takes.isEmpty) {
      return (KatHand(chosen: from), KatTap.undone);
    }
    if (takeableOn(state) >> point & 1 == 0) return _no(KatNudge.notThat);
    final next = KatHand(
      move: KatMove(to, from: from, takes: [...takes, point]),
    );
    final hasMore =
        next.move!.takes.length < state.book.prizeFor(millsOn(state)) &&
        next.takeableOn(state) != 0;
    return (
      hasMore ? next : KatHand(move: next.move, isWhole: true),
      KatTap.taken,
    );
  }
}

/// The hand of whoever plays on this phone. The board and the bar under it
/// both go by it.
final katHandProvider = NotifierProvider.autoDispose<KatHands, KatHand>(
  KatHands.new,
);

final class KatHands extends Notifier<KatHand> {
  /// The position [state] is for. On any other the hand is empty.
  (int, int)? _at;

  static (int, int) _placeOf(PlayTable table, KatState state) =>
      (table.view.room.round, state.position.made);

  @override
  KatHand build() => KatHand.empty;

  KatHand on(PlayTable table, KatState state) =>
      _at == _placeOf(table, state) && state.turn != null
      ? this.state
      : KatHand.empty;

  KatTap tap(PlayTable table, KatState state, int point) {
    final (hand, tap) = on(table, state).tap(state, point);
    _at = _placeOf(table, state);
    this.state = hand;
    return tap;
  }

  void clear() => state = KatHand.empty;
}
