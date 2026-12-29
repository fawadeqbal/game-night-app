import 'package:gn_game_engines/src/carrom/carrom_board.dart';
import 'package:gn_game_engines/src/carrom/carrom_game.dart';
import 'package:gn_game_engines/src/carrom/carrom_stroke.dart';
import 'package:gn_game_engines/src/carrom/carrom_verdict.dart';

/// A stroke as the screens show it, with the board before and after it.
/// [toMap] and [CarromEvent.tryParse] are the server's form.
final class CarromEvent {
  const CarromEvent({
    required this.stroke,
    required this.before,
    required this.number,
    required this.verdict,
    required this.game,
    this.isAuto = false,
  });

  /// Null when [map] isn't a stroke. [game] is any game of these players: the
  /// event brings what changed in it.
  static CarromEvent? tryParse(Map<String, Object?> map, CarromGame game) {
    final stroke = CarromStroke.tryParse(map);
    if (stroke == null) return null;
    return CarromEvent(
      stroke: stroke,
      before: CarromBoard.readPieces(map['before']),
      number: (map['n'] as num?)?.toInt() ?? 1,
      verdict: CarromVerdict.fromMap(map),
      game: game.updated(map),
      isAuto: map['auto'] == true,
    );
  }

  /// Which laws it was judged by, for games that are kept. From before there is
  /// nothing: those had another rack, and other fouls.
  static const law = 2;

  static bool hasLaw(Map<String, Object?> map) => map['law'] == law;

  final CarromStroke stroke;
  final List<CarromPiece> before;

  /// Which board it was played on.
  final int number;
  final CarromVerdict verdict;

  /// The game after it, as far as the event tells: the points, the boards that
  /// were won, the queen and the dues.
  final CarromGame game;

  /// The clock passed the turn, not the player.
  final bool isAuto;

  Map<String, Object?> toMap() => {
    if (stroke.shot case final shot?) 'shot': shot.toMap() else 'pass': true,
    'before': CarromBoard.writePieces(before),
    'board': CarromBoard.writePieces(stroke.board),
    'potted': stroke.facts.pocketed,
    'sk': stroke.facts.isStrikerIn,
    'n': number,
    'auto': isAuto,
    'law': law,
    ...verdict.toMap(),
    ...game.toEventMap(),
  };
}
