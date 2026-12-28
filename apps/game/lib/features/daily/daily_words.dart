import 'package:game_night/features/daily/daily_progress.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/l10n/time_words.dart';
import 'package:gn_domain/gn_domain.dart';

extension DailyWords on AppLocalizations {
  /// Such as "Daily Shot #12".
  String dailyName(DailyShot shot) => dlyName('${shot.number}');

  /// Such as "Monday · Easy".
  String dailyDay(DailyShot shot) {
    final level = switch (shot.weekday) {
      <= DateTime.tuesday => dlyEasy,
      <= DateTime.thursday => dlyMedium,
      <= DateTime.saturday => dlyHard,
      _ => dlyHardest,
    };
    return '${weekdayOf(DateTime.parse(shot.day))} · $level';
  }

  /// What has to be done.
  String dailyTask(DailyShot shot) =>
      shot.hasQueen ? dlyWithQueen(shot.whites) : dlyWhites(shot.whites);

  String dailyHint(DailyShot shot) => shot.hasQueen ? dlyHintQueen : dlyHint;

  String dailyResult(DailyBest best) => dlyDone(best.shots, '${best.attempt}');
}
