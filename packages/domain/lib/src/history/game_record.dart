import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/src/game_kind.dart';
import 'package:gn_domain/src/rooms/game_rules.dart';

part 'game_record.freezed.dart';

/// A finished game.
@freezed
abstract class GameRecord with _$GameRecord {
  const factory GameRecord({
    required String id,
    required GameKind game,
    required String roomName,
    required int round,
    required GameRules rules,

    /// Best first. Equal ranks are a tie, or partners in a team game.
    required List<GameRecordPlayer> players,
    required DateTime finishedAt,
    DateTime? startedAt,

    /// Every move, for the replay. That game's engine reads them. Null for
    /// games from before replays, and in lists.
    List<Object?>? moves,

    /// The tournament match it was.
    GameRecordMatch? match,
    @Default(0) int stake,
  }) = _GameRecord;

  const GameRecord._();

  GameRecordPlayer? player(String userId) =>
      players.where((p) => p.userId == userId).firstOrNull;
}

@freezed
abstract class GameRecordPlayer with _$GameRecordPlayer {
  const factory GameRecordPlayer({
    required String userId,
    required String name,
    required int seat,
    required int score,
    required int rank,

    /// The game's own score lines, for the scorecard.
    @Default(<Object?>[]) List<Object?> results,
  }) = _GameRecordPlayer;
}

@freezed
abstract class GameRecordMatch with _$GameRecordMatch {
  const factory GameRecordMatch({
    required String tournamentId,
    required String tournament,
    required int round,
    required int rounds,
  }) = _GameRecordMatch;
}

/// How often each face of the dice came up, 1 to 6.
@freezed
abstract class DiceFairness with _$DiceFairness {
  const factory DiceFairness({
    required List<int> everyone,
    required List<int> mine,
    required int days,
  }) = _DiceFairness;
}

/// Finished games.
abstract interface class HistoryRepository {
  /// The games kept on this phone, newest first, now and after every change.
  Stream<List<GameRecord>> watchMine();

  /// The player's games, newest first. Pass the last one's time for more.
  Future<Result<List<GameRecord>>> mine({DateTime? before, int limit = 50});

  /// One game with its moves. Null when it isn't there or can't be seen.
  /// Without a connection, the one kept on this phone.
  Future<Result<GameRecord?>> game(String id);

  /// The game a room just finished.
  Future<Result<GameRecord?>> ofRoom(String roomId, {required int round});

  /// Every roll the server made in the last [days], for all to check.
  Future<Result<DiceFairness>> diceFairness({GameKind? game, int days = 30});
}
