import 'package:gn_game_engines/src/carrom/carrom_board.dart';

/// A board that was won: by which side, for how many points, and whether the
/// queen was among them.
typedef CarromBoardWon = ({int number, int team, int points, bool hasQueen});

/// Where a game of carrom is, without where the pieces lie. The stored form
/// is the server's `game_rooms.state`.
///
/// There are two sides, 0 and 1. In singles each is one player, in doubles
/// partners who sit opposite each other.
final class CarromGame {
  const CarromGame({
    required this.sides,
    required this.teams,
    required this.target,
    required this.breaker,
    required this.whiteTeam,
    required this.pieces,
    this.number = 1,
    this.hasBroken = false,
    this.breakTries = 0,
    this.queenWith = none,
    this.queenOf = none,
    this.dues = const (0, 0),
    this.haveTaken = const (false, false),
    this.points = const (0, 0),
    this.won = const [],
    this.streak = 0,
  });

  /// A new game. The seats take turns at the break from [round] to round, and
  /// whoever breaks plays white.
  factory CarromGame.start(
    Iterable<int> seats, {
    required int target,
    int round = 1,
  }) {
    final order = [...seats]..sort();
    // Turns go in seat order, which is to the right.
    final places = order.length == 2 ? const [0, 2] : const [0, 3, 2, 1];
    final first = (round - 1) % order.length;
    return CarromGame(
      sides: {
        for (final (at, seat) in order.indexed)
          seat: places[at % places.length],
      },
      teams: {for (final (at, seat) in order.indexed) seat: at % 2},
      target: target,
      breaker: order[first],
      whiteTeam: first % 2,
      pieces: allPieces,
    );
  }

  factory CarromGame.fromMap(Map<String, Object?> map) {
    Map<int, int> bySeat(Object? value) => {
      for (final MapEntry(:key, :value) in (value! as Map).entries)
        int.parse('$key'): _number(value),
    };
    return CarromGame(
      sides: bySeat(map['sd']),
      teams: bySeat(map['tm']),
      target: _number(map['to']),
      number: _number(map['n']),
      breaker: _number(map['bk']),
      whiteTeam: _number(map['w']),
      hasBroken: _number(map['br']) == 1,
      breakTries: _number(map['tr']),
      pieces: [for (final id in map['b']! as List) _number(id)],
      queenWith: _number(map['qp']),
      queenOf: _number(map['qc']),
      dues: _pair(map['due']),
      haveTaken: _flags(map['pk']),
      points: _pair(map['gp']),
      won: _boards(map['bs']),
      streak: _number(map['again']),
    );
  }

  static int _number(Object? value) => (value as num?)?.toInt() ?? 0;

  static (int, int) _pair(Object? value) => switch (value) {
    [final num first, final num second] => (first.toInt(), second.toInt()),
    _ => const (0, 0),
  };

  static (bool, bool) _flags(Object? value) {
    final (first, second) = _pair(value);
    return (first == 1, second == 1);
  }

  static List<CarromBoardWon> _boards(Object? list) => [
    for (final board in list as List? ?? const <Object?>[])
      if (board case {
        'n': final num number,
        't': final num team,
        'pts': final num points,
      })
        (
          number: number.toInt(),
          team: team.toInt(),
          points: points.toInt(),
          hasQueen: board['q'] == 1,
        ),
  ];

  static const none = -1;
  static final allPieces = List<int>.unmodifiable([
    for (final piece in CarromBoard.rack) piece.id,
  ]);

  /// The side of the board every seat shoots from.
  final Map<int, int> sides;
  final Map<int, int> teams;

  /// Points to win the game. 0 plays one board.
  final int target;

  /// Which board this is, from 1, and who broke it.
  final int number;
  final int breaker;
  final int whiteTeam;

  /// The first stroke has touched a piece, or the tries are used up.
  final bool hasBroken;
  final int breakTries;

  /// The pieces on the board, the lowest first.
  final List<int> pieces;

  /// Whose queen still has to be covered, and who covered her.
  final int queenWith;
  final int queenOf;

  /// Pieces each side still has to give back.
  final (int, int) dues;

  /// Whether each side has pocketed a piece of its own on this board, also
  /// when it had to give it back.
  final (bool, bool) haveTaken;
  final (int, int) points;
  final List<CarromBoardWon> won;

