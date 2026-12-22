import 'package:meta/meta.dart';

/// The month a ranked season runs, such as `2026-12`. It starts and ends at
/// midnight in Pakistan.
@immutable
final class SeasonMonth {
  const SeasonMonth(this.year, this.month);

  factory SeasonMonth.parse(String id) {
    final [year, month] = id.split('-');
    return SeasonMonth(int.parse(year), int.parse(month));
  }

  /// The one that runs at [time].
  factory SeasonMonth.at(DateTime time) {
    final there = time.toUtc().add(_ahead);
    return SeasonMonth(there.year, there.month);
  }

  static final _id = RegExp(r'^\d{4}-(0[1-9]|1[0-2])$');

  static bool isId(String text) => _id.hasMatch(text);

  /// Pakistan is this far ahead of UTC, the whole year.
  static const _ahead = Duration(hours: 5);

  final int year;
  final int month;

  String get id => '$year-${'$month'.padLeft(2, '0')}';

  /// To write its name with.
  DateTime get firstDay => DateTime(year, month);

  DateTime get end => DateTime.utc(year, month + 1).subtract(_ahead);

  /// The season [count] months earlier.
  SeasonMonth before(int count) {
    final months = year * 12 + month - 1 - count;
    return SeasonMonth(months ~/ 12, months % 12 + 1);
  }

  @override
  bool operator ==(Object other) =>
      other is SeasonMonth && other.year == year && other.month == month;

  @override
  int get hashCode => Object.hash(year, month);
}
