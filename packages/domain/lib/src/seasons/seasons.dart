import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/src/game_kind.dart';
import 'package:gn_domain/src/profile/profile.dart';
import 'package:gn_domain/src/progress/progress.dart';

part 'seasons.freezed.dart';

/// The player's ranked season so far.
@freezed
abstract class RankedSeason with _$RankedSeason {
  const factory RankedSeason({
    /// Such as `2026-12`.
    required String season,
    required int daysLeft,
    required int points,
    required int bestPoints,
    required PlayRecord record,
    required RankTier tier,

    /// Everyone who played ranked this season.
    required int players,
    required List<SeasonMedal> medals,

    /// Null before the first ranked game.
    int? place,
  }) = _RankedSeason;
}

@freezed
abstract class SeasonRow with _$SeasonRow {
  const factory SeasonRow({
    required int place,
    required String userId,
    required String name,
    required int points,
    required PlayRecord record,

    /// Null on a past podium, which only keeps the points.
    RankTier? tier,
    @Default(false) bool isMe,
    @Default(false) bool isFriend,
  }) = _SeasonRow;
}

/// A finished season.
@freezed
abstract class PastSeason with _$PastSeason {
  const factory PastSeason({
    required String season,
    required int players,

    /// The first three.
    required List<SeasonRow> podium,

    /// How this player did, when they played.
    SeasonResult? mine,
  }) = _PastSeason;
}

/// How a season ended for the player, and what it paid.
@freezed
abstract class SeasonResult with _$SeasonResult {
  const factory SeasonResult({
    required String season,
    required int points,
    required RankTier tier,
    required int games,
    @Default(Money()) Money reward,
    int? place,
  }) = _SeasonResult;
}

/// What each tier pays at the end of a season.
@freezed
abstract class SeasonRules with _$SeasonRules {
  const factory SeasonRules({
    required Map<RankTier, Money> rewards,

    /// Ranked games needed for a reward.
    required int minGames,

    /// Points taken into the next season: a percentage, up to a limit.
    required int carryPercent,
    required int carryMost,
  }) = _SeasonRules;
}

/// A player in the all-time table of a game.
@freezed
abstract class LeaderboardRow with _$LeaderboardRow {
  const factory LeaderboardRow({
    required String userId,
    required String name,
    required PlayRecord record,
    required int best,
    required double average,
    required int points,
    required bool isMe,
    DateTime? lastPlayed,
  }) = _LeaderboardRow;
}

enum LeaderboardScope {
  /// Everyone on Game Night.
  all,

  /// This player and their friends.
  friends,

  /// Only games this player was in.
  mine,
}

/// Ranked seasons and leaderboards.
abstract interface class SeasonsRepository {
  Future<Result<RankedSeason>> current();

  /// This season's table, or an earlier one's.
  Future<Result<List<SeasonRow>>> standings({
    String? season,
    bool friendsOnly = false,
    int limit = 100,
  });
  Future<Result<List<PastSeason>>> history({int limit = 12});
  Future<Result<SeasonRules>> rules();

  /// Seasons that ended since the player last asked. Each is told once.
  Future<Result<List<SeasonResult>>> news();

  /// [results] is for Double Six: only games to that many results.
  Future<Result<List<LeaderboardRow>>> leaderboard(
    GameKind game, {
    DateTime? since,
    LeaderboardScope scope = LeaderboardScope.all,
    int? results,
  });

  /// How many Double Six games were played to each number of results.
  Future<Result<Map<int, int>>> doubleSixLengths();
}