  /// Strokes in a row by the same player before this one.
  final int streak;

  /// At most this many boards, unless the last one leaves it level.
  int get mostBoards => switch (target) {
    25 => 8,
    12 => 4,
    _ => 1,
  };

  int teamOf(int seat) => teams[seat] ?? 0;
  int sideOf(int seat) => sides[seat] ?? 0;
  CarromColor colorOf(int team) =>
      team == whiteTeam ? CarromColor.white : CarromColor.black;
  int dueOf(int team) => team == 0 ? dues.$1 : dues.$2;
  int pointsOf(int team) => team == 0 ? points.$1 : points.$2;

  /// Whether [team] may take the queen: they had a piece of their own first.
  bool hasTaken(int team) =>
      (team == 0 ? haveTaken.$1 : haveTaken.$2) ||
      leftOf(colorOf(team)) < colorOf(team).pieces.length;

  /// Pieces of [color] still on the board.
  int leftOf(CarromColor color) =>
      pieces.where((id) => CarromColor.of(id) == color).length;

  CarromGame copyWith({
    int? number,
    int? breaker,
    int? whiteTeam,
    bool? hasBroken,
    int? breakTries,
    List<int>? pieces,
    int? queenWith,
    int? queenOf,
    (int, int)? dues,
    (bool, bool)? haveTaken,
    (int, int)? points,
    List<CarromBoardWon>? won,
    int? streak,
  }) => CarromGame(
    sides: sides,
    teams: teams,
    target: target,
    number: number ?? this.number,
    breaker: breaker ?? this.breaker,
    whiteTeam: whiteTeam ?? this.whiteTeam,
    hasBroken: hasBroken ?? this.hasBroken,
    breakTries: breakTries ?? this.breakTries,
    pieces: pieces ?? this.pieces,
    queenWith: queenWith ?? this.queenWith,
    queenOf: queenOf ?? this.queenOf,
    dues: dues ?? this.dues,
    haveTaken: haveTaken ?? this.haveTaken,
    points: points ?? this.points,
    won: won ?? this.won,
    streak: streak ?? this.streak,
  );

  /// The next board of it, which [breaker] breaks.
  CarromGame withNewBoard(int breaker) => copyWith(
    number: number + 1,
    breaker: breaker,
    whiteTeam: teamOf(breaker),
    hasBroken: false,
    breakTries: 0,
    pieces: allPieces,
    queenWith: none,
    queenOf: none,
    dues: const (0, 0),
    haveTaken: const (false, false),
  );

  /// This game with what an event tells of it.
  CarromGame updated(Map<String, Object?> event) => copyWith(
    number: event['n'] == null ? null : _number(event['n']),
    whiteTeam: event['w'] == null ? null : _number(event['w']),
    queenWith: event['qp'] == null ? null : _number(event['qp']),
    queenOf: event['qc'] == null ? null : _number(event['qc']),
    dues: event['due2'] == null ? null : _pair(event['due2']),
    points: event['gp'] == null ? null : _pair(event['gp']),
    won: event['bs'] == null ? null : _boards(event['bs']),
  );

  List<Map<String, Object?>> get _wonMaps => [
    for (final (:number, :team, :points, :hasQueen) in won)
      {'n': number, 't': team, 'pts': points, 'q': hasQueen ? 1 : 0},
  ];

  /// The part of it that an event tells.
  Map<String, Object?> toEventMap() => {
    'gp': [points.$1, points.$2],
    'bs': _wonMaps,
    'qc': queenOf,
    'qp': queenWith,
    'due2': [dues.$1, dues.$2],
    'w': whiteTeam,
  };

  Map<String, Object?> toMap() => {
    'v': 2,
    'sd': {for (final MapEntry(:key, :value) in sides.entries) '$key': value},
    'tm': {for (final MapEntry(:key, :value) in teams.entries) '$key': value},
    'to': target,
    'n': number,
    'bk': breaker,
    'w': whiteTeam,
    'br': hasBroken ? 1 : 0,
    'tr': breakTries,
    'b': pieces,
    'qp': queenWith,
    'qc': queenOf,
    'due': [dues.$1, dues.$2],
    'pk': [haveTaken.$1 ? 1 : 0, haveTaken.$2 ? 1 : 0],
    'gp': [points.$1, points.$2],
    'bs': _wonMaps,
    'again': streak,
  };
}
