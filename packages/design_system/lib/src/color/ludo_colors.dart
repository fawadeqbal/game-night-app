import 'dart:ui';

/// What is drawn over the pictures of a Ludo board. The board itself, the
/// pieces and the die are `tools/art/ludo`.
abstract final class LudoColors {
  /// The four corners, clockwise from the bottom left, bright enough to read
  /// on every table.
  static const corners = [
    Color(0xFF2FC46D),
    Color(0xFFFFC22E),
    Color(0xFF4B9BFF),
    Color(0xFFFF5A66),
  ];

  /// Round a piece that can go, and round the yard of who is on turn.
  static const chosen = Color(0xFFFFC94D);
  static const chosenGlow = Color(0x66FFC94D);

  /// Round a piece that would be sent back.
  static const danger = Color(0xFFFF3B4E);
  static const dangerGlow = Color(0x66FF3B4E);

  /// The way there.
  static const way = Color(0xE6FFF6DC);

  /// A place in a player's card for a piece that isn't home yet.
  static const waiting = Color(0x33FFFFFF);
  static const edge = Color(0xFFFFFFFF);
  static const partnerInk = Color(0xFF06302C);
  static const partner = Color(0xFF2EC4B6);

  /// On the cloth the board lies on.
  static const tableGlow = Color(0x33FFE2AA);
  static const tableEdge = Color(0x99000000);
}
