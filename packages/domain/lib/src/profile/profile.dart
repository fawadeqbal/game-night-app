import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gn_domain/src/game_kind.dart';
import 'package:gn_domain/src/progress/progress.dart';
import 'package:gn_domain/src/rooms/ongoing.dart';
import 'package:gn_domain/src/tournaments/tournament.dart';

part 'profile.freezed.dart';

/// The player's own profile.
@freezed
abstract class Profile with _$Profile {
  const factory Profile({
    required String userId,
    required String name,
    required String friendCode,

    /// Where the photo is stored. `ProfileRepository.photoUrl` makes a link.
    String? photo,
  }) = _Profile;
}

/// How two players know each other.
enum Relation { me, friend, sent, received, none }

/// Games and wins.
@freezed
abstract class PlayRecord with _$PlayRecord {
  const factory PlayRecord({@Default(0) int games, @Default(0) int wins}) =
      _PlayRecord;
}

/// A player's profile as others see it.
@freezed
abstract class PlayerProfile with _$PlayerProfile {
  const factory PlayerProfile({
    required String userId,
    required String name,
    required DateTime since,
    required Relation relation,

    /// Games these two have played in together.
    required int gamesTogether,

    /// Every game, including those against the computer.
    required PlayRecord all,

    /// Games with at least one other player. Everything below counts these.
    required PlayRecord withOthers,
    required Map<GameKind, GameStats> byGame,
    required DiceRecords dice,

    /// The longest run of wins, and the games in it.
    required int winStreak,
    required List<String> winStreakGames,
    required List<RecentGame> recent,
    required TournamentRecord tournaments,
    DateTime? lastPlayed,
    String? photo,
  }) = _PlayerProfile;
}

/// How a player does in one game.
@freezed
abstract class GameStats with _$GameStats {
  const factory GameStats({
    required PlayRecord record,
    required int best,
    required double average,
    required int points,
    String? bestGameId,
  }) = _GameStats;
}

/// Double Six moments worth showing off.
@freezed
abstract class DiceRecords with _$DiceRecords {
  const factory DiceRecords({
    @Default(0) int bestResult,
    @Default(0) int longestChain,
    @Default(0) int chains,
    @Default(0) int cancels,
    String? bestResultGameId,
  }) = _DiceRecords;
}

@freezed
abstract class RecentGame with _$RecentGame {
  const factory RecentGame({
    required String id,
    required GameKind game,
    required int rank,
    required int players,
    required int score,
    required DateTime at,
  }) = _RecentGame;

  const RecentGame._();

  static const _level = 1;

  /// It ended level. Only some games tell, by their score.
  bool get isDraw => game == GameKind.ticTacToe && score == _level;
}

@freezed
abstract class TournamentRecord with _$TournamentRecord {
  const factory TournamentRecord({
    @Default(0) int played,
    @Default(<PastTournament>[]) List<PastTournament> won,

    /// Finals lost.
    @Default(<PastTournament>[]) List<PastTournament> finals,
    @Default(<PastTournament>[]) List<PastTournament> semifinals,
    @Default(<PastTournament>[]) List<PastTournament> all,
  }) = _TournamentRecord;
}

@freezed
abstract class PastTournament with _$PastTournament {
  const factory PastTournament({
    required String id,
    required String name,
    required int players,
    DateTime? at,
    String? champion,

    /// The round this player went out in, of [rounds].
    int? outInRound,
    int? rounds,
    @Default(TournamentFormat.knockout) TournamentFormat format,

    /// Still being played.
    @Default(false) bool isRunning,
  }) = _PastTournament;

  const PastTournament._();

  /// How far this player got. Null for the champion, for one who still plays,
  /// and when nobody knows.
  MatchStage? get wentOutIn => switch ((outInRound, rounds)) {
    (final round?, final rounds?) => MatchStage(
      tournament: name,
      format: format,
      round: round,
      rounds: rounds,
    ),
    _ => null,
  };
}

/// What to draw around a player's name: frame, title, level, medals.
@freezed
abstract class PlayerLook with _$PlayerLook {
  const factory PlayerLook({
    required String userId,
    @Default('none') String frame,
    @Default('none') String title,
    @Default('classic') String dice,
    @Default(1) int level,

    /// Tournaments won.
    @Default(0) int championships,

    /// This season's ranked tier, once they have played ranked.
    RankTier? tier,
    @Default(<SeasonMedal>[]) List<SeasonMedal> medals,
    String? clubTag,
  }) = _PlayerLook;
}

enum RankTier {
  bronze(0),
  silver(300),
  gold(700),
  diamond(1200);

  const RankTier(this.from);

  /// The points it starts at.
  final int from;

  /// Null at the top.
  RankTier? get next => this == diamond ? null : values[index + 1];

  /// How far [points] are into it, 0 to 1.
  double progress(int points) => switch (next) {
    final next? => ((points - from) / (next.from - from)).clamp(0, 1),
    null => 1,
  };
}

/// A place at the end of a season, such as `2026-11`.
@freezed
abstract class SeasonMedal with _$SeasonMedal {
  const factory SeasonMedal({required String season, required int place}) =
      _SeasonMedal;
}

/// Another player's coins and where that puts them.
@freezed
abstract class PlayerStanding with _$PlayerStanding {
  const factory PlayerStanding({
    required Money balance,
    required int place,
    required int players,
    required int itemsOwned,
    int? rankedPoints,
  }) = _PlayerStanding;
}

/// Results between the player and one other.
@freezed
abstract class HeadToHead with _$HeadToHead {
  const factory HeadToHead({
    required int games,
    required int mine,
    required int theirs,
    required int level,
  }) = _HeadToHead;
}

/// Why a player is reported.
enum ReportReason { cheating, abuse, name, photo, spam, other }
