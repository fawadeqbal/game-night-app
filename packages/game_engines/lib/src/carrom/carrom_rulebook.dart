import 'dart:math' as math;

import 'package:gn_game_engines/src/carrom/carrom_board.dart';
import 'package:gn_game_engines/src/carrom/carrom_game.dart';
import 'package:gn_game_engines/src/carrom/carrom_verdict.dart';

/// A stroke once it is judged: the [game] after it, and the pieces [left] on
/// the board once what comes back is back.
typedef CarromJudged = ({
  CarromGame game,
  CarromVerdict verdict,
  List<int> left,
});

/// The laws of the International Carrom Federation, with the umpire's work
/// done by the game. The same as the server's `carrom_rule`.
///
/// The breaker's side plays white. Pocketing a piece of your own means another
/// stroke. The queen has to be covered with a piece of your own, on the same
/// stroke or the next. Fouls bring pieces back.
abstract final class CarromRulebook {
  static const _breakTries = 3;
  static const _queenPoints = 3;

  /// From here on the queen adds nothing.
  static const _queenCap = 22;

  /// The stroke of [seat]. [seats] are the players still there.
  static CarromJudged stroke(
    CarromGame game,
    int seat,
    CarromFacts facts,
    Iterable<int> seats,
  ) => _Stroke(game, seat, seats).play(facts);

  /// The turn goes on without a stroke. A queen that waits for her cover goes
  /// back.
  static CarromJudged pass(CarromGame game, int seat, Iterable<int> seats) =>
      _Stroke(game, seat, seats).pass();

  /// The next seat to the right of [seat].
  static int nextSeat(Iterable<int> seats, int seat) {
    final order = [...seats]..sort();
    return order.firstWhere((one) => one > seat, orElse: () => order.first);
  }
}

/// One stroke while it is judged.
final class _Stroke {
  _Stroke(this.game, this.seat, this.seats)
    : team = game.teamOf(seat),
      on = [...game.pieces],
      due = game.dueOf(game.teamOf(seat)),
      queenWith = game.queenWith,
      queenOf = game.queenOf;

  final CarromGame game;
  final int seat;
  final Iterable<int> seats;
  final int team;

  late final CarromColor mine = game.colorOf(team);

  /// On the board now; what comes back is in [returned] too.
  List<int> on;
  final returned = <int>[];
  int due;
  int queenWith;
  int queenOf;

  CarromFoul? foul;
  CarromIllegal? illegal;
  CarromQueen? queen;
  int? penalty;
  bool hasDue = false;
  List<int> paid = const [];
  bool shootsAgain = false;

  void _return(int id) {
    if (!returned.contains(id)) returned.add(id);
  }

  Iterable<int> _of(Iterable<int> ids, CarromColor color) =>
      ids.where((id) => CarromColor.of(id) == color);

  List<int> get _after => [
    ...on,
    for (final id in returned)
      if (!on.contains(id)) id,
  ];

  CarromJudged pass() => _finish(
    breakTries: game.hasBroken ? game.breakTries : 0,
    hasBroken: game.hasBroken,
  );

  CarromJudged play(CarromFacts facts) {
    if (!game.hasBroken && !facts.hasTouched) return _noBreak(facts);
    final pocketed = [
      for (final id in {...facts.pocketed})
        if (on.contains(id)) id,
    ];
    final own = _of(pocketed, mine).toList();
    final others = _of(pocketed, mine.other).toList();
    final hadOwn = mine.pieces.any((id) => !game.pieces.contains(id));
    on = [
      for (final id in on)
        if (!pocketed.contains(id)) id,
    ];
    if (facts.isStrikerIn || facts.isBackHit) {
      foul = facts.isStrikerIn ? CarromFoul.striker : CarromFoul.back;
      if (pocketed.contains(CarromBoard.queen) || game.queenWith == team) {
        _queenBack();
      }
      own.forEach(_return);
    } else {
      _payDue(own);
      _judgeQueen(
        own,
        hadOwn: hadOwn,
        isIn: pocketed.contains(CarromBoard.queen),
      );
      shootsAgain = own.isNotEmpty || queen == CarromQueen.pend;
    }
    _guardLastPieces(own, others);
    if (foul != null || illegal != null) _punish();
    on = _after..sort();
    return _score() ?? _finish(hasBroken: true);
  }

  /// The first stroke of a board has to touch a piece.
  CarromJudged _noBreak(CarromFacts facts) {
    final tries = game.breakTries + 1;
    if (facts.isStrikerIn) foul = CarromFoul.striker;
    shootsAgain = !facts.isStrikerIn && tries < CarromRulebook._breakTries;
    return _finish(breakTries: tries, hasBroken: !shootsAgain, isNoBreak: true);
  }

  void _queenBack() {
    _return(CarromBoard.queen);
    queen = CarromQueen.back;
    queenWith = CarromGame.none;
  }

