import 'package:gn_domain/src/game_kind.dart';
import 'package:gn_domain/src/seasons/seasons.dart';

/// What the players of a leaderboard are ranked by.
enum LeaderboardOrder {
  wins,
  winRate,
  average,
  best,
  points;

  /// What says something about [game]. The scores of a game with cards don't
  /// add up to much: in Bluff they are the cards someone was left with.
  static List<LeaderboardOrder> forGame(GameKind game) =>
      game.hasHands ? const [wins, winRate] : values;

  num of(LeaderboardRow row) => switch (this) {
    wins => row.record.wins,
    winRate => row.record.games == 0 ? 0 : row.record.wins / row.record.games,
    average => row.average,
    best => row.best,
    points => row.points,
  };

  /// [rows] from the first to the last. Those who did equally well share a
  /// place; more wins, then a better average, comes first among them.
  List<(int place, LeaderboardRow row)> rank(List<LeaderboardRow> rows) {
    final sorted = [...rows]
      ..sort(
        (a, b) => switch (of(b).compareTo(of(a))) {
          0 => switch (b.record.wins.compareTo(a.record.wins)) {
            0 => b.average.compareTo(a.average),
            final byWins => byWins,
          },
          final byOrder => byOrder,
        },
      );
    var place = 0;
    return [
      for (final (at, row) in sorted.indexed)
        (place = at > 0 && of(sorted[at - 1]) == of(row) ? place : at + 1, row),
    ];
  }
}

/// How far back a leaderboard looks.
enum LeaderboardPeriod {
  all(null),
  month(30),
  week(7);

  const LeaderboardPeriod(this.days);

  final int? days;

  /// The start of the day that many [days] ago. It stays the same all day, so
  /// the copy on the phone can be shown again.
  DateTime? since(DateTime now) => switch (days) {
    null => null,
    final days => DateTime(now.year, now.month, now.day - days),
  };
}
