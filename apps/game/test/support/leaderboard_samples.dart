import 'package:gn_domain/gn_domain.dart';

LeaderboardRow sampleLeader(
  String name, {
  required int games,
  required int wins,
  double average = 9.5,
  int best = 24,
}) => LeaderboardRow(
  userId: name.toLowerCase(),
  name: name,
  record: PlayRecord(games: games, wins: wins),
  best: best,
  average: average,
  points: (games * average).round(),
  isMe: name == 'Ali',
);

/// Ali comes in fifth by wins, but first by win rate.
final sampleLeaders = [
  sampleLeader('Sara', games: 40, wins: 21, average: 11.2, best: 41),
  sampleLeader('Omar', games: 38, wins: 17),
  sampleLeader('Hina', games: 25, wins: 12, average: 10.1),
  sampleLeader('Bilal', games: 22, wins: 9),
  sampleLeader('Ali', games: 10, wins: 8, average: 12),
  sampleLeader('Zara', games: 12, wins: 3),
];
