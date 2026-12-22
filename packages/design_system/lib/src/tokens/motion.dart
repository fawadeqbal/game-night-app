import 'package:gn_design_system/src/tokens/graphics.dart';
import 'package:material_ui/material_ui.dart';

/// Animation timings from the web (DESIGN_TOKENS.md §4). Read them through
/// [Motion.of] so every animation honours the system's reduced motion
/// setting, as all 24 of the web's reduced-motion rules do.
@immutable
final class Motion {
  const Motion._(this._reduced, [this._pace = 1, this._light = false]);

  /// The timings where [context] is: all zero when the player asked the
  /// system for less motion, and longer or shorter under a [MotionPace].
  factory Motion.of(BuildContext context) => Motion._(
    MediaQuery.disableAnimationsOf(context),
    MotionPace.of(context),
    Graphics.isLightOf(context),
  );

  /// Full timings, for tests and previews.
  static const full = Motion._(false);

  /// No movement.
  static const reduced = Motion._(true);

  final bool _reduced;
  final double _pace;
  final bool _light;

  Duration _d(int ms) =>
      _reduced ? Duration.zero : paced(Duration(milliseconds: ms));

  /// How long something that takes [time] in a game takes here.
  Duration paced(Duration time) => time * _pace;

  /// From one screen to the next, and back, which is quicker still.
  static const open = Duration(milliseconds: 220);
  static const close = Duration(milliseconds: 160);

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

  /// Two players sliding in from the sides until they touch: .5 s.
  Duration get meet => _d(500);

  /// Breathing glows (the active seat's halo, the roll button): one
  /// breath in and out.
  Duration get seatHalo => hasExtras ? _d(1600) : Duration.zero;
  Duration get rollHalo => hasExtras ? _d(1800) : Duration.zero;

  /// The die turning to its result (and the hop with it): 1.05 s.
  Duration get dieSettle => _d(1050);
  Curve get dieSettleCurve => const Cubic(.2, .75, .25, 1);
  Curve get dieHopCurve => const Cubic(.3, .6, .4, 1);

  /// One turn of the tumble while waiting for a roll: .5 s, linear.
  Duration get dieTumble => _d(500);

  /// The result banner's entrance, all its parts included: .95 s.
  Duration get resultEntrance => _d(950);

  /// The level bar filling after a game: 1 s, starting .3 s in.
  Duration get levelFill => _d(1300);

  /// Amounts running up to what was won: 1.3 s, quick at first.
  Duration get countUp => _d(1300);
  Curve get countUpCurve => Curves.easeOutCubic;

  /// A big moment popping in, its headline just after: .7 s in all.
  Duration get momentEntrance => _d(700);
  Curve get momentCurve => const Cubic(.2, 1.5, .4, 1);

  /// A number of a countdown popping in: .5 s.
  Duration get countdownPop => _d(500);

  /// Behind a big moment: the glow's breath, one turn of the rays, and the
  /// beat of its button.
  Duration get momentGlow => _d(2000);
  Duration get momentRays => _d(14000);
  Duration get momentBeat => _d(1400);

  /// The last piece of confetti has landed.
  Duration get confetti => _d(4000);

  /// Loading blocks fading out and back: 1.2 s each way.
  Duration get skeleton => _d(1200);

  /// Looking for a player: faces rolling by, and a word fading in and out.
  Duration get searchReel => _d(1600);
  Duration get searchPulse => _d(1200);

  /// The two sides of a match stepping in: .45 s.
  Duration get stepIn => _d(450);

  bool get isReduced => _reduced;

  /// Whether what is only pretty may keep moving, such as a glow that breathes.
  bool get hasExtras => !_reduced && !_light;
}

/// Everything that moves below it takes [pace] times as long: more than 1 is
/// slower. A replay has its speed from it.
class MotionPace extends InheritedWidget {
  const MotionPace({required this.pace, required super.child, super.key});

  final double pace;

  static double of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<MotionPace>()?.pace ?? 1;

  @override
  bool updateShouldNotify(MotionPace old) => old.pace != pace;
}
