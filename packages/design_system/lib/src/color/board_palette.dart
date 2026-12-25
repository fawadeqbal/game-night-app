import 'dart:ui';

import 'package:gn_design_system/src/looks/table_look.dart';

/// One board's base colours (layer 1 in DESIGN_TOKENS.md, `--b-*` in the
/// web's css/theme.css). Optional keys fall back exactly as the CSS does.
final class BoardPalette {
  const BoardPalette({
    required this.felt,
    required this.felt2,
    required this.rim,
    this.tint,
    this.accent,
    this.accentInk,
    this.feltDark,
    this.felt2Dark,
    this.rimDark,
  });

  final Color felt;
  final Color felt2;
  final Color rim;

  /// Tints cards and text. Defaults to [felt2].
  final Color? tint;

  /// Buttons, toggles and "your turn". Defaults to teal.
  final Color? accent;
  final Color? accentInk;

  /// Hand-picked dark-mode table colours; null means "darken the light one".
  final Color? feltDark;
  final Color? felt2Dark;
  final Color? rimDark;
}

/// The boards in the locker: the web's 12 in its order, then the premium ones,
/// which only this app has.
enum Board {
  classic(
    BoardPalette(
      felt: Color(0xFF9B1B2E),
      felt2: Color(0xFFC42A40),
      rim: Color(0xFF5A3420),
      tint: Color(0xFFB0283C),
      feltDark: Color(0xFF5C0D1A),
      felt2Dark: Color(0xFF7D1426),
      rimDark: Color(0xFF2C1A10),
    ),
    SnakesPalette(
      tiles: [
        Color(0xFFB98A5E),
        Color(0xFF7F9772),
        Color(0xFFC8A466),
        Color(0xFF6F8B98),
        Color(0xFFAE7259),
      ],
      number: Color(0xB82A180A),
      numberHighlight: Color(0x6BFFF0D7),
      grain: 0.55,
    ),
  ),
  emerald(
    BoardPalette(
      felt: Color(0xFF0F5A33),
      felt2: Color(0xFF1A7946),
      rim: Color(0xFF4A2E18),
    ),
    SnakesPalette(
      tiles: [
        Color(0xFF3F8F5C),
        Color(0xFF78B06C),
        Color(0xFF2E7350),
        Color(0xFF9CC77D),
        Color(0xFF4F9A6A),
      ],
      number: Color(0xBF082212),
      numberHighlight: Color(0x59E1FFE6),
      grain: 0.25,
    ),
  ),
  ocean(
    BoardPalette(
      felt: Color(0xFF0D3F6B),
      felt2: Color(0xFF1A6AA8),
      rim: Color(0xFF2C2A3A),
    ),
    SnakesPalette(
      tiles: [
        Color(0xFF3D7FB0),
        Color(0xFF68A8D0),
        Color(0xFF2F6A99),
        Color(0xFF8CC0DE),
        Color(0xFF4A8CBD),
      ],
      number: Color(0xBF061A30),
      numberHighlight: Color(0x59E1F5FF),
      grain: 0.2,
    ),
  ),
  midnight(
    BoardPalette(
      felt: Color(0xFF12121F),
      felt2: Color(0xFF2A2A4A),
      rim: Color(0xFF0A0A10),
      tint: Color(0xFF4A4A8A),
      feltDark: Color(0xFF0C0C16),
      felt2Dark: Color(0xFF1E1E36),
    ),
    SnakesPalette(
      tiles: [
        Color(0xFF2A2A4A),
        Color(0xFF3A3A66),
        Color(0xFF22223C),
        Color(0xFF4A4A80),
        Color(0xFF30305A),
      ],
      number: Color(0xD9F6E7A8),
      numberHighlight: Color(0x66000000),
      grain: 0.15,
    ),
  ),
  royal(
    BoardPalette(
      felt: Color(0xFF3D145E),
      felt2: Color(0xFF6A2A9A),
      rim: Color(0xFFC8A13A),
      rimDark: Color(0xFF9C7A24),
    ),
    SnakesPalette(
      tiles: [
        Color(0xFF6A3A9A),
        Color(0xFF8C5CBC),
        Color(0xFF552C80),
        Color(0xFFA780CC),
        Color(0xFF7647A8),
      ],
      number: Color(0xE6FFECB4),
      numberHighlight: Color(0x731E0028),
      grain: 0.15,
    ),
  ),
  wood(
    BoardPalette(
      felt: Color(0xFF6B4220),
      felt2: Color(0xFF916333),
      rim: Color(0xFF3A2210),
    ),
    SnakesPalette(
      tiles: [
        Color(0xFFB98A5E),
        Color(0xFF7F9772),
        Color(0xFFC8A466),
        Color(0xFF6F8B98),
        Color(0xFFAE7259),
      ],
      number: Color(0xB82A180A),
      numberHighlight: Color(0x6BFFF0D7),
      grain: 0.55,
    ),
  ),
  sunset(
    BoardPalette(
      felt: Color(0xFF6E1F3A),
      felt2: Color(0xFFB5483E),
      rim: Color(0xFF3A1220),
    ),
    SnakesPalette(
      tiles: [
        Color(0xFFE8915A),
        Color(0xFFCF6464),
        Color(0xFFF3B26A),
        Color(0xFFB8507A),
        Color(0xFFDF7A52),
      ],
      number: Color(0xC73A0E18),
      numberHighlight: Color(0x66FFECD7),
      grain: 0.2,
    ),
  ),
  sakura(
    BoardPalette(
      felt: Color(0xFF6A1F45),
      felt2: Color(0xFFA8406E),
      rim: Color(0xFF3A1226),
    ),
    SnakesPalette(
      tiles: [
        Color(0xFFF3B6C9),
        Color(0xFFE895B0),
        Color(0xFFF8CFDB),
        Color(0xFFD97C9C),
        Color(0xFFEFAAC0),
      ],
      number: Color(0xC7500E2C),
      numberHighlight: Color(0x73FFFFFF),
      grain: 0.12,
    ),
  ),
  desert(
    BoardPalette(
      felt: Color(0xFF6E3C14),
      felt2: Color(0xFF95581F),
      rim: Color(0xFF3A200A),
    ),
    SnakesPalette(
      tiles: [
        Color(0xFFD9A86A),
        Color(0xFFC48A4E),
        Color(0xFFE8C38C),
        Color(0xFFB8783E),
        Color(0xFFCF9C5C),
      ],
      number: Color(0xC73C1E06),
      numberHighlight: Color(0x66FFF5E1),
      grain: 0.35,
    ),
  ),
  arctic(
    BoardPalette(
      felt: Color(0xFF0F4458),
      felt2: Color(0xFF1E6C8B),
      rim: Color(0xFFCFE8F0),
      rimDark: Color(0xFF7FA9B8),
    ),
    SnakesPalette(
      tiles: [
        Color(0xFFCFE8F0),
        Color(0xFFA9D4E4),
        Color(0xFFE6F4F9),
        Color(0xFF8FC3D8),
        Color(0xFFBFE0EC),
      ],
      number: Color(0xCC0A3246),
      numberHighlight: Color(0x99FFFFFF),
      grain: 0.08,
    ),
  ),
  galaxy(
    BoardPalette(
      felt: Color(0xFF140C30),
      felt2: Color(0xFF3A2780),
      rim: Color(0xFF0A0618),
      tint: Color(0xFF5A40B0),
      feltDark: Color(0xFF0E0822),
      felt2Dark: Color(0xFF2A1C60),
    ),
    SnakesPalette(
      tiles: [
        Color(0xFF2B1F5C),
        Color(0xFF3D2A86),
        Color(0xFF1F1648),
        Color(0xFF5038A0),
        Color(0xFF30236A),
      ],
      number: Color(0xE6DCD2FF),
      numberHighlight: Color(0x73000000),
      grain: 0.1,
    ),
  ),
  arcade(
    BoardPalette(
      felt: Color(0xFF080818),
      felt2: Color(0xFF1C1C48),
      rim: Color(0xFFFF2BD6),
      tint: Color(0xFF5A2A9A),
      accent: Color(0xFF3FF6FF),
      accentInk: Color(0xFF04252A),
      feltDark: Color(0xFF05050F),
      felt2Dark: Color(0xFF141436),
    ),
    SnakesPalette(
      tiles: [
        Color(0xFF1C1C48),
        Color(0xFF2A1660),
        Color(0xFF14143A),
        Color(0xFF38207A),
        Color(0xFF20204F),
      ],
      number: Color(0xFF3FF6FF),
      numberHighlight: Color(0x8CFF2BD6),
      grain: 0.0,
    ),
  ),
  onyx(
    BoardPalette(
      felt: Color(0xFF0F0E13),
      felt2: Color(0xFF2B2832),
      rim: Color(0xFF8A6526),
      tint: Color(0xFF6B5A3A),
      feltDark: Color(0xFF0A090D),
      felt2Dark: Color(0xFF1E1B24),
    ),
    SnakesPalette(
      tiles: [
        Color(0xFF2B2832),
        Color(0xFFCDBB9C),
        Color(0xFF1B191F),
        Color(0xFFB98A35),
        Color(0xFF3C3745),
      ],
      number: Color(0xFFFFF2BF),
      numberHighlight: Color(0xB3000000),
      grain: 0.05,
    ),
    TableLook.onyx,
  ),
  mughal(
    BoardPalette(
      felt: Color(0xFF0B4232),
      felt2: Color(0xFF16684B),
      rim: Color(0xFFD8CDB4),
      rimDark: Color(0xFFA69C86),
    ),
    SnakesPalette(
      tiles: [
        Color(0xFFF3EFE6),
        Color(0xFFECC6A8),
        Color(0xFFA9CFB4),
        Color(0xFFDCA888),
        Color(0xFFC9D3EC),
      ],
      number: Color(0xCC5B1F16),
      numberHighlight: Color(0x99FFFFFF),
      grain: 0.05,
    ),
    TableLook.mughal,
  ),
  truck(
    BoardPalette(
      felt: Color(0xFF6F0B32),
      felt2: Color(0xFFA81249),
      rim: Color(0xFFC88A12),
    ),
    SnakesPalette(
      tiles: [
        Color(0xFFFFC81E),
        Color(0xFF35B7A8),
        Color(0xFFFF8A3A),
        Color(0xFFF0709F),
        Color(0xFF7DC25B),
      ],
      number: Color(0xD94D0726),
      numberHighlight: Color(0x80FFF8E6),
      grain: 0.1,
    ),
    TableLook.truck,
  );

  const Board(this.palette, this.snakes, [this.table]);

  final BoardPalette palette;

  /// Snakes and ladders tile colours on this board.
  final SnakesPalette snakes;

  /// How a premium board's tables are drawn. Null for the web's boards.
  final TableLook? table;

  /// What a new player wears, and the app before it knows its player. The
  /// server gives new players the same one.
  static const Board standard = midnight;

  /// The board with this id, or [classic] (the web's default) when unknown.
  static Board fromId(String? id) =>
      values.firstWhere((b) => b.name == id, orElse: () => classic);
}

/// Snakes and ladders board colours (`--sk*` in css/theme.css).
final class SnakesPalette {
  const SnakesPalette({
    required this.tiles,
    required this.number,
    required this.numberHighlight,
    required this.grain,
  });

  /// The five tile colours, `sk0` to `sk4`.
  final List<Color> tiles;

  /// Tile numbers, and the light edge under them.
  final Color number;
  final Color numberHighlight;

  /// How strong the wood grain is, 0 to 1.
  final double grain;
}
