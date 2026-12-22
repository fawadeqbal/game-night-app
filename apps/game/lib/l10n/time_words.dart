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

  /// Such as "Jan 2, 2026".
  String dateOf(DateTime time) =>
      DateFormat.yMMMd(localeName).format(time.toLocal());

  /// [dayAndTime] with the day of the week, for something to come to.
  String weekdayAndTime(DateTime time) =>
      '${DateFormat.MMMEd(localeName).format(time.toLocal())}, '
      '${timeOfDay(time)}';

  /// Such as "Every Friday at 8:00 PM".
  String everyWeekAt(DateTime time) => weekAt(weekdayOf(time), timeOfDay(time));

  /// Such as "Friday".
  String weekdayOf(DateTime time) =>
      DateFormat.EEEE(localeName).format(time.toLocal());

  /// Such as "9h 59m", for something to wait for. Never less than a minute.
  String waitFor(Duration left) => switch (left.inHours) {
    >= Duration.hoursPerDay => timeDaysHours(
      '${left.inDays}',
      '${left.inHours % Duration.hoursPerDay}',
    ),
    > 0 => timeHoursMinutes(
      '${left.inHours}',
      '${left.inMinutes % Duration.minutesPerHour}',
    ),
    _ => timeMinutes('${left.inMinutes < 1 ? 1 : left.inMinutes}'),
  };

  /// How many days ago [time] was, by the calendar: 0 is today.
  static int daysAgo(DateTime time, DateTime now) {
    DateTime day(DateTime at) => switch (at.toLocal()) {
      final at => DateTime.utc(at.year, at.month, at.day),
    };
    return day(now).difference(day(time)).inDays;
  }

  /// The heading of the day [time] was on.
  String dayTitle(DateTime time, DateTime now) => switch (daysAgo(time, now)) {
    <= 0 => today,
    1 => yesterday,
    _ => earlier,
  };

  /// "Today", "Yesterday", "Monday", then "Mon, Dec 14".
  String dayName(DateTime time, DateTime now) {
    final local = time.toLocal();
    return switch (daysAgo(time, now)) {
      <= 0 => today,
      1 => yesterday,
      < 7 => DateFormat.EEEE(localeName).format(local),
      _ when local.year == now.toLocal().year => DateFormat.MMMEd(
        localeName,
      ).format(local),
      _ => DateFormat.yMMMEd(localeName).format(local),
    };
  }

  /// [all] by the [dayName] each was on, in the same order.
  Map<String, List<T>> byDay<T>(
    Iterable<T> all,
    DateTime Function(T one) at,
    DateTime now,
  ) {
    final days = <String, List<T>>{};
    for (final one in all) {
      (days[dayName(at(one), now)] ??= []).add(one);
    }
    return days;
  }

  /// On its own: "5 min ago" today, then the [dayName].
  String whenItWas(DateTime time, DateTime now) =>
      daysAgo(time, now) <= 0 ? since(time, now) : dayName(time, now);

  /// Under a [dayTitle]: "5 min ago", then the time, then the date.
  String since(DateTime time, DateTime now) {
    final minutes = now.difference(time).inMinutes;
    return switch (daysAgo(time, now)) {
      _ when minutes < 1 => justNow,
      _ when minutes < 60 => minutesAgo('$minutes'),
      <= 0 => hoursAgo('${minutes ~/ 60}'),
      1 => timeOfDay(time),
      _ => DateFormat.MMMd(localeName).format(time.toLocal()),
    };
  }
}
