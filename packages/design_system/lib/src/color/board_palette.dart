import 'dart:ui';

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

/// The 12 boards in the locker, in the web's order.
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
  ),
  emerald(
    BoardPalette(
      felt: Color(0xFF0F5A33),
      felt2: Color(0xFF1D8A50),
      rim: Color(0xFF4A2E18),
    ),
  ),
  ocean(
    BoardPalette(
      felt: Color(0xFF0D3F6B),
      felt2: Color(0xFF1A6AA8),
      rim: Color(0xFF2C2A3A),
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
  ),
  royal(
    BoardPalette(
      felt: Color(0xFF3D145E),
      felt2: Color(0xFF6A2A9A),
      rim: Color(0xFFC8A13A),
      rimDark: Color(0xFF9C7A24),
    ),
  ),
  wood(
    BoardPalette(
      felt: Color(0xFF6B4220),
      felt2: Color(0xFFA5703A),
      rim: Color(0xFF3A2210),
    ),
  ),
  sunset(
    BoardPalette(
      felt: Color(0xFF6E1F3A),
      felt2: Color(0xFFB5483E),
      rim: Color(0xFF3A1220),
    ),
  ),
  sakura(
    BoardPalette(
      felt: Color(0xFF6A1F45),
      felt2: Color(0xFFA8406E),
      rim: Color(0xFF3A1226),
    ),
  ),
  desert(
    BoardPalette(
      felt: Color(0xFF6E3C14),
      felt2: Color(0xFF95581F),
      rim: Color(0xFF3A200A),
    ),
  ),
  arctic(
    BoardPalette(
      felt: Color(0xFF0F4458),
      felt2: Color(0xFF22789A),
      rim: Color(0xFFCFE8F0),
      rimDark: Color(0xFF7FA9B8),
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
  );

  const Board(this.palette);

  final BoardPalette palette;

  /// The board with this id, or [classic] (the web's default) when unknown.
  static Board fromId(String? id) =>
      values.firstWhere((b) => b.name == id, orElse: () => classic);
}
