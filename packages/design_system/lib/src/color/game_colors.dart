import 'package:gn_design_system/src/color/board_palette.dart';
import 'package:gn_design_system/src/color/oklab.dart';
import 'package:material_ui/material_ui.dart';

const _black = Color(0xFF000000);
const _white = Color(0xFFFFFFFF);
const _defaultAccent = Color(0xFF2EC4B6);
const _defaultAccentInk = Color(0xFF06302C);

/// Every semantic colour (layer 3 in DESIGN_TOKENS.md), worked out from a
/// board and a mode exactly as css/theme.css does. Widgets read colours only
/// from here: `GameColors.of(context).card`.
@immutable
final class GameColors extends ThemeExtension<GameColors> {
  const GameColors({
    required this.board,
    required this.felt,
    required this.felt2,
    required this.rim,
    required this.tint,
    required this.card,
    required this.soft,
    required this.line,
    required this.ink,
    required this.muted,
    required this.shade,
    required this.trophy,
    required this.trophyHi,
    required this.accent,
    required this.accentInk,
    required this.accentText,
    required this.accentSoft,
    required this.bad,
  });

  /// The tokens for [of] in light or dark [mode].
  factory GameColors.resolve(Board of, Brightness mode) {
    final board = of.palette;
    final dark = mode == Brightness.dark;
    Color pick(Color light, Color darkColor) => dark ? darkColor : light;
    final tint = board.tint ?? board.felt2;
    final accent = board.accent ?? _defaultAccent;
    final card = pick(
      mixOklab(tint, const Color(0xFFFFFBF0), .04),
      mixOklab(tint, const Color(0xFF121016), .24),
    );
    return GameColors(
      board: of,
      felt: pick(
        board.felt,
        board.feltDark ?? mixOklab(board.felt, _black, .74),
      ),
      felt2: pick(
        board.felt2,
        board.felt2Dark ?? mixOklab(board.felt2, _black, .74),
      ),
      rim: pick(board.rim, board.rimDark ?? mixOklab(board.rim, _black, .76)),
      tint: tint,
      card: card,
      soft: pick(
        mixOklab(tint, const Color(0xFFF8EFE2), .08),
        mixOklab(tint, const Color(0xFF18151B), .30),
      ),
      line: pick(
        mixOklab(tint, const Color(0xFFEEE0CF), .13),
        mixOklab(tint, const Color(0xFF221E26), .38),
      ),
      ink: pick(
        mixOklab(tint, const Color(0xFF1C1315), .16),
        mixOklab(tint, const Color(0xFFF8F1EC), .06),
      ),
      muted: pick(
        mixOklab(tint, const Color(0xFF6A5A5C), .30),
        mixOklab(tint, const Color(0xFFC2B5B7), .18),
      ),
      shade: mixOklab(board.felt, const Color(0xFF07050A), .30),
      trophy: mixOklab(board.felt, const Color(0xFF2C1A10), .30),
      trophyHi: mixOklab(board.felt2, const Color(0xFF5A3826), .28),
      accent: accent,
      accentInk: board.accentInk ?? _defaultAccentInk,
      accentText: pick(
        mixOklab(accent, _black, .52),
        mixOklab(accent, _white, .62),
      ),
      accentSoft: mixOklab(accent, card, dark ? .22 : .16),
      bad: pick(const Color(0xFFC0392B), const Color(0xFFFF7A6B)),
    );
  }

  /// The same tokens on a light surface (gold, teal and light cards and
  /// buttons). These keep their light-mode text colours on every board and
  /// in dark mode, so text stays readable on them (the web's long `:is(...)`
  /// rule near the end of css/app.css).
  GameColors get onLight => GameColors(
    board: board,
    felt: felt,
    felt2: felt2,
    rim: rim,
    tint: tint,
    card: const Color(0xFFFFFAF1),
    soft: const Color(0x142A1418),
    line: const Color(0x242A1418),
    ink: const Color(0xFF2A1418),
    muted: const Color(0xFF4A2A2E),
    shade: shade,
    trophy: trophy,
    trophyHi: trophyHi,
    accent: accent,
    accentInk: accentInk,
    accentText: accentText,
    accentSoft: accentSoft,
    bad: const Color(0xFF8F1D12),
  );

  /// The tokens in force where [context] is. Every app theme carries them.
  static GameColors of(BuildContext context) =>
      Theme.of(context).extension<GameColors>()!;

  /// The board these colours come from (Galaxy and Arcade also change
  /// what the felt draws).
  final Board board;

  /// The table and the page behind everything.
  final Color felt;
  final Color felt2;
  final Color rim;

  /// The board colour that tints cards and text.
  final Color tint;

  /// Surfaces: cards, sheets, rows and dividers.
  final Color card;
  final Color soft;
  final Color line;

  /// Text on those surfaces.
  final Color ink;
  final Color muted;

  /// Dark see-through layers over the table.
  final Color shade;

  /// Tournament wood: cups, trophy cards and badges.
  final Color trophy;
  final Color trophyHi;

  /// Action colours.
  final Color accent;
  final Color accentInk;
  final Color accentText;
  final Color accentSoft;

  /// Errors and losses.
  final Color bad;

  // Colours that mean the same thing on every board.
  static const gold = Color(0xFFFFC94D);
  static const goldInk = Color(0xFF2A1418);

  /// A button that is paid with gems (`.gemb`).
  static const gem = Color(0xFF93E1F7);
  static const gemInk = Color(0xFF0B3C50);
  static const gemEdge = Color(0xFF2F8FAE);

  static const goldEdge = Color(0xFFB8862A);

  /// WhatsApp's own green, and text on it.
  static const whatsApp = Color(0xFF25D366);
  static const whatsAppInk = Color(0xFF06301A);
  static const onFelt = Color(0xFFFFFFFF);

  /// How strong second lines on the felt are. Any less is hard to read on
  /// the lighter boards.
  static const double onFeltSoft = .92;
  static const die = Color(0xFFFFFAF0);
  static const pip = Color(0xFF1D1416);
  static const redDot = Color(0xFFFF4D5E);

  List<Color> get _all => [
    felt, felt2, rim, tint, card, soft, line, ink, muted, shade, trophy, //
    trophyHi, accent, accentInk, accentText, accentSoft, bad,
  ];

  static GameColors _fromList(Board board, List<Color> c) => GameColors(
    board: board,
    felt: c[0],
    felt2: c[1],
    rim: c[2],
    tint: c[3],
    card: c[4],
    soft: c[5],
    line: c[6],
    ink: c[7],
    muted: c[8],
    shade: c[9],
    trophy: c[10],
    trophyHi: c[11],
    accent: c[12],
    accentInk: c[13],
    accentText: c[14],
    accentSoft: c[15],
    bad: c[16],
  );

  /// Board changes swap the whole set; there are no partial copies.
  @override
  GameColors copyWith() => this;

  /// Cross-fades every token, so switching boards or modes animates.
  @override
  GameColors lerp(GameColors? other, double t) {
    if (other == null) return this;
    final a = _all;
    final b = other._all;
    return _fromList(t < .5 ? board : other.board, [
      for (var i = 0; i < a.length; i++) Color.lerp(a[i], b[i], t)!,
    ]);
  }
}
