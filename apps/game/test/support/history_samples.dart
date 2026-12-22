import 'package:gn_domain/gn_domain.dart';

/// A finished game of Ali against [others], who came in after or before.
GameRecord playedGame(
  String id, {
  GameKind game = GameKind.doubleSix,
  int score = 11,
  int place = 1,
  Map<String, (int score, int place)> others = const {'Sara': (5, 2)},
  Duration ago = const Duration(hours: 1),
  RecordMode? mode = RecordMode.friendly,
  int stake = 0,
}) => GameRecord(
  id: id,
  game: game,
  roomName: 'Friday night',
  round: 1,
  rules: GameRules.fromMap(game, const {}),
  finishedAt: DateTime(2026, 12, 22, 12).subtract(ago),
  mode: mode,
  stake: stake,
  players: [
    GameRecordPlayer(
      userId: 'ali',
      name: 'Ali',
      seat: 0,
      score: score,
      rank: place,
    ),
    for (final (at, MapEntry(key: name, value: (theirs, rank)))
        in others.entries.indexed)
      GameRecordPlayer(
        userId: name.toLowerCase(),
        name: name,
        seat: at + 1,
        score: theirs,
        rank: rank,
      ),
  ],
);

/// Newest first: two wins, a loss, a win and a draw.
final someGames = [
  playedGame('g5'),
  playedGame(
    'g4',
    game: GameKind.snakes,
    score: 100,
    others: const {'Sara Khan': (80, 2), 'Hina': (64, 3), 'Omar': (12, 4)},
    ago: const Duration(hours: 2),
    mode: RecordMode.coins,
    stake: 5000,
  ),
  playedGame(
    'g3',
    score: 4,
    place: 2,
    others: const {'Hina': (9, 1)},
    ago: const Duration(days: 1),
    mode: RecordMode.ranked,
  ),
  playedGame('g2', ago: const Duration(days: 3), mode: RecordMode.tournament),
  playedGame(
    'g1',
    score: 7,
    others: const {'Omar': (7, 1)},
    ago: const Duration(days: 30),
    mode: null,
  ),
];
