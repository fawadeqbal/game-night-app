import 'dart:ui';

/// What a disc of Carrom is painted with.
typedef CarromDiscColors = ({
  Color light,
  Color body,
  Color edge,
  Color groove,
  Color shine,
});

/// The board and pieces of Carrom. The pieces are those of the web app
/// (js/games/carrom.js, css/carrom.css); the board has gone its own way. They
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

  /// The four rails of the frame, from the top one round with the clock: each
  /// from its outer edge to the cushion. The light comes from the top left.
  static const rails = [
    [Color(0xFF9A5128), Color(0xFF6E3216), Color(0xFF4E200D)],
    [Color(0xFF63290F), Color(0xFF57240F), Color(0xFF43190A)],
    [Color(0xFF55220E), Color(0xFF4C1E0C), Color(0xFF3C1608)],
    [Color(0xFF8A4723), Color(0xFF662E14), Color(0xFF4A1E0C)],
  ];

  /// Where two rails meet, and the light along the outer edge.
  static const railJoint = Color(0x80200A02);
  static const railEdge = Color(0x40FFD2A0);

  /// The brass line let into the frame, and its groove.
  static const inlay = Color(0xFFD9A55C);
  static const inlayGroove = Color(0x73200A02);

  /// The cushion that things bounce off.
  static const cushion = [
    Color(0xFF4A200F),
    Color(0xFF693218),
    Color(0xFFA05A2E),
  ];
  static const cushionEdge = Color(0xFF1C0A04);
  static const cushionShadow = Color(0x801E0C04);
  static const cushionFoot = Color(0x4D1E0C04);

  static const surface = [
    Color(0xFFF6E2B6),
    Color(0xFFEBCB92),
    Color(0xFFDDB678),
  ];

  /// How much of the picture of the grain shows on it.
  static const bedGrain = Color(0xCC000000);
  static const lampNear = Color(0x61FFF6E0);
  static const lampNone = Color(0x00FFF6E0);
  static const lampFar = Color(0x3D3A1C06);
  static const line = Color(0xFF2A140A);

  /// The red circles, flat so that none looks like the queen, and the bare
  /// wood round them.
  static const circle = Color(0x9EB23A28);
  static const circleEdge = Color(0x73701810);
  static const circleBed = Color(0xFFE9C68B);

  /// The points of the star, each with a side in the light and one in shade.
  static const starRed = [Color(0x24A01E1E), Color(0x4DA01E1E)];
  static const starDark = [Color(0x1428140A), Color(0x3328140A)];
  static const pocketEdge = Color(0xFF2A1006);
  static const pocketRim = [
    Color(0xFF5A2C14),
    Color(0xFF8E5128),
    Color(0xFFC98A4C),
  ];
  static const pocket = [
    Color(0xFF000000),
    Color(0xFF0B0604),
    Color(0xFF3A2113),
  ];

  /// The line of a shot.
  static const aim = Color(0xFFFFFFFF);
  static const aimEdge = Color(0x80281204);
  static const aimGhost = Color(0x29FFFFFF);

  static const boardFoot = Color(0xFF1A0A04);
  static const boardDrop = Color(0xA6000000);
  static const boardNear = Color(0x73000000);

  /// The power bar and the wheel beside the board: a case of the frame's wood,
  /// a brass line, and the slot in it.
  static const caseWood = [
    Color(0xFF9A5128),
    Color(0xFF6E3216),
    Color(0xFF43190A),
  ];
  static const slot = [Color(0xFF120804), Color(0xFF24130A), Color(0xFF120804)];
  static const slotShade = Color(0xBF000000);
  static const caseDrop = Color(0x73000000);

  /// The marks at every quarter of the power.
  static const powerMark = Color(0x66FFE2B0);
  static const power = [
    Color(0xFF6FE07F),
    Color(0xFFFFD23F),
    Color(0xFFFF5A4A),
  ];
  static const knobInk = Color(0xFF174A40);
  static const knobDrop = Color(0x8C000000);

  /// The steel of the wheel, from its upper end to its lower one, and one of
  /// its teeth: the gap, and the light on the edge under it.
  static const wheel = [
    Color(0xFF0B0B0D),
    Color(0xFF45474D),
    Color(0xFF8D9199),
    Color(0xFF45474D),
    Color(0xFF0B0B0D),
  ];
  static const wheelGap = Color(0xD9000000);
  static const wheelLight = Color(0x73FFFFFF);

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
