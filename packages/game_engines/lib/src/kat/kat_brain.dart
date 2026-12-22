import 'dart:math';

import 'package:gn_game_engines/src/game_engine.dart';
import 'package:gn_game_engines/src/kat/kat_board.dart';
import 'package:gn_game_engines/src/kat/kat_position.dart';
import 'package:gn_game_engines/src/kat/kat_rulebook.dart';

/// How the computer plays Kat: it looks a few moves ahead and takes the one
/// that leaves it best off, like the web's.
final class KatBrain {
  KatBrain(this._book, this._random, this._level);

  final KatRulebook _book;
  final Random _random;
  final BotLevel _level;
  int _looks = 0;

  static const double _win = 9000;
  static const double _never = double.infinity;

  /// A draw is worth nothing, and less than that when it is ahead.
  static const double _drawAhead = -50;
  static const double _ahead = 150;

  /// How often an easy player doesn't think at all.
  static const _careless = .45;
  static const _luckyMill = .6;

  int get _depth => switch (_level) {
    BotLevel.easy => 1,
    BotLevel.medium => 2,
    BotLevel.hard => _book.isSmallest ? 6 : 4,
  };

  int get _mostLooks => _level == BotLevel.hard ? 60000 : 8000;

  KatMove best(KatPosition position, Map<String, int> seen) {
    final moves = _ordered(position);
    if (_level == BotLevel.easy && _random.nextDouble() < _careless) {
      return _carelessMove(position, moves);
    }
    final me = position.side;
    var best = moves.first;
    var most = -_never;
    for (final move in moves) {
      var worth = _after(position, move, seen, _depth - 1, -_never, _never, me);
      if (_level == BotLevel.medium) worth += _random.nextDouble() * 12;
      if (worth > most) (most, best) = (worth, move);
    }
    return best;
  }

  KatMove _carelessMove(KatPosition position, List<KatMove> moves) {
    final closing = [
      for (final move in moves)
        if (_book.play(position, move).mills > 0) move,
    ];
    final from = closing.isNotEmpty && _random.nextDouble() < _luckyMill
        ? closing
        : moves;
    return from[_random.nextInt(from.length)];
  }

  /// What [move] is worth to [me].
  double _after(
    KatPosition position,
    KatMove move,
    Map<String, int> seen,
    int depth,
    double low,
    double high,
    KatSide me,
  ) {
    final (position: next, mills: _, :end, :winner, :key) = _book.play(
      position,
      move,
      seen,
    );
    if (end != null) {
      return winner == null
          ? (_worth(next, me) > _ahead ? _drawAhead : 0)
          : winner == me
          ? _win + depth
          : -_win - depth;
    }
    _looks++;
    if (depth <= 0 || _looks > _mostLooks) return _worth(next, me);
    final now = key == null ? seen : {...seen, key: (seen[key] ?? 0) + 1};
    final isMine = next.side == me;
    var (from, to) = (low, high);
    var best = isMine ? -_never : _never;
    for (final answer in _ordered(next)) {
      final worth = _after(next, answer, now, depth - 1, from, to, me);
      if (isMine) {
        best = max(best, worth);
        from = max(from, best);
      } else {
        best = min(best, worth);
        to = min(to, best);
      }
      if (from >= to) break;
    }
    return best;
  }

  /// Moves that take first, then those that stop the other player, so the
  /// rest can often be skipped. In a different order every time.
  List<KatMove> _ordered(KatPosition position) {
    final theirs = position.of(position.side.other);
    final scored = [
      for (final move in _book.moves(position))
        (
          (move.takes.isEmpty ? 0 : 100) +
              (_book.board.completes(move.to, theirs) ? 40 : 0) +
              _random.nextDouble(),
          move,
        ),
    ]..sort((a, b) => b.$1.compareTo(a.$1));
    return [for (final (_, move) in scored) move];
  }

  /// Pieces, rows nearly made, rows made and room to move.
  double _worth(KatPosition position, KatSide me) {
    final mine = position.of(me);
    final theirs = position.of(me.other);
    var worth = (position.leftOf(me) - position.leftOf(me.other)) * 100;
    for (final mill in _book.board.millBits) {
      final here = countBits(mill & mine);
      final there = countBits(mill & theirs);
      if (here == 2 && there == 0) worth += 14;
      if (there == 2 && here == 0) worth -= 16;
      if (here == 3) worth += 6;
      if (there == 3) worth -= 6;
    }
    if (position.isPlaced) {
      worth += (_room(position, me) - _room(position, me.other)) * 3;
    }
    return worth.toDouble();
  }

  int _room(KatPosition position, KatSide side) {
    final free = _book.board.everyPoint & ~position.taken;
    final pieces = position.of(side);
    if (_book.canFly(position, side)) {
      return countBits(pieces) * countBits(free);
    }
    var room = 0;
    for (final from in pointsIn(pieces)) {
      room += countBits(_book.board.near(from) & free);
    }
    return room;
  }
}
