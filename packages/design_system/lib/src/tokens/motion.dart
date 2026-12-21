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

  /// Seats and turn changes: .3 s.
  Duration get turn => _d(300);

  /// A swiped card settling in the middle: .3 s, ease-out.
  Duration get swipe => _d(300);

  /// Breathing glows (the active seat's halo, the roll button): one
  /// breath in and out.
  Duration get seatHalo => _d(1600);
  Duration get rollHalo => _d(1800);

  /// The die turning to its result (and the hop with it): 1.05 s.
  Duration get dieSettle => _d(1050);
  Curve get dieSettleCurve => const Cubic(.2, .75, .25, 1);
  Curve get dieHopCurve => const Cubic(.3, .6, .4, 1);

  /// One turn of the tumble while waiting for a roll: .5 s, linear.
  Duration get dieTumble => _d(500);

  bool get isReduced => _reduced;
}
