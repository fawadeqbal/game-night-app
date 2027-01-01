import 'package:gn_domain/gn_domain.dart';
import 'package:test/test.dart';

LeaderboardRow _row(
  String id, {
  required int games,
  required int wins,
  double average = 10,
}) => LeaderboardRow(
  userId: id,
  name: id,
  record: PlayRecord(games: games, wins: wins),
  best: 12,
  average: average,
  points: games * 10,
  isMe: false,
);

void main() {
  final rows = [
    _row('a', games: 10, wins: 4),
    _row('b', games: 4, wins: 4, average: 12),
    _row('c', games: 20, wins: 9),
    _row('d', games: 1, wins: 0),
  ];

  List<(int, String)> by(LeaderboardOrder order) => [
    for (final (place, row) in order.rank(rows)) (place, row.userId),
  ];

  test('equal wins share a place, and the next one is left out', () {
    expect(by(LeaderboardOrder.wins), [(1, 'c'), (2, 'b'), (2, 'a'), (4, 'd')]);
  });

  test('by win rate', () {
    expect(by(LeaderboardOrder.winRate).first, (1, 'b'));
  });

  test('a game with cards is ranked by wins alone', () {
    expect(LeaderboardOrder.forGame(GameKind.bluff), [
      LeaderboardOrder.wins,
      LeaderboardOrder.winRate,
    ]);
    expect(LeaderboardOrder.forGame(GameKind.ludo), LeaderboardOrder.values);
  });

  test('nobody', () => expect(LeaderboardOrder.wins.rank(const []), isEmpty));

  test('a period starts at the same moment all day', () {
    const week = LeaderboardPeriod.week;
    final start = DateTime(2026, 12, 15);
    expect(week.since(DateTime(2026, 12, 22, 9)), start);
    expect(week.since(DateTime(2026, 12, 22, 23, 59)), start);
    expect(LeaderboardPeriod.all.since(DateTime(2026)), isNull);
  });
}
