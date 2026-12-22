import 'dart:ui';

/// What a piece of Kat is painted with.
typedef KatPieceColors = ({Color body, Color edge, Color ring, Color shine});

/// The board and pieces of Kat (`.gs.kat` in css/kat.css): village wood, the
/// same on every board.
abstract final class KatColors {
  static const light = (
    body: Color(0xFFE9DCC2),
    edge: Color(0xFFA8916A),
    ring: Color(0x8CA8916A),
    shine: Color(0x73FFFFFF),
  );
  static const dark = (
    body: Color(0xFF241A17),
    edge: Color(0xFF060403),
    ring: Color(0xE65B4A44),
    shine: Color(0x38FFFFFF),
  );

  /// Under a piece, and further out where it is lifted.
  static const pieceFoot = Color(0x59000000);
  static const pieceShadow = Color(0x73000000);

  static const frame = Color(0xFF8E5326);
  static const frameEdge = Color(0x59000000);
  static const grain = Color(0x2E5A2D0C);
  static const wood = Color(0xFFE2B27A);
  static const woodEdge = Color(0x33000000);
  static const line = Color(0xFF3B1D0A);
  static const lineLight = Color(0x38FFFFFF);

  /// A point where a piece can go, and a piece that can.
  static const open = Color(0xFFFFE082);
  static const chosen = Color(0xFFFFFFFF);

  /// A piece that can be taken, at rest and at its brightest.
  static const taken = Color(0xFFFF4D3D);
  static const takenBright = Color(0xFFFF9A8A);

  /// The line of a mill as it closes.
  static const mill = Color(0xFFFFD34D);

  static const boardFoot = Color(0xFF1A0A04);
  static const boardDrop = Color(0x99000000);
  static const boardNear = Color(0x66000000);

  /// Over the felt the board lies on.
  static const table = Color(0xFF1D130C);
  static const tableEnd = Color(0xFF140C06);
  static const tableGlow = Color(0x2EFFD696);
  static const tableEdge = Color(0x99000000);
  static const thread = Color(0x05FFFFFF);
  static const none = Color(0x00000000);
}
