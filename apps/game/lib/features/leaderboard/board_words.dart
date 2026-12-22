import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_domain/gn_domain.dart';

extension BoardWords on AppLocalizations {
  String boardOrder(LeaderboardOrder order) => switch (order) {
    LeaderboardOrder.wins => statWins,
    LeaderboardOrder.winRate => statWinRate,
    LeaderboardOrder.average => cardAverage,
    LeaderboardOrder.best => recordBestGame,
    LeaderboardOrder.points => boardTotalPoints,
  };

  String boardScope(LeaderboardScope scope) => switch (scope) {
    LeaderboardScope.all => everyone,
    LeaderboardScope.friends => titleFriends,
    LeaderboardScope.mine => boardWithMe,
  };

  String boardPeriod(LeaderboardPeriod period) => switch (period) {
    LeaderboardPeriod.all => boardAllTime,
    LeaderboardPeriod.month => days30,
    LeaderboardPeriod.week => days7,
  };

  /// Who is on it and what counts.
  String boardCaption(LeaderboardOrder order, LeaderboardScope scope) {
    final what = boardOrder(order);
    return switch (scope) {
      LeaderboardScope.all => boardByAll(what),
      LeaderboardScope.friends => boardByFriends(what),
      LeaderboardScope.mine => boardByMine(what),
    };
  }

  String boardValue(LeaderboardOrder order, LeaderboardRow row) =>
      switch (order) {
        LeaderboardOrder.winRate => '${_percent(row.record)}%',
        LeaderboardOrder.average => row.average.toStringAsFixed(1),
        _ => '${order.of(row)}',
      };

  String boardRecord(PlayRecord record) =>
      boardNote(boardGames(record.games), '${_percent(record)}');

  int _percent(PlayRecord record) =>
      record.games == 0 ? 0 : (record.wins / record.games * 100).round();
}
