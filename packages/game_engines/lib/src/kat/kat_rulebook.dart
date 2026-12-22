import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/src/kat/kat_board.dart';
import 'package:gn_game_engines/src/kat/kat_position.dart';

/// Why a game ended. The names are the server's.
enum KatEnd {
  /// Down to two pieces.
  two,

  /// No move left.
  block,

  /// Three in a row on the smallest board.
  mill3,

  /// Every point has a piece before anyone could move.
  full,

  /// The same position for the third time.
  rep,

  /// Too many moves without a piece taken.
  quiet,

  /// Both players agreed to a draw.
  agree,

  /// The loser gave up.
  resign,
}

/// What a move did.
typedef KatOutcome = ({
  KatPosition position,
  int mills,
  KatEnd? end,
  KatSide? winner,

  /// Names the position, to count how often it comes back. Null while pieces
  /// are being placed.
  String? key,
});

/// The rules of Kat, or nine men's morris, on a [position] at a time. The
/// same as the server's `kat_play`.
final class KatRulebook {
  KatRulebook(this.rules) : board = KatBoard.of(rules.pieces);

  final KatRules rules;
  final KatBoard board;

  bool get isSmallest => rules.isSmallest;

  /// Whether [side] is down to three pieces and may jump anywhere.
  bool canFly(KatPosition position, KatSide side) =>
      !isSmallest &&
      rules.fly &&
      position.handOf(side) == 0 &&
      countBits(position.of(side)) == 3;

  /// Where the player on turn can put a new piece.
  int placesFor(KatPosition position) {
    final free = board.everyPoint & ~position.taken;
    return isSmallest && position.made == 0
        ? free & ~(1 << KatBoard.middle)
        : free;
  }

  /// Where the piece on [from] can go.
  int targetsOf(KatPosition position, int from) =>
      (canFly(position, position.side) ? board.everyPoint : board.near(from)) &
      ~position.taken;

  /// The pieces on [theirs] that a mill may take.
  int takeable(int theirs) {
    if (rules.take == KatTake.always) return theirs;
    var free = 0;
    for (final point in pointsIn(theirs)) {
      if (board.millsAt(point, theirs) == 0) free |= 1 << point;
    }
    return free != 0 || rules.take == KatTake.strict ? free : theirs;
  }

  /// How many pieces [mills] closed at once may take.
  int prizeFor(int mills) => isSmallest || mills == 0
      ? 0
      : rules.doubleTake
      ? mills
      : 1;

  /// Every move of the player on turn, before it takes anything.
  Iterable<KatMove> steps(KatPosition position) sync* {
    if (position.handOf(position.side) > 0) {
      for (final to in pointsIn(placesFor(position))) {
        yield KatMove(to);
      }
      return;
    }
    for (final from in pointsIn(position.of(position.side))) {
      for (final to in pointsIn(targetsOf(position, from))) {
        yield KatMove(to, from: from);
      }
    }
  }

  /// Every whole move, with each choice of what to take.
  List<KatMove> moves(KatPosition position) {
    final all = <KatMove>[];
    final theirs = position.of(position.side.other);
    for (final step in steps(position)) {
      final mine = _after(position, step);
      void take(int left, int want, List<int> takes) {
        final can = want == 0 ? 0 : takeable(left);
        if (can == 0) {
          all.add(KatMove(step.to, from: step.from, takes: takes));
          return;
        }
        for (final point in pointsIn(can)) {
          take(left & ~(1 << point), want - 1, [...takes, point]);
        }
      }

      take(theirs, prizeFor(board.millsAt(step.to, mine)), const []);
    }
    return all;
  }

  static int _after(KatPosition position, KatMove step) {
    final mine = position.of(position.side) | 1 << step.to;
    final from = step.from;
    return from == null ? mine : mine & ~(1 << from);
  }

  bool _hasStep(KatPosition position) => steps(position).isNotEmpty;

  /// Why [move] isn't allowed, or null when it is.
  String? problem(KatPosition position, KatMove move) {
    final KatMove(:to, :from, :takes) = move;
    bool has(int bits, int point) =>
        point >= 0 && point < board.size && bits >> point & 1 == 1;
    if (position.handOf(position.side) > 0) {
      if (from != null) return 'place all pieces first';
      if (!has(placesFor(position), to)) return 'nothing can go on $to';
    } else {
      if (from == null || !has(position.of(position.side), from)) {
        return 'not a piece of theirs on $from';
      }
      if (!has(targetsOf(position, from), to)) return 'no way to $to';
    }
    var theirs = position.of(position.side.other);
    final prize = prizeFor(board.millsAt(to, _after(position, move)));
    var taken = 0;
    while (taken < prize) {
      final can = takeable(theirs);
      if (can == 0) break;
      if (taken >= takes.length || !has(can, takes[taken])) {
        return 'has to take a piece that may be taken';
      }
      theirs &= ~(1 << takes[taken++]);
    }
    return takes.length > taken ? 'takes too many pieces' : null;
  }

  /// Plays [move], which has to be allowed. [seen] is how often each position
  /// was there before.
  KatOutcome play(
    KatPosition position,
    KatMove move, [
    Map<String, int> seen = const {},
  ]) {
    final side = position.side;
    final mine = _after(position, move);
    final theirs = move.takes.fold(
      position.of(side.other),
      (left, point) => left & ~(1 << point),
    );
    final next = position.movedTo(
      mine: mine,
      theirs: theirs,
      hand: position.handOf(side) - (move.from == null ? 1 : 0),
      quiet: move.takes.isEmpty && position.isPlaced ? position.quiet + 1 : 0,
    );
    final mills = board.millsAt(move.to, mine);
    final key = next.isPlaced
        ? '${next.board(board.size)}${next.side.code}'
        : null;
    final end = _endOf(next, mills, (seen[key] ?? 0) + 1);
    final isWon = switch (end) {
      KatEnd.two || KatEnd.block || KatEnd.mill3 => true,
      _ => false,
    };
    return (
      position: next,
      mills: mills,
      end: end,
      winner: isWon ? side : null,
      key: key,
    );
  }

  KatEnd? _endOf(KatPosition next, int mills, int times) {
    if (isSmallest && mills > 0) return KatEnd.mill3;
    if (!isSmallest && next.leftOf(next.side) < 3) return KatEnd.two;
    if (next.isPlaced && next.taken == board.everyPoint) return KatEnd.full;
    if (!_hasStep(next)) return KatEnd.block;
    if (next.isPlaced && times >= 3) return KatEnd.rep;
    final limit = rules.quietLimit;
    return limit > 0 && next.quiet >= limit ? KatEnd.quiet : null;
  }
}
