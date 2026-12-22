import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:test/test.dart';

void main() {
  /// Newest first: w a win, l a loss, d a draw.
  GameHistory after(String results) => GameHistory([
    for (final (at, result) in results.split('').indexed)
      GameRecord(
        id: '$at',
        game: at.isEven ? GameKind.kat : GameKind.doubleSix,
        roomName: 'Friday',
        round: 1,
        rules: GameRules.fromMap(GameKind.kat, const {}),
        finishedAt: DateTime(2026),
        players: [
          GameRecordPlayer(
            userId: 'me',
            name: 'Me',
            seat: 0,
            score: 5,
            rank: result == 'l' ? 2 : 1,
          ),
          GameRecordPlayer(
            userId: 'you',
            name: 'You',
            seat: 1,
            score: result == 'd' ? 5 : (result == 'l' ? 9 : 1),
            rank: result == 'w' ? 2 : 1,
          ),
        ],
      ),
  ], userId: 'me');

  test('what the games come to', () {
    for (final (results, wins, rate, streak, best) in [
      ('', 0, null, 0, 0),
      ('l', 0, 0, 0, 0),
      ('wwlwwwd', 5, 71, 2, 3),
      ('dww', 2, 67, 0, 2),
    ]) {
      final all = after(results);
      expect(
        (all.wins, all.winRate, all.streak, all.bestStreak),
        (wins, rate, streak, best),
        reason: results,
      );
      expect(all.played, results.length);
    }
  });

  test('only some of them', () {
    final kat = after('wlwl').where((record, _) => record.game == GameKind.kat);
    expect((kat.played, kat.wins, kat.streak), (2, 2, 2));
  });
}
