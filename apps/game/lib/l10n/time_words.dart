import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:intl/intl.dart';

extension TimeWords on AppLocalizations {
  /// Such as "8:00 PM". Urdu writes it the same way: its own short forms of
  /// AM and PM are one letter that nobody reads.
  String timeOfDay(DateTime time) => DateFormat.jm('en').format(time.toLocal());

  /// Such as "Jan 2, 8:00 PM".
  String dayAndTime(DateTime time) =>
      '${DateFormat.MMMd(localeName).format(time.toLocal())}, '
      '${timeOfDay(time)}';

  /// [dayAndTime] with the day of the week, for something to come to.
  String weekdayAndTime(DateTime time) =>
      '${DateFormat.MMMEd(localeName).format(time.toLocal())}, '
      '${timeOfDay(time)}';
}
