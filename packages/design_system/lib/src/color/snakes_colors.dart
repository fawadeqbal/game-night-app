import 'dart:ui';

/// What a snake is painted with.
typedef SnakeSkin = ({Color body, Color marks, Color belly, Color eye});

/// The snakes and ladders themselves, the same on every board. The tiles come
/// from the board's `SnakesPalette`.
abstract final class SnakesColors {
  static const light = Color(0xFFFFFFFF);
  static const dark = Color(0xFF000000);

  static const skins = <SnakeSkin>[
    // Green tree python.
    (
      body: Color(0xFF5B7F2E),
      marks: Color(0xFF22340D),
      belly: Color(0xFFC4D98A),
      eye: Color(0xFFF2D34A),
    ),
    // Copperhead.
    (
      body: Color(0xFFB0612A),
      marks: Color(0xFF4A2008),
      belly: Color(0xFFF0BD86),
      eye: Color(0xFFFFD34D),
    ),
    // Olive.
    (
      body: Color(0xFF8D7C2A),
      marks: Color(0xFF3B320A),
      belly: Color(0xFFE6D68A),
      eye: Color(0xFFF6E27A),
    ),
    // Red rat snake.
    (
      body: Color(0xFFA3392B),
      marks: Color(0xFF3D0F08),
      belly: Color(0xFFF0A184),
      eye: Color(0xFFFFD34D),
    ),
    // Slate.
    (
      body: Color(0xFF4B6A8C),
      marks: Color(0xFF182A3E),
      belly: Color(0xFFAAC3DC),
      eye: Color(0xFFF2D34A),
    ),
    // Brown.
    (
      body: Color(0xFF7A5232),
      marks: Color(0xFF2C1A0C),
      belly: Color(0xFFD6B48A),
      eye: Color(0xFFFFCF5A),
    ),
    // Emerald.
    (
      body: Color(0xFF3F7B62),
      marks: Color(0xFF10301F),
      belly: Color(0xFFA9DCC0),
      eye: Color(0xFFF2D34A),
    ),
    // Purple.
    (
      body: Color(0xFF6B4B7D),
      marks: Color(0xFF261530),
      belly: Color(0xFFCDB0DC),
      eye: Color(0xFFFFD34D),
    ),
  ];

  static const eyeLight = Color(0xFFFFF6C0);
  static const eyeEdge = Color(0xFF8A5A10);
  static const pupil = Color(0xFF050505);
  static const nostril = Color(0xFF120A04);
  static const tongue = Color(0xFFB5122A);
  static const scaleDark = Color(0x4D000000);
  static const scaleLight = Color(0x33FFFFFF);

  /// Under the snakes and the ladders.
  static const shadow = Color(0x80120A04);

  static const railEdge = Color(0xFF4A2A12);
  static const wood = [Color(0xFFA8703C), Color(0xFF8A5629), Color(0xFFA8703C)];
  static const railLight = Color(0xCCE2B07A);
  static const rung = Color(0xFF5A3519);
  static const rungLight = Color(0xFFC8915A);

  static const goalTile = Color(0xFFD6A43C);
  static const crown = Color(0xFFF6DC8A);
  static const crownBand = Color(0xFFE9C66A);
  static const crownEdge = Color(0xFF6B4510);
  static const crownGem = Color(0xFFB5122A);
  static const start = Color(0xB32A180A);
  static const tileLight = Color(0x38FFF0D2);
  static const tileDark = Color(0x471E0F05);

  /// Even dust over the tiles, and the lamp over everything.
  static const dust = Color(0x14000000);
  static const lamp = [Color(0x33FFF4DC), Color(0x00FFF4DC), Color(0x61000000)];

  static const trail = Color(0x29FFFFFF);
  static const trailEnd = Color(0x52FFFFFF);
  static const trailEdge = Color(0x8CFFFFFF);

  /// The plain wooden frame round the tiles.
  static const frame = [
    Color(0xFF6B3F1F),
    Color(0xFF5A3319),
    Color(0xFF74461F),
    Color(0xFF5E361A),
    Color(0xFF6E4220),
  ];
  static const frameShine = [
    Color(0x47FFE6BE),
    Color(0x00FFE6BE),
    Color(0x00000000),
    Color(0x59000000),
  ];
  static const frameTop = Color(0x59FFE1B4);
  static const frameBottom = Color(0x66000000);
  static const frameDrop = Color(0x99000000);
  static const frameNear = Color(0x66000000);
  static const frameFoot = Color(0xFF1A0E06);
  static const arcadeEdge = Color(0xFFFF2BD6);
  static const arcadeGlow = Color(0x99FF2BD6);
  static const groove = Color(0xFF2C170A);
  static const grooveLight = Color(0x1FFFDCAA);

  /// The wooden table under the board.
  static const table = [
    Color(0xFF3D2616),
    Color(0xFF2B1A0F),
    Color(0xFF24150C),
  ];
  static const tableDark = Color(0xFF2A1A10);
  static const none = Color(0x00000000);
  static const boardGap = Color(0x1F000000);
  static const boardLight = Color(0x08FFDCAA);
  static const boardShade = Color(0x14000000);
  static const tableGlow = Color(0x29FFD6A0);
  static const tableEdge = Color(0x8C000000);

  static const pawnShadow = Color(0x9E0A0500);
  static const pawnGlow = [
    Color(0xBFFFF0BE),
    Color(0x59FFD678),
    Color(0x00FFD678),
  ];
  static const badge = Color(0xFF1B120B);
  static const tagInk = Color(0xFF17120B);
  static const tagShadow = Color(0x59000000);
}
