import 'dart:ui';

/// What a disc of Carrom is painted with.
typedef CarromDiscColors = ({
  Color light,
  Color body,
  Color edge,
  Color groove,
  Color shine,
});

/// The board and pieces of Carrom (js/games/carrom.js, css/carrom.css). They
/// are the same on every board.
abstract final class CarromColors {
  static const white = (
    light: Color(0xFFFFFDF6),
    body: Color(0xFFEFE3C8),
    edge: Color(0xFFB9A47C),
    groove: Color(0x8C785F37),
    shine: Color(0xFFFFFFFF),
  );
  static const black = (
    light: Color(0xFF5A5050),
    body: Color(0xFF2A2424),
    edge: Color(0xFF0C0909),
    groove: Color(0x29FFFFFF),
    shine: Color(0x8CFFFFFF),
  );
  static const queen = (
    light: Color(0xFFFF7A6A),
    body: Color(0xFFC81E24),
    edge: Color(0xFF6E0A0C),
    groove: Color(0x80460000),
    shine: Color(0xE6FFE6DC),
  );

  /// The band on the striker, by the side that shoots.
  static const teams = [Color(0xFF2EC4B6), Color(0xFFFFC94D)];

  static const striker = [
    Color(0xFFFFFFFF),
    Color(0xFFE4EEF4),
    Color(0xFF9FB2C0),
  ];
  static const strikerEdge = Color(0x8C5A6E82);
  static const strikerRing = Color(0x59FFFFFF);
  static const discShadow = Color(0x732A1404);

  /// Round the striker where it lies on a piece.
  static const blocked = Color(0xFFFF3B30);

  static const frame = [
    Color(0xFF6E2F16),
    Color(0xFF4A1D0C),
    Color(0xFF2E1206),
  ];
  static const frameLine = Color(0x38FFC896);
  static const frameInner = Color(0xFF1E0B04);
  static const surface = [
    Color(0xFFF3DCAA),
    Color(0xFFE7C488),
    Color(0xFFD6AD6C),
  ];
  static const surfaceEdge = Color(0x8C1E0C04);
  static const lampNear = Color(0x61FFF6E0);
  static const lampNone = Color(0x00FFF6E0);
  static const lampFar = Color(0x4D3A1C06);
  static const line = Color(0xFF2A140A);
  static const circle = Color(0x6BA52D1E);
  static const starRed = Color(0x21A01E1E);
  static const starDark = Color(0x1428140A);
  static const pocketRim = Color(0x8C3A2414);
  static const pocket = [
    Color(0xFF000000),
    Color(0xFF0D0705),
    Color(0xFF24150C),
  ];
  static const pocketLine = Color(0xFF120804);
  static const pocketShine = Color(0x29FFDCAA);

  /// The line of a shot, and of one that would be a foul.
  static const aim = Color(0xFFFFFFFF);
  static const aimEdge = Color(0x52281204);
  static const aimGhost = Color(0x29FFFFFF);
  static const foul = Color(0xFFFF5A4A);
  static const foulGhost = Color(0x2EFF5A4A);

  static const boardFoot = Color(0xFF1A0A04);
  static const boardDrop = Color(0xA6000000);
  static const boardNear = Color(0x73000000);

  /// The power bar and the wheel at the board's sides.
  static const groove = [
    Color(0xFF24130A),
    Color(0xFF3B2011),
    Color(0xFF24130A),
  ];
  static const grooveShade = Color(0xBF000000);
  static const grooveLine = Color(0x33FFD6A0);
  static const grooveDrop = Color(0x73000000);
  static const power = [
    Color(0xFF6FE07F),
    Color(0xFFFFD23F),
    Color(0xFFFF5A4A),
  ];
  static const knobInk = Color(0xFF174A40);
  static const knobDrop = Color(0x8C000000);
  static const wheel = [
    Color(0xFF161616),
    Color(0xFF4D4D4D),
    Color(0xFF161616),
  ];
  static const wheelNotch = Color(0x47FFFFFF);

  /// The rail the striker slides on.
  static const rail = [Color(0xFF8A4A24), Color(0xFF5A2A10)];
  static const railShade = Color(0x8C000000);
  static const railLight = Color(0x40FFDCB4);

  static const table = [
    Color(0xFF183A31),
    Color(0xFF10271F),
    Color(0xFF0B1B16),
  ];
  static const tableGap = Color(0xFF10241F);
  static const tableGlow = Color(0x33FFE2AA);
  static const tableEdge = Color(0x99000000);
}
