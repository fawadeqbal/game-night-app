import 'dart:ui';

/// The board and marks of Tic tac toe: a slate in a wooden frame, as children
/// learn to write on, and chalk. The same on every board.
abstract final class TicTacToeColors {
  /// The chalk of each player.
  static const x = Color(0xFFFF8F6B);
  static const o = Color(0xFF6FD0F5);

  static const frame = Color(0xFF8E5326);
  static const frameLight = Color(0x40FFD9A8);
  static const frameEdge = Color(0x59000000);
  static const grain = Color(0x2E5A2D0C);
  static const slate = Color(0xFF33413F);
  static const slateEnd = Color(0xFF212C2B);
  static const slateEdge = Color(0x80000000);

  /// What was wiped off before.
  static const dust = Color(0x0FFFFFFF);

  /// The lines between the cells.
  static const line = Color(0xD9F3EEDF);

  /// The line through three in a row.
  static const won = Color(0xFFFFE08A);

  static const boardFoot = Color(0xFF1A0A04);
  static const boardDrop = Color(0x99000000);
  static const boardNear = Color(0x66000000);

  /// Over the felt the board lies on.
  static const tableEnd = Color(0xFF140C06);
  static const tableGlow = Color(0x2EFFD696);
  static const tableEdge = Color(0x99000000);
}
