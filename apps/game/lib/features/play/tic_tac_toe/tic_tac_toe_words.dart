import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// Tic tac toe as the players read it.
extension TicTacToeWords on AppLocalizations {
  /// The marks are the same letters in every language.
  String signOf(TicTacToeMark mark) => mark.name.toUpperCase();

  String endsWith(TicTacToeEnd end) => switch (end) {
    TicTacToeEnd.row => katEndRow,
    TicTacToeEnd.full => tttEndFull,
  };

  /// Who won, as it jumps out of the board. [winner] is null for you.
  String wonRow(TicTacToeEvent event, {String? winner}) => event.winner == null
      ? katDraw
      : winner == null
      ? snkPopWin
      : resultWins(winner);

  String cellName(int cell) => switch (cell) {
    0 => tttTopLeft,
    1 => tttTop,
    2 => tttTopRight,
    3 => tttLeft,
    4 => tttMiddle,
    5 => tttRight,
    6 => tttBottomLeft,
    7 => tttBottom,
    _ => tttBottomRight,
  };

  /// A cell for a screen reader, such as "Top left: X".
  String cellOf(int cell, TicTacToeMark? mark) => mark == null
      ? katPointEmpty(cellName(cell))
      : katPointPiece(cellName(cell), signOf(mark));
}
