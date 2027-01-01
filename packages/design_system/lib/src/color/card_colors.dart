import 'dart:ui';

/// Playing cards and the table they are played on. The same on every board.
abstract final class CardColors {
  static const paper = Color(0xFFFFFDF6);
  static const paperEnd = Color(0xFFF1EBDC);
  static const edge = Color(0x40241608);
  static const black = Color(0xFF1F2430);
  static const red = Color(0xFFD0262F);

  /// The back: a lattice window in the evening.
  static const back = Color(0xFF14566B);
  static const backEnd = Color(0xFF0B3445);
  static const backLine = Color(0xFFE9C272);
  static const backRim = Color(0xFFFDF4DF);

  /// Who is on the jack, the queen and the king.
  static const skin = Color(0xFFD9A374);
  static const skinShade = Color(0xFFB98050);
  static const hair = Color(0xFF2B1B17);
  static const gold = Color(0xFFF0BE4A);
  static const goldShade = Color(0xFFB9811C);
  static const redRobe = Color(0xFFC23A3F);
  static const redRobeEnd = Color(0xFF861F2C);
  static const blackRobe = Color(0xFF2F5E8C);
  static const blackRobeEnd = Color(0xFF1B3657);
  static const redPanel = Color(0xFFFBE6D8);
  static const blackPanel = Color(0xFFE1EAF1);

  static const drop = Color(0x66000000);
  static const near = Color(0x40000000);

  /// Over a card that can't be played now.
  static const veil = Color(0x8F26322F);

  /// Round one that is chosen, and round one that took the trick.
  static const chosen = Color(0xFFFFD34D);

  /// Where a card will lie.
  static const place = Color(0x1FFFFFFF);
  static const placeEdge = Color(0x38FFFFFF);

  /// Of each seat, in a game where everyone plays alone.
  static const seats = [
    Color(0xFFFFC94D),
    Color(0xFF6FD0F5),
    Color(0xFFFF8F6B),
    Color(0xFF9BDB7A),
    Color(0xFFC9A2FF),
    Color(0xFFFF9FC6),
  ];

  /// Of each team, partners across from each other.
  static const teams = [Color(0xFFFFC94D), Color(0xFF6FD0F5)];

  /// Over the felt the cards lie on.
  static const tableEnd = Color(0xFF0C1713);
  static const tableGlow = Color(0x33FFE7B0);
  static const tableEdge = Color(0x99000000);

  /// Behind what there is to choose.
  static const panel = Color(0xF7101B18);
  static const panelEdge = Color(0x33FFFFFF);
  static const keyFill = Color(0xFFFFFBF0);
  static const keyEdge = Color(0xFFCBBF9F);
}