  void _payDue(List<int> own) {
    if (due == 0 || own.isEmpty) return;
    paid = own.take(math.min(due, own.length)).toList();
    paid.forEach(_return);
    due -= paid.length;
  }

  void _judgeQueen(List<int> own, {required bool hadOwn, required bool isIn}) {
    if (!isIn && game.queenWith != team) return;
    if (isIn && ((!hadOwn && own.isEmpty) || game.dueOf(team) > 0)) {
      _return(CarromBoard.queen);
      queen = CarromQueen.early;
    } else if (own.isNotEmpty) {
      queenOf = team;
      queenWith = CarromGame.none;
      queen = CarromQueen.cover;
    } else if (isIn) {
      queenWith = team;
      queen = CarromQueen.pend;
    } else {
      _queenBack();
    }
  }

  /// A side's last piece only goes in when that wins the board.
  void _guardLastPieces(List<int> own, List<int> others) {
    final after = _after;
    if (_of(after, mine).isEmpty && game.queenOf == CarromGame.none) {
      illegal = CarromIllegal.last;
      if (own.isNotEmpty) _return(own.last);
      if (queen == CarromQueen.cover || queen == CarromQueen.pend) {
        _queenBack();
        queenOf = game.queenOf;
      }
    }
    if (_of(after, mine.other).isEmpty) {
      illegal ??= CarromIllegal.opp;
      if (others.isNotEmpty) _return(others.last);
    }
  }

  /// One of their pocketed pieces comes back, or the next one will.
  void _punish() {
    final after = _after;
    final piece = mine.pieces.where((id) => !after.contains(id)).firstOrNull;
    if (piece == null) {
      due++;
      hasDue = true;
    } else {
      _return(piece);
      penalty = piece;
    }
    shootsAgain = false;
  }

  /// The board is won when the player's side has no pieces left.
  CarromJudged? _score() {
    if (foul != null || illegal != null || _of(on, mine).isNotEmpty) {
      return null;
    }
    final before = game.pointsOf(team);
    final forQueen = queenOf == team && before < CarromRulebook._queenCap
        ? CarromRulebook._queenPoints
        : 0;
    final points = _of(on, mine.other).length + forQueen;
    final total = before + points;
    final totals = team == 0
        ? (total, game.points.$2)
        : (game.points.$1, total);
    shootsAgain = false;
    return _finish(
      hasBroken: true,
      points: points,
      queenPoints: forQueen,
      totals: totals,
      isOver:
          game.target == 0 ||
          total >= game.target ||
          (game.number >= game.mostBoards && totals.$1 != totals.$2),
    );
  }

  /// Who shoots next, and a new rack after a board is won. Without [totals]
  /// nobody won it.
  CarromJudged _finish({
    required bool hasBroken,
    int? breakTries,
    bool isNoBreak = false,
    int points = 0,
    int queenPoints = 0,
    (int, int)? totals,
    bool isOver = false,
  }) {
    if (!shootsAgain && queenWith == team) {
      queenWith = CarromGame.none;
      if (!on.contains(CarromBoard.queen)) {
        on = [CarromBoard.queen, ...on];
        returned.add(CarromBoard.queen);
      }
      queen ??= CarromQueen.back;
    }
    final isWon = totals != null;
    final isNewBoard = isWon && !isOver;
    var after = game.copyWith(
      hasBroken: hasBroken,
      breakTries: breakTries,
      pieces: on,
      queenWith: queenWith,
      queenOf: queenOf,
      dues: team == 0 ? (due, game.dues.$2) : (game.dues.$1, due),
      points: totals,
      won: isWon
          ? [
              ...game.won,
              (
                number: game.number,
                team: team,
                points: points,
                hasQueen: queenPoints > 0,
              ),
            ]
          : null,
      streak: shootsAgain ? game.streak + 1 : 0,
    );
    int? next = shootsAgain ? seat : CarromRulebook.nextSeat(seats, seat);
    if (isOver) next = null;
    if (isNewBoard) {
      next = CarromRulebook.nextSeat(seats, game.breaker);
      after = after.copyWith(
        number: game.number + 1,
        breaker: next,
        whiteTeam: game.teamOf(next),
        hasBroken: false,
        breakTries: 0,
        pieces: CarromGame.allPieces,
        queenWith: CarromGame.none,
        queenOf: CarromGame.none,
        dues: const (0, 0),
      );
    }
    final verdict = CarromVerdict(
      next: next,
      returned: returned,
      foul: foul,
      illegal: illegal,
      queen: queen,
      penalty: penalty,
      hasDue: hasDue,
      paid: paid,
      shootsAgain: shootsAgain,
      isNoBreak: isNoBreak,
      winner: isWon ? team : null,
      points: points,
      queenPoints: queenPoints,
      isOver: isOver,
      isNewBoard: isNewBoard,
    );
    return (game: after, verdict: verdict, left: on);
  }
}
