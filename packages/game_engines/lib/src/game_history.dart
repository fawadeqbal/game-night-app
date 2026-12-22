import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/src/game_outcome.dart';

/// Finished games as one player saw them end, newest first.
final class GameHistory {
  GameHistory(Iterable<GameRecord> records, {required String userId})
    : games = [
        for (final record in records)
          (record, GameOutcome.ofRecord(record, userId: userId)),
      ];

  GameHistory._(this.games);

  final List<(GameRecord, GameOutcome)> games;

  GameHistory where(
    bool Function(GameRecord record, GameOutcome outcome) isIn,
  ) => GameHistory._([
    for (final game in games)
      if (isIn(game.$1, game.$2)) game,
  ]);

  int get played => games.length;
  late final int wins = games.where((game) => game.$2.iWon).length;

  /// From 0 to 100. Null before the first game.
  int? get winRate => played == 0 ? null : (wins * 100 / played).round();

  /// Wins in a row up to now.
  late final int streak = games.takeWhile((game) => game.$2.iWon).length;

  /// The most wins in a row there ever were.
  late final int bestStreak = games.fold((run: 0, best: 0), (so, game) {
    final run = game.$2.iWon ? so.run + 1 : 0;
    return (run: run, best: run > so.best ? run : so.best);
  }).best;
}
