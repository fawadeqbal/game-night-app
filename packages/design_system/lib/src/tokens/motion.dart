import 'package:material_ui/material_ui.dart';

/// Animation timings from the web (DESIGN_TOKENS.md §4). Read them through
/// [Motion.of] so every animation honours the system's reduced motion
/// setting, as all 24 of the web's reduced-motion rules do.
@immutable
final class Motion {
  const Motion._(this._reduced);

  /// The timings where [context] is: all zero when the player asked the
  /// system for less motion.
  factory Motion.of(BuildContext context) =>
      Motion._(MediaQuery.disableAnimationsOf(context));

  /// Full timings, for tests and previews.
  static const full = Motion._(false);

  /// No movement.
  static const reduced = Motion._(true);

  final bool _reduced;

  Duration _d(int ms) => _reduced ? Duration.zero : Duration(milliseconds: ms);

  /// Button press: transform .12 s.
  Duration get press => _d(120);

  /// Fades: opacity .2 s.
  Duration get fade => _d(200);

  /// Glows and highlights: .25 s.
  Duration get glow => _d(250);

  /// Sheets slide up over .25 s, ease-out.
  Duration get sheet => _d(250);
  Curve get sheetCurve => Curves.easeOut;

  bool get isReduced => _reduced;
}
