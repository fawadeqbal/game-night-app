import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/src/double_six/double_six_state.dart';

enum SavedKind { move, skipped, left }

typedef SavedEntry = ({SavedKind kind, int seat, Map<String, Object?> data});
typedef SavedPerson = ({int seat, String? userId, String? name});

/// What was played in a finished game, in order.
abstract interface class SavedMoves {
  /// The ways to read [record], best first. None when it can't be played back.
  static List<SavedMoves> of(GameRecord record) {
    final moves = [
      for (final move in record.moves ?? const <Object?>[])
        if (move is Map) move.cast<String, Object?>(),
    ];
    if (moves.any((move) => move['k'] == 'roll')) {
      return [_FromEvents(record, moves)];
    }
    // From before moves were saved. Each player's own list still has them,
    // but a carrom shot can't be made from that. Newer games always had
    // theirs.
    if (record.game
        case GameKind.carrom ||
            GameKind.ludo ||
            GameKind.ticTacToe ||
            GameKind.rung ||
            GameKind.callBreak ||
            GameKind.bluff ||
            GameKind.archery) {
      return const [];
    }
    final lists = {
      for (final player in record.players)
        player.seat: _FromResults._movesOf(record.game, player.results),
    };
    if (lists.values.every((list) => list.isEmpty)) return const [];
    final seats = lists.keys.toList()..sort();
    if (record.game != GameKind.kat) {
      return [_FromResults(lists, seats.first, isGuess: false)];
    }
    // Nobody wrote down who had Light. They moved first, so never less often.
    seats.sort((a, b) {
      final (movesA, movesB) = (lists[a]!.length, lists[b]!.length);
      return movesA == movesB ? a - b : movesB - movesA;
    });
    return [for (final seat in seats) _FromResults(lists, seat, isGuess: true)];
  }

  /// Who played first. Null when it is whoever sits first.
  int? get first;

  /// A wrong guess shows in a move that can't be made.
  bool get isGuess;

  /// People whose moves are there.
  Iterable<SavedPerson> get people;

  /// [turn] tells whose turn it is by the rules, after all before it.
  Iterable<SavedEntry> entries(int? Function() turn);
}

/// The room's events, as the server keeps them with the result: `k` the kind,
/// `s` the seat, `u` the player and `d` what the phones were told.
final class _FromEvents implements SavedMoves {
  const _FromEvents(this._record, this._moves);

  final GameRecord _record;
  final List<Map<String, Object?>> _moves;

  static Map<String, Object?> _dataOf(Map<String, Object?> move) =>
      (move['d'] as Map?)?.cast() ?? const {};

  int? _seatOf(Map<String, Object?> move) => switch (move['s']) {
    final num seat => seat.toInt(),
    _ => _record.player(move['u'] as String? ?? '')?.seat,
  };

  @override
  bool get isGuess => false;

  @override
  int? get first {
    // In carrom the breaker may have been skipped before they shot.
    final move = _moves.firstWhere(
      (move) =>
          move['k'] == 'roll' ||
          move['k'] == 'skip' && _record.game == GameKind.carrom,
    );
    return _record.game == GameKind.kat
        ? (_dataOf(move)['w'] as num?)?.toInt() ?? _seatOf(move)
        : _seatOf(move);
  }

  @override
  Iterable<SavedPerson> get people => [
    for (final move in _moves)
      if (_seatOf(move) case final seat?)
        (
          seat: seat,
          userId: move['u'] as String?,
          name: _dataOf(move)['name'] as String?,
        ),
  ];

  @override
  Iterable<SavedEntry> entries(int? Function() turn) sync* {
    for (final move in _moves) {
      final seat = _seatOf(move);
      if (seat == null) continue;
      final data = _dataOf(move);
      final kind = switch (move['k']) {
        'roll' => SavedKind.move,
        'forfeit' => SavedKind.left,
        // In carrom the board stays and the queen may go back: a turn too.
        'skip' when _record.game == GameKind.carrom => SavedKind.move,
        'skip' => SavedKind.skipped,
        _ => null,
      };
      if (kind == null) continue;
      yield (
        kind: kind,
        seat: seat,
        data: move['k'] == 'skip' && kind == SavedKind.move
            ? {...data, 'pass': true}
            : data,
      );
    }
  }
}

/// Every player's own moves, dealt out in the order the rules give the turns.
final class _FromResults implements SavedMoves {
  const _FromResults(this._lists, this.first, {required this.isGuess});

  final Map<int, List<Map<String, Object?>>> _lists;
  @override
  final int first;
  @override
  final bool isGuess;

  @override
  Iterable<SavedPerson> get people => const [];

  static List<Map<String, Object?>> _movesOf(
    GameKind game,
    List<Object?> results,
  ) => [
    for (final line in results.whereType<Map<dynamic, dynamic>>())
      ...switch (game) {
        GameKind.doubleSix => [
          for (final dice in chainFrom(line['rolls'])) {'dice': dice},
        ],
        GameKind.snakes when line['d'] is num => [
          {
            'dice': [line['d']],
          },
        ],
        GameKind.kat when line['t'] is num => [
          {'mv': line},
        ],
        _ => const <Map<String, Object?>>[],
      },
  ];

  @override
  Iterable<SavedEntry> entries(int? Function() turn) sync* {
    final left = {
      for (final MapEntry(:key, :value) in _lists.entries) key: [...value],
    };
    final seats = left.keys.toList()..sort();
    while (left.values.any((list) => list.isNotEmpty)) {
      final now = turn();
      final at = now == null ? -1 : seats.indexOf(now);
      if (at < 0) return;
      // Someone without moves left had a turn that was skipped.
      final seat = [
        ...seats.skip(at),
        ...seats.take(at),
      ].firstWhere((seat) => left[seat]!.isNotEmpty);
      yield (kind: SavedKind.move, seat: seat, data: left[seat]!.removeAt(0));
    }
  }
}
