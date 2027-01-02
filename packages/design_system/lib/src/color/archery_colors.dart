import 'dart:ui';

/// The colours of the archery range that aren't in its pictures.
abstract final class ArcheryColors {
  static const shaftDark = Color(0xFF0C0E12);
  static const shaft = Color(0xFF23272E);
  static const shaftShine = Color(0xFF9AA6B8);
  static const steel = Color(0xFF7D8794);
  static const steelShine = Color(0xFFF1F5FA);
  static const nockShine = Color(0x99FFFFFF);
  static const cockVane = Color(0xFFF4F4EE);
  static const shadow = Color(0xFF0B1206);
  static const flag = Color(0xFFFFCF1F);
  static const flagShade = Color(0xFFB07A00);

  /// The sight's ring and the point in it.
  static const ringEdge = Color(0xCCFFFFFF);
  static const point = Color(0xFFFF2B2B);

  /// At full draw, while the arms are fresh.
  static const ready = Color(0xFF7CFF6B);

  /// Where the wind takes the arrow.
  static const drift = Color(0xFFFFFFFF);
  static const driftEdge = Color(0xB3060A12);

  /// The rings of the face, from the outside in.
  static const face = [
    Color(0xFFF4F2EC),
    Color(0xFF1B1C20),
    Color(0xFF1F8FD8),
    Color(0xFFD8202C),
    Color(0xFFFFCB1F),
  ];
  static const straw = Color(0xFFEBD596);
  static const stand = Color(0xFFB98F55);

  /// The arrow that shows the wind, from weak to strong.
  static const calm = Color(0xFFD9F2FF);
  static const strong = Color(0xFFFFB02E);

  /// What stands over the range.
  static const glass = Color(0x99060A12);
  static const glassLine = Color(0x40FFFFFF);

  /// What fills the bar that draws the bow, and once it is all the way back.
  static const drawn = [Color(0xFFFFE9A8), Color(0xFFFFB02E)];
  static const drawnFull = [Color(0xFFB9FFA8), Color(0xFF35C94A)];

  /// Before the pictures are there, and over the top of them, so that words
  /// can be read.
  static const veil = Color(0xFF060A12);
  static const veils = [
    Color(0xB3060A12),
    Color(0x66060A12),
    Color(0x00060A12),
  ];

  /// The vanes of each seat's arrows, and the light nock that goes with it.
  static const vanes = [
    Color(0xFFFFC814),
    Color(0xFF2FA8FF),
    Color(0xFFFF4D5E),
    Color(0xFF35D27C),
  ];
  static const nocks = [
    Color(0xFF8BE04E),
    Color(0xFFFF9438),
    Color(0xFFF2DF3E),
    Color(0xFFF266C4),
  ];
}
