import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Gaps and paddings used on the web (DESIGN_TOKENS.md §4), most used first:
/// 8, 6, 10, 4, 12, 2, 14, 3, then 16, 18 and 22 for sections.
abstract final class Space {
  static const double x2 = 2;
  static const double x3 = 3;
  static const double x4 = 4;
  static const double x6 = 6;
  static const double x8 = 8;
  static const double x10 = 10;
  static const double x12 = 12;
  static const double x14 = 14;
  static const double x16 = 16;
  static const double x18 = 18;
  static const double x22 = 22;
  static const double x26 = 26;
}

/// Minimum touch sizes.
abstract final class HitTarget {
  static const double link = 44;
  static const double button = 48;
  static const double mainButton = 54;
  static const double input = 50;
}

/// Card and sheet layout.
abstract final class Surfaces {
  /// `clamp(18px, 3vw, 28px)` for a screen [width] wide.
  static double cardPadding(double width) =>
      math.min(28, math.max(18, width * .03));

  /// `padding: 26px 22px 22px`.
  static const sheetPadding = EdgeInsets.fromLTRB(
    Space.x22,
    Space.x26,
    Space.x22,
    Space.x22,
  );
  static const double sheetMaxWidth = 520;

  /// A sheet is at most this share of the screen height.
  static const double sheetMaxHeight = .88;
}
