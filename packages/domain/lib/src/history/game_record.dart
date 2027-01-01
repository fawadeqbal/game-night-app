import 'dart:math' as math;

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/src/game_kind.dart';
import 'package:gn_domain/src/profile/profile.dart';
import 'package:gn_domain/src/rooms/game_rules.dart';
import 'package:gn_domain/src/rooms/ongoing.dart';
import 'package:gn_domain/src/tournaments/tournament.dart';

part 'game_record.freezed.dart';

/// Whole minutes for people to read, at least one.
int? minutesIn(Duration? time) =>
    time == null ? null : math.max(1, (time.inSeconds / 60).round());

/// How a finished game was set up.
enum RecordMode {
  /// At a coin table, for a stake.
  coins,
  friendly,
  ranked,
  tournament,
}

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

    /// How it was set up. Null when nobody knows any more.
    RecordMode? mode,
  }) = _GameRecord;

  const GameRecord._();

  GameRecordPlayer? player(String userId) =>
      players.where((p) => p.userId == userId).firstOrNull;

  /// Nobody came first: the server tells a draw in some games that way, so
  /// that it isn't a win for anyone.
  bool get isLevel => players.isNotEmpty && players.every((p) => p.rank > 1);

  /// How long it took, at least one. Null when nobody knows.
  int? get minutes =>
      minutesIn(startedAt == null ? null : finishedAt.difference(startedAt!));
}

@freezed
abstract class GameRecordPlayer with _$GameRecordPlayer {
  const factory GameRecordPlayer({
    required String userId,
    required String name,
    required int seat,
    required int score,
    required int rank,

    /// Left or was removed before the end.
    @Default(false) bool hasLeft,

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
    @Default(TournamentFormat.knockout) TournamentFormat format,
  }) = _GameRecordMatch;

  const GameRecordMatch._();

  MatchStage get stage => MatchStage(
    tournament: tournament,
    format: format,
    round: round,
    rounds: rounds,
  );
}

/// A game in a player's past, and what their dice did in it.
typedef PastGame = ({GameRecord record, DiceRecords dice});

/// How often each face of the dice came up, 1 to 6.
@freezed
abstract class DiceFairness with _$DiceFairness {
  const factory DiceFairness({
    required List<int> everyone,
    required List<int> mine,
    required int days,
  }) = _DiceFairness;
}

/// What a count of dice says about them.
enum FairnessVerdict { tooFew, fair, uneven }

/// A count of each face, 1 to 6.
extension FaceCount on List<int> {
  int get dice => fold(0, (sum, count) => sum + count);

  /// How often each face came up, together 1.
  List<double> get shares => [for (final count in this) count / dice];

  FairnessVerdict get verdict {
    if (dice < 120) return FairnessVerdict.tooFew;
    final even = dice / 6;
    final chi = fold(
      0.0,
      (sum, count) => sum + (count - even) * (count - even) / even,
    );
    // With 5 degrees of freedom, chance alone passes this 1 time in 100.
    return chi <= 15.09 ? FairnessVerdict.fair : FairnessVerdict.uneven;
  }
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

  /// The latest games of any player with others, newest first.
  Future<Result<List<PastGame>>> ofPlayer(String userId);

  /// The game a room just finished.
  Future<Result<GameRecord?>> ofRoom(String roomId, {required int round});

  /// The player's latest games in a room, up to [round], newest first and
  /// without their moves.
  Future<Result<List<GameRecord>>> earlierIn(
    String roomId, {
    required int round,
    int limit = 5,
  });

  /// Every roll the server made in the last [days], for all to check.
  Future<Result<DiceFairness>> diceFairness({GameKind? game, int days = 30});
}
