import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gn_domain/src/game_kind.dart';
import 'package:gn_domain/src/rooms/game_rules.dart';

part 'tournament.freezed.dart';

enum TournamentStatus { registration, playing, finished }

enum TournamentFormat {
  knockout('knockout'),

  /// Everyone plays everyone once.
  roundRobin('round_robin'),

  /// Everyone plays everyone twice.
  league('league'),

  /// One club against another.
  clubs('clubs');

  const TournamentFormat(this.id);

  final String id;

  bool get isKnockout => this == knockout;
}

@freezed
abstract class Tournament with _$Tournament {
  const factory Tournament({
    required String id,
    required String name,
    required GameKind game,
    required GameRules rules,
    required TournamentFormat format,
    required TournamentStatus status,
    required int maxPlayers,

    /// Null to someone who only looks at a finished one.
    String? code,
    String? hostId,

    /// Null until it starts.
    int? rounds,
    DateTime? startsAt,
    DateTime? startedAt,
    DateTime? finishedAt,
    String? championId,
    String? championName,
    @Default(0) int fee,
    @Default(0) int pot,
    @Default(false) bool isPublic,
    ClubMatchup? clubs,
  }) = _Tournament;
}

/// The two clubs in a club tournament.
@freezed
abstract class ClubMatchup with _$ClubMatchup {
  const factory ClubMatchup({
    required String clubAId,
    required String clubBId,
    required String clubAName,
    required String clubBName,
    String? winnerId,
  }) = _ClubMatchup;
}

/// A tournament with everyone in it and every match.
@freezed
abstract class TournamentDetail with _$TournamentDetail {
  const factory TournamentDetail({
    required Tournament tournament,

    /// In the order they joined.
    required List<TournamentPlayer> players,

    /// By round, then place in the bracket.
    required List<TournamentMatch> matches,
  }) = _TournamentDetail;

  const TournamentDetail._();

  TournamentPlayer? player(String userId) =>
      players.where((p) => p.userId == userId).firstOrNull;

  /// The match [userId] can play now.
  TournamentMatch? nextFor(String userId) =>
      matches.where((m) => m.has(userId) && m.isOpen).firstOrNull;
}

@freezed
abstract class TournamentPlayer with _$TournamentPlayer {
  const factory TournamentPlayer({
    required String userId,
    required String name,

    /// The round they went out in. Null while they are in it.
    int? outInRound,
    String? clubId,
  }) = _TournamentPlayer;
}

enum MatchStatus {
  /// For the players of an earlier round.
  waiting,
  ready,
  playing,
  done,

  /// Nobody to play, so the player goes through.
  bye,
}

@freezed
abstract class TournamentMatch with _$TournamentMatch {
  const factory TournamentMatch({
    required int round,
    required int slot,
    required MatchStatus status,
    required MatchSide first,
    required MatchSide second,

    /// Null to someone who only looks at a finished tournament.
    String? id,
    String? winnerId,

    /// Decided without a game.
    @Default(false) bool walkover,

    /// Times it was played again after a tie.
    @Default(0) int replays,
    String? roomId,

    /// The finished game, for the scorecard.
    String? gameId,
  }) = _TournamentMatch;

  const TournamentMatch._();

  bool get isOpen =>
      status == MatchStatus.ready || status == MatchStatus.playing;

  bool get isDecided => status == MatchStatus.done || status == MatchStatus.bye;

  /// Someone else's, in a room that can be watched.
  bool canWatch(String userId) => isOpen && roomId != null && !has(userId);

  /// The side [userId] plays on, and the other one.
  (MatchSide mine, MatchSide theirs) sidesOf(String userId) =>
      second.userId == userId ? (second, first) : (first, second);

  bool has(String userId) => first.userId == userId || second.userId == userId;
}

/// One side of a match. Empty until someone gets there.
@freezed
abstract class MatchSide with _$MatchSide {
  const factory MatchSide({String? userId, String? name, int? score}) =
      _MatchSide;
}

/// A tournament in a list.
@freezed
abstract class TournamentSummary with _$TournamentSummary {
  const factory TournamentSummary({
    required Tournament tournament,
    required int players,

    /// This player is in it.
    required bool joined,

    /// This player has a match to play now.
    @Default(false) bool isMyTurn,

    /// The round being played.
    int? liveRound,

    /// The round this player went out in.
    int? outInRound,
    String? hostName,
  }) = _TournamentSummary;
}

/// What someone with an invite sees before joining.
@freezed
abstract class TournamentPreview with _$TournamentPreview {
  const factory TournamentPreview({
    required String code,
    required String name,
    required GameKind game,
    required GameRules rules,
    required TournamentFormat format,
    required TournamentStatus status,
    required int players,
    required int maxPlayers,
    required int fee,
    required int pot,
    required bool joined,

    /// False for a club tournament between other clubs.
    required bool canJoin,
    String? hostName,
    String? championName,
    String? clubAName,
    String? clubBName,
  }) = _TournamentPreview;
}
