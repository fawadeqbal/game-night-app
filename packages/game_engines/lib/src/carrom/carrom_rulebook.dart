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
/// stroke or the next, and your last one may do it. The striker in a pocket
/// brings pieces back. Your last piece before the queen, or the other side's
/// last piece, loses the board.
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
  late final bool isCovering = game.queenWith == team;
  late final bool hadOne =
      game.leftOf(mine) < mine.pieces.length;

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

  /// They pocketed a piece of their own the proper way.
  bool hasTaken = false;

  Iterable<int> _of(Iterable<int> ids, CarromColor color) =>
      ids.where((id) => CarromColor.of(id) == color);

  CarromJudged pass() => _finish(
    breakTries: game.hasBroken ? game.breakTries : 0,
    hasBroken: game.hasBroken,
  );

  CarromJudged play(CarromFacts facts) {
    if (facts.isStrikerIn) foul = CarromFoul.striker;
    if (!game.hasBroken && !facts.hasTouched) return _noBreak();
    final pocketed = [
      for (final id in {...facts.pocketed})
        if (on.contains(id)) id,
    ];
    final own = _of(pocketed, mine).toList();
    final hasTheirs = _of(pocketed, mine.other).isNotEmpty;
    final isQueenIn = pocketed.contains(CarromBoard.queen);
    on.removeWhere(pocketed.contains);
    hasTaken = foul == null && own.isNotEmpty;

    if (_winner(own, hasTheirs: hasTheirs, isQueenIn: isQueenIn)
        case final winner?) {
      if (hasTaken &&
          (isCovering || isQueenIn && _mayCover(own))) {
        _cover();
      }
      queenWith = CarromGame.none;
      return _win(winner);
    }
    foul == null
        ? _judge(own, isQueenIn: isQueenIn)
        : _punish(own, isQueenIn: isQueenIn);
    on = [...on, ...returned]..sort();
    return _finish(hasBroken: true);
  }

  /// The first stroke of a board has to touch a piece. After three tries it is
  /// the next player's to make.
  CarromJudged _noBreak() {
    final tries = game.breakTries + 1;
    shootsAgain = foul == null && tries < CarromRulebook._breakTries;
    return _finish(
      breakTries: shootsAgain ? tries : 0,
      hasBroken: false,
      isNoBreak: true,
    );
  }

  /// The side that wins the board because one side has no pieces left. Null
  /// while both have some, or when they come back.
  int? _winner(
    List<int> own, {
    required bool hasTheirs,
    required bool isQueenIn,
  }) {
    final isMineOut = own.isNotEmpty && _of(on, mine).isEmpty;
    final isTheirsOut = hasTheirs && _of(on, mine.other).isEmpty;
    final isQueenOn =
        game.queenOf == CarromGame.none && !isCovering && !isQueenIn;
    if (isTheirsOut && (foul != null || !isMineOut)) {
      illegal = CarromIllegal.opp;
      return 1 - team;
    }
    if (!isMineOut) return null;
    if (isQueenOn) {
      illegal = CarromIllegal.last;
      return 1 - team;
    }
    return foul == null ? team : null;
  }

  /// Whether [own] cover a queen from the same stroke. She can't be taken
  /// while a piece is owed, and with all nine on the board before it takes two
  /// of them.
  bool _mayCover(List<int> own) => due == 0 && (hadOne || own.length > 1);

  void _cover() {
    queenOf = team;
    queenWith = CarromGame.none;
    queen = CarromQueen.cover;
  }

  void _queenBack(CarromQueen why) {
    returned.add(CarromBoard.queen);
    queen = why;
    queenWith = CarromGame.none;
  }

  /// A stroke without a foul that doesn't end the board.
  void _judge(List<int> own, {required bool isQueenIn}) {
    final owed = due;
    paid = own.take(owed).toList();
    returned.addAll(paid);
    due -= paid.length;
    if (isQueenIn &&
        (owed > 0 || own.isEmpty && !game.hasTaken(team))) {
      _queenBack(CarromQueen.early);
    } else if (own.isNotEmpty &&
        (isCovering || isQueenIn && _mayCover(own))) {
      _cover();
    } else if (isQueenIn) {
      queenWith = team;
      queen = CarromQueen.pend;
    } else if (isCovering) {
      _queenBack(CarromQueen.back);
    }
    shootsAgain =
        queen == CarromQueen.pend ||
        own.isNotEmpty && !(isQueenIn && owed > 0);
  }

  /// The striker went in. What it took along comes back with one piece more,
  /// or the next one will. It is still their turn when that was a piece of
  /// their own, or the queen when they might take her.
  void _punish(List<int> own, {required bool isQueenIn}) {
    shootsAgain = isQueenIn
        ? due == 0 && (hadOne || own.isNotEmpty)
        : own.isNotEmpty;
    if (isQueenIn || isCovering && own.isEmpty) {
      _queenBack(CarromQueen.back);
    } else if (isCovering) {
      queen = CarromQueen.pend;
    }
    returned.addAll(own);
    penalty = mine.pieces
        .where((id) => !on.contains(id) && !returned.contains(id))
        .firstOrNull;
    if (penalty case final piece?) {
      returned.add(piece);
    } else {
      due++;
      hasDue = true;
    }
  }

  /// [winner] has won the board: a point for each piece the other side has
  /// left, and the queen unless the other side covered her. It is one point at
  /// least.
  CarromJudged _win(int winner) {
    final before = game.pointsOf(winner);
    final isQueenTheirs = winner == team ? queenOf == team : queenOf != team;
    final forQueen = isQueenTheirs && before < CarromRulebook._queenCap
        ? CarromRulebook._queenPoints
        : 0;
    final left = _of(on, game.colorOf(1 - winner)).length;
    final points = math.max(1, left + forQueen);
    final total = before + points;
    final totals = winner == 0
        ? (total, game.points.$2)
        : (game.points.$1, total);
    return _finish(
      hasBroken: true,
      won: (
        number: game.number,
        team: winner,
        points: points,
        hasQueen: forQueen > 0,
      ),
      queenPoints: forQueen,
      totals: totals,
      isOver:
          game.target == 0 ||
          total >= game.target ||
          (game.number >= game.mostBoards && totals.$1 != totals.$2),
    );
  }

  /// Who shoots next, and a new rack after a board is won. Without [won]
  /// nobody won it.
  CarromJudged _finish({
    required bool hasBroken,
    int? breakTries,
    bool isNoBreak = false,
    CarromBoardWon? won,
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
    final isNewBoard = won != null && !isOver;
    final (first, second) = game.haveTaken;
    var after = game.copyWith(
      hasBroken: hasBroken,
      breakTries: breakTries,
      pieces: on,
      queenWith: queenWith,
      queenOf: queenOf,
      dues: team == 0 ? (due, game.dues.$2) : (game.dues.$1, due),
      haveTaken: team == 0
          ? (first || hasTaken, second)
          : (first, second || hasTaken),
      points: totals,
      won: won == null ? null : [...game.won, won],
      streak: shootsAgain ? game.streak + 1 : 0,
    );
    int? next = shootsAgain ? seat : CarromRulebook.nextSeat(seats, seat);
    if (isOver) next = null;
    if (isNewBoard) {
      after = after.withNewBoard(CarromRulebook.nextSeat(seats, game.breaker));
      next = after.breaker;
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
      winner: won?.team,
      points: won?.points ?? 0,
      queenPoints: queenPoints,
      isOver: isOver,
      isNewBoard: isNewBoard,
    );
    return (game: after, verdict: verdict, left: on);
  }
}
