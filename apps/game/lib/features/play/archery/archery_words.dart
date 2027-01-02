import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// Archery as the players read it.
extension ArcheryWords on AppLocalizations {
  /// Tenths of metres a second, as "2.6".
  static String speedOf(ArcheryWind wind) =>
      (wind.across.abs() / 10).toStringAsFixed(1);

  /// The wind for a screen reader.
  String windOf(ArcheryWind wind) => wind.across == 0
      ? arcNoWind
      : wind.across > 0
      ? arcWindRight(speedOf(wind))
      : arcWindLeft(speedOf(wind));

  /// What to do with the sight for the arrow that is up. So little wind doesn't
  /// move an arrow out of its ring.
  String taskFor(ArcheryState state) {
    final across = state.air.wind.across;
    if (across.abs() < 3) return arcTaskStill;
    if (!state.rules.isFar) return arcTaskDots;
    return across > 0 ? arcTaskLeft : arcTaskRight;
  }

  /// What an arrow came to, in a line. [name] is null for you.
  String landed(ArcheryArrow arrow, {String? name}) {
    final what = arrow.isAuto
        ? arcLate
        : arrow.isDecider && arrow.off.isFinite
        ? arcOff((arrow.off / 100).toStringAsFixed(1))
        : arrow.points == 0
        ? arcMissed
        : arrow.isInner
        ? arcCentre
        : arcPoints(arrow.points);
    return name == null ? what : arcBy(name, what);
  }

  PopText popOf(ArcheryArrow arrow) => arrow.points == 0
      ? PopText(arcMiss, PopKind.stamp)
      : PopText(
          '${arrow.points}',
          arrow.points == 10
              ? PopKind.lift
              : arrow.points == 9
              ? PopKind.goldPoints
              : PopKind.points,
          detail: arrow.isInner ? arcCentre : null,
        );

  static StatusTone toneOf(ArcheryArrow arrow) => arrow.points >= 9
      ? StatusTone.good
      : arrow.points == 0
      ? StatusTone.bad
      : StatusTone.plain;
}
