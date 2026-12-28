import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/src/carrom/carrom_board.dart';
import 'package:gn_game_engines/src/carrom/carrom_event.dart';
import 'package:gn_game_engines/src/carrom/carrom_game.dart';
import 'package:gn_game_engines/src/carrom/carrom_physics.dart';
import 'package:gn_game_engines/src/carrom/carrom_state.dart';
import 'package:gn_game_engines/src/carrom/carrom_stroke.dart';
import 'package:gn_game_engines/src/carrom/carrom_verdict.dart';

/// A short challenge that teaches one shot: get every white piece in.
///
/// The server has the same list and plays the shots again before it counts
/// one as solved (`training_challenges` and `private.training_stars_for`,
/// migration 0089), so the rules here and there have to be the same.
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

  /// The name the server knows it by.
  String get id => 'carrom-$stage-${'$place'.padLeft(2, '0')}';

  /// After this many shots the try is over.
  int get mostShots => par + mostStars - 1;

  /// For solving it in [shots].
  int starsFor(int shots) => (mostStars - (shots - par)).clamp(0, mostStars);

  /// The game with [pieces] on the board. There is one player, at the bottom
  /// with white. [from] is how many shots there were before.
  static CarromState stateOf(List<CarromPiece> pieces, {int from = 0}) =>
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
          // The striker stays where the last shot left from.
          streak: from,
        ),
        pieces: pieces,
        seats: const [CarromSeat(seat: 0)],
        turn: 0,
        from: from,
      );

  static bool isSolved(List<CarromPiece> pieces) =>
      pieces.every((piece) => CarromColor.of(piece.id) != CarromColor.white);

  /// [shot] with [pieces] on the board, as the screen shows it. A foul or a
  /// piece of the other side in a pocket puts the board back as it was.
  static CarromEvent play(
    List<CarromPiece> pieces,
    CarromShot shot, {
    CarromRun? run,
  }) {
    final done = run ?? CarromPhysics.run(pieces, shot);
    final before = stateOf(pieces);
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
    final isWrong =
        foul != null ||
        facts.pocketed.any((id) => CarromColor.of(id) != CarromColor.white);
    return CarromEvent(
      stroke: CarromStroke(
        shot: shot,
        facts: facts,
        board: isWrong ? pieces : done.pieces,
      ),
      before: pieces,
      number: 1,
      verdict: CarromVerdict(
        next: 0,
        foul: foul,
        // Also what only moved: it is set up again as a whole.
        returned: [
          if (isWrong)
            for (final piece in pieces)
              if (!done.pieces.contains(piece)) piece.id,
        ],
        shootsAgain: !isWrong && facts.pocketed.isNotEmpty,
      ),
      game: before.game,
    );
  }

  /// The stars for [shots], as the server counts them. Null when they don't
  /// solve it.
  int? starsOf(List<CarromShot> shots) {
    if (shots.isEmpty || shots.length > mostShots) return null;
    var board = pieces;
    for (final shot in shots) {
      board = play(board, shot).stroke.board;
    }
    return isSolved(board) ? starsFor(shots.length) : null;
  }
}
