import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Font sizes in use on the web (DESIGN_TOKENS.md §3), smallest first.
/// Screens keep the web's size for each element; these are the only sizes.
abstract final class FontSizes {
  static const double caption = 11;
  static const double chip = 11.5;
  static const double small = 12;
  static const double dock = 12.5;
  static const double label = 13;
  static const double body = 14;
  static const double bodyL = 15;
  static const double base = 16;
  static const double title = 17;
  static const double titleL = 18;
  static const double button = 20;
  static const double h3 = 20;
  static const double h2 = 22;
  static const double h2L = 24;
  static const double h1 = 26;
  static const double h1L = 30;
}

/// The families, bundled with this package so the look is the same
/// offline and nothing flashes while a font loads.
abstract final class GameFonts {
  static const display = 'LilitaOne';
  static const body = 'Nunito';
  static const urdu = 'NotoNastaliqUrdu';
  static const package = 'gn_design_system';

  /// For what the fonts of the design don't have. A phone brings its own small
  /// pictures.
  static const others = [
    urdu,
    if (kIsWeb) ...['NotoColorEmoji', 'NotoSymbols'],
  ];

  /// Nunito weights the app ships (the web loads the same four).
  static const medium = FontWeight.w500;
  static const bold = FontWeight.w700;
  static const extraBold = FontWeight.w800;
  static const black = FontWeight.w900;
}

/// Text styles. Colour comes from the surrounding theme, never from here.
/// Leading is split evenly above and below, as CSS `line-height` does.
abstract final class GameType {
  /// Lilita One: titles, buttons and numbers. Headings on the web use line
  /// height 1.05 and letter spacing 0.01em.
  static TextStyle display(double size, {double letterSpacing = .01}) =>
      TextStyle(
        fontFamily: GameFonts.display,
        fontFamilyFallback: GameFonts.others,
        package: GameFonts.package,
        fontSize: size,
        fontWeight: FontWeight.w400,
        height: 1.05,
        leadingDistribution: TextLeadingDistribution.even,
        letterSpacing: size * letterSpacing,
      );

  /// Nunito body text. The web's base is 16 px with line height 1.5; its
  /// "normal" weight resolves to 500, the lightest weight it loads.
  static TextStyle body(
    double size, {
    FontWeight weight = GameFonts.medium,
    double height = 1.5,
  }) => TextStyle(
    fontFamily: GameFonts.body,
    fontFamilyFallback: GameFonts.others,
    package: GameFonts.package,
    fontSize: size,
    fontWeight: weight,
    height: height,
    // Set, so Material's default letter spacing never leaks in.
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// `.btn`: Lilita One 20 px, letter spacing 0.02em.
  static TextStyle get button =>
      display(FontSizes.button, letterSpacing: .02).copyWith(height: 1.2);

  /// The Material text theme built from these styles, for widgets that
  /// read `Theme.of(context).textTheme`.
  static TextTheme textTheme(Color ink) => TextTheme(
    displayLarge: display(FontSizes.h1L),
    displayMedium: display(FontSizes.h1),
    displaySmall: display(FontSizes.h2L),
    headlineLarge: display(FontSizes.h2),
    headlineMedium: display(FontSizes.h3),
    headlineSmall: display(FontSizes.titleL),
    titleLarge: body(FontSizes.titleL, weight: GameFonts.extraBold),
    titleMedium: body(FontSizes.base, weight: GameFonts.extraBold),
    titleSmall: body(FontSizes.body, weight: GameFonts.extraBold),
    bodyLarge: body(FontSizes.base),
    bodyMedium: body(FontSizes.body),
    bodySmall: body(FontSizes.small),
    labelLarge: body(FontSizes.label, weight: GameFonts.bold),
    labelMedium: body(FontSizes.small, weight: GameFonts.bold),
    labelSmall: body(FontSizes.caption, weight: GameFonts.bold),
  ).apply(bodyColor: ink, displayColor: ink);
}

/// Urdu letters climb above their line and hang below it, so lines that sit
/// close together in English need more room.
abstract final class TallScript {
  static bool of(BuildContext context) =>
      Directionality.of(context) == TextDirection.rtl;

  /// What goes between a title and the line under it, on top of [usual].
  static double gap(BuildContext context, [double usual = 0]) =>
      of(context) ? usual + 7 : usual;

  /// A size for one large word in a box of a fixed height.
  static double fit(BuildContext context, double size) =>
      of(context) ? size * .78 : size;
}
