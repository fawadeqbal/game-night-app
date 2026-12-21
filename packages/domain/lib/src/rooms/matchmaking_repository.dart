import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/src/game_kind.dart';
import 'package:gn_domain/src/rooms/game_rules.dart';

part 'matchmaking_repository.freezed.dart';

/// How busy a coin table is.
@freezed
abstract class TableTraffic with _$TableTraffic {
  const factory TableTraffic({
    required int stake,
    required int waiting,
    required int playing,
  }) = _TableTraffic;
}

/// How busy a game is.
@freezed
abstract class GameTraffic with _$GameTraffic {
  const factory GameTraffic({
    required GameKind game,
    required int openRooms,
    required int searching,
  }) = _GameTraffic;
}

/// Finding someone to play against.
abstract interface class MatchmakingRepository {
  /// Joins a waiting player or starts waiting, and returns the room's code.
  /// The room is playing when someone was found. [level] is for Snakes.
  Future<Result<String>> find(
    GameKind game, {
    bool ranked = false,
    int stake = 0,
    SnakesLevel? level,
  });

  /// Keeps a search alive. False when the search ended, so start a new one.
  Future<Result<bool>> keepWaiting(String roomId);

  Future<Result<List<TableTraffic>>> tables(GameKind game);
  Future<Result<List<GameTraffic>>> traffic();
}
