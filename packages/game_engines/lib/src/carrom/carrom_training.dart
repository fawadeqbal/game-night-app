import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/src/carrom/carrom_board.dart';
import 'package:gn_game_engines/src/carrom/carrom_event.dart';
import 'package:gn_game_engines/src/carrom/carrom_game.dart';
import 'package:gn_game_engines/src/carrom/carrom_physics.dart';
import 'package:gn_game_engines/src/carrom/carrom_state.dart';
import 'package:gn_game_engines/src/carrom/carrom_stroke.dart';
import 'package:gn_game_engines/src/carrom/carrom_verdict.dart';

/// A short challenge that teaches one shot: get every white piece in, and the
/// queen where she is on the board.
///
/// The queen goes as in a game: she needs a white one in the same shot or the
/// next, or she comes back to the middle, and the last white one can't go
/// before her.
///
/// The server has the same list and plays the shots again before it counts
/// one as solved (`training_challenges` and `private.training_stars_for`,
/// migrations 0089 and 0090), so the rules here and there have to be the same.
final class CarromLesson {
  const CarromLesson({
    required this.stage,
    required this.place,
    required this.pieces,
    required this.par,
    required this.answer,
  });

  static const mostStars = 3;

  /// Stages and places in them count from 1.
  final int stage;
  final int place;
  final List<CarromPiece> pieces;

  /// This many shots or fewer give three stars. Each one more takes a star.
  final int par;

  /// One way to solve it in [par] shots.
  final List<CarromShot> answer;

  bool get hasQueen => pieces.any((piece) => piece.id == CarromBoard.queen);

  /// The name the server knows it by.
  String get id => 'carrom-$stage-${'$place'.padLeft(2, '0')}';

  /// After this many shots the try is over.
  int get mostShots => par + mostStars - 1;

  /// For solving it in [shots].
  int starsFor(int shots) => (mostStars - (shots - par)).clamp(0, mostStars);

  /// The game with [pieces] on the board. There is one player, at the bottom
  /// with white. [from] is how many shots there were before, and with
  /// [isQueenOpen] the queen still has to be covered.
  static CarromState stateOf(
    List<CarromPiece> pieces, {
    int from = 0,
    bool isQueenOpen = false,
  }) =>
      CarromState(
        rules: const CarromRules(),
        game: CarromGame(
          sides: const {0: 0},
          teams: const {0: 0},
          target: 0,
          breaker: 0,
          whiteTeam: 0,
          hasBroken: true,
          pieces: [for (final piece in pieces) piece.id]..sort(),
          queenWith: isQueenOpen ? 0 : CarromGame.none,
          // The striker stays where the last shot left from.
          streak: from,
        ),
        pieces: pieces,
        seats: const [CarromSeat(seat: 0)],
        turn: 0,
        from: from,
      );

  static bool isSolved(List<CarromPiece> pieces, {bool isQueenOpen = false}) =>
      !isQueenOpen &&
      pieces.every((piece) => CarromColor.of(piece.id) == CarromColor.black);

  /// The queen went in with [event], and the next shot has to cover her.
  static bool isQueenOpenAfter(CarromEvent event) =>
      event.verdict.queen == CarromQueen.pend;

  /// [event] took the last one of them in.
  static bool isSolvedBy(CarromEvent event) => isSolved(
    event.stroke.board,
    isQueenOpen: isQueenOpenAfter(event),
  );

  static bool _has(Iterable<int> ids, CarromColor color) =>
      ids.any((id) => CarromColor.of(id) == color);

  /// [shot] with [pieces] on the board, as the screen shows it. A foul, a
  /// piece of the other side in a pocket, or the last white one before the
  /// queen puts the board back as it was. With [isQueenOpen] this shot has to
  /// cover the queen.
  static CarromEvent play(
    List<CarromPiece> pieces,
    CarromShot shot, {
    bool isQueenOpen = false,
    CarromRun? run,
  }) {
    final done = run ?? CarromPhysics.run(pieces, shot);
    final before = stateOf(pieces, isQueenOpen: isQueenOpen);
    final facts = CarromStroke.of(
      shot,
      game: before.game,
      pieces: pieces,
      seat: 0,
      seats: const [0],
      run: done,
    ).facts;
    final foul = facts.isStrikerIn
        ? CarromFoul.striker
        : facts.isBackHit
        ? CarromFoul.back
        : null;
    final left = done.pieces.map((piece) => piece.id);
    final isTooSoon =
        left.contains(CarromBoard.queen) && !_has(left, CarromColor.white);
    final isWrong =
        foul != null ||
        isTooSoon ||
        _has(facts.pocketed, CarromColor.black);
    final hasWhite = !isWrong && _has(facts.pocketed, CarromColor.white);
    final isQueenIn = !isWrong && facts.pocketed.contains(CarromBoard.queen);
    final queen = !isQueenOpen && !isQueenIn
        ? null
        : hasWhite
        ? CarromQueen.cover
        : isQueenIn
        ? CarromQueen.pend
        : CarromQueen.back;
    final board = isWrong ? pieces : done.pieces;
    return CarromEvent(
      stroke: CarromStroke(
        shot: shot,
        facts: facts,
        board: queen == CarromQueen.back
            ? CarromBoard.placeBack(board, const [CarromBoard.queen])
            : board,
      ),
      before: pieces,
      number: 1,
      verdict: CarromVerdict(
        next: 0,
        foul: foul,
        illegal: foul == null && isTooSoon ? CarromIllegal.last : null,
        queen: queen,
        // Also what only moved: it is set up again as a whole.
        returned: [
          if (isWrong)
            for (final piece in pieces)
              if (!done.pieces.contains(piece)) piece.id,
          if (queen == CarromQueen.back) CarromBoard.queen,
        ],
        shootsAgain: hasWhite || isQueenIn,
      ),
      game: before.game,
    );
  }

  /// The stars for [shots], as the server counts them. Null when they don't
  /// solve it.
  int? starsOf(List<CarromShot> shots) {
    if (shots.isEmpty || shots.length > mostShots) return null;
    var (board, isQueenOpen) = (pieces, false);
    for (final shot in shots) {
      final event = play(board, shot, isQueenOpen: isQueenOpen);
      (board, isQueenOpen) = (event.stroke.board, isQueenOpenAfter(event));
    }
    return isSolved(board, isQueenOpen: isQueenOpen)
        ? starsFor(shots.length)
        : null;
  }
}
