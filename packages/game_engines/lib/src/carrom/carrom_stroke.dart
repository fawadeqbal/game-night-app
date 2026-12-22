import 'package:gn_game_engines/src/carrom/carrom_board.dart';
import 'package:gn_game_engines/src/carrom/carrom_game.dart';
import 'package:gn_game_engines/src/carrom/carrom_physics.dart';
import 'package:gn_game_engines/src/carrom/carrom_rulebook.dart';
import 'package:gn_game_engines/src/carrom/carrom_verdict.dart';

/// One turn: a shot with everything it did on the board, or no [shot] when the
/// turn passed.
///
/// The phone that shoots works it out with [CarromStroke.of]. The others and
/// the server take its word for where the pieces lie, so all see one board.
final class CarromStroke {
  const CarromStroke({
    required this.shot,
    required this.facts,
    required this.board,
    this.from = 0,
  });

  /// [shot] by [seat] with [pieces] on the board, by the rules of [game].
  factory CarromStroke.of(
    CarromShot shot, {
    required CarromGame game,
    required List<CarromPiece> pieces,
    required int seat,
    required Iterable<int> seats,
    int from = 0,
    CarromRun? run,
  }) {
    final done = run ?? CarromPhysics.run(pieces, shot);
    final facts = _factsOf(done, pieces, game.sideOf(seat));
    final (:left, game: _, verdict: _) = CarromRulebook.stroke(
      game,
      seat,
      facts,
      seats,
    );
    return CarromStroke(
      shot: shot,
      facts: facts,
      board: _settled(done.pieces, left),
      from: from,
    );
  }

  /// The turn of [seat] passes.
  factory CarromStroke.passed({
    required CarromGame game,
    required List<CarromPiece> pieces,
    required int seat,
    required Iterable<int> seats,
  }) => CarromStroke(
    shot: null,
    facts: nothing,
    board: _settled(pieces, CarromRulebook.pass(game, seat, seats).left),
  );

  /// From [toShotMap], as the phone that shot sends it.
  factory CarromStroke.fromShotMap(Map<String, Object?> map) => CarromStroke(
    shot: CarromShot.fromMap(map),
    facts: (
      pocketed: [
        for (final id in map['p']! as List<Object?>) (id! as num).toInt(),
      ],
      isStrikerIn: map['sk'] == true,
      hasTouched: map['t'] == true,
      isBackHit: map['bh'] == true,
    ),
    board: CarromBoard.readPieces(map['board']! as List<Object?>),
    from: (map['from'] as num?)?.toInt() ?? 0,
  );

  /// From a `roll` event. Null when [map] isn't one of Carrom.
  static CarromStroke? tryParse(Map<String, Object?> map) {
    if (map['board'] is! List) return null;
    return CarromStroke(
      shot: switch (map['shot']) {
        final Map<dynamic, dynamic> shot => CarromShot.fromMap(shot.cast()),
        _ => null,
      },
      facts: (
        pocketed: [
          for (final id in map['potted'] as List? ?? const <Object?>[])
            (id! as num).toInt(),
        ],
        isStrikerIn: map['sk'] == true,
        // Told only where it matters, which is the break.
        hasTouched: map['nobreak'] != true,
        isBackHit: map['bh'] == true,
      ),
      board: CarromBoard.readPieces(map['board']),
    );
  }

  static const CarromFacts nothing = (
    pocketed: [],
    isStrikerIn: false,
    hasTouched: false,
    isBackHit: false,
  );

  final CarromShot? shot;
  final CarromFacts facts;

  /// Where the pieces lie after it, with those that came back.
  final List<CarromPiece> board;

  /// The event that left the board as it was before, which the server wants to
  /// know. 0 for a fresh rack.
  final int from;

  static CarromFacts _factsOf(
    CarromRun run,
    List<CarromPiece> before,
    int side,
  ) {
    final hit = run.isBanked
        ? null
        : before.where((piece) => piece.id == run.firstHit).firstOrNull;
    return (
      pocketed: run.pocketed,
      isStrikerIn: run.isStrikerIn,
      hasTouched: run.firstHit != null,
      isBackHit:
          hit != null &&
          CarromBoard.seenFrom(hit.x, hit.y, side).$2 >= CarromBoard.behind,
    );
  }

  static List<CarromPiece> _settled(List<CarromPiece> pieces, List<int> left) {
    final stay = [
      for (final piece in pieces)
        if (left.contains(piece.id)) piece,
    ];
    final there = {for (final piece in stay) piece.id};
    return CarromBoard.placeBack(stay, left.where((id) => !there.contains(id)));
  }

  /// What the server's `carrom_shot` takes.
  Map<String, Object?> toShotMap() => {
    ...shot!.toMap(),
    'p': facts.pocketed,
    'sk': facts.isStrikerIn,
    't': facts.hasTouched,
    'bh': facts.isBackHit,
    'board': CarromBoard.writePieces(board),
    'from': from,
  };
}
