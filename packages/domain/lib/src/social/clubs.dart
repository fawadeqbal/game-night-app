import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/src/kept.dart';
import 'package:gn_domain/src/rooms/game_rules.dart';
import 'package:gn_domain/src/tournaments/tournament.dart';

part 'clubs.freezed.dart';

enum ClubEmblem { shield, crown, star, fire, bolt, rocket, lion, eagle }

/// What a club shows everywhere it appears.
@freezed
abstract class ClubBadge with _$ClubBadge {
  const factory ClubBadge({
    required String id,
    required String name,
    required String tag,
    required ClubEmblem emblem,
    @Default(0) int members,
  }) = _ClubBadge;
}

/// A club's page.
@freezed
abstract class Club with _$Club {
  const factory Club({
    required ClubBadge badge,
    required String ownerId,
    required bool isMember,
    required List<ClubMember> members,

    /// Such as `2026-12`, with the points made in it.
    required String month,
    required int points,
    required int trophies,

    /// This month's place. Null before the first points.
    int? place,

    /// To invite others. Only members see it.
    String? code,

    /// The club this player is in, which may be another one.
    String? myClubId,

    /// Games against other clubs. Only members see them.
    @Default(<ClubEvent>[]) List<ClubEvent> events,
  }) = _Club;
}

@freezed
abstract class ClubMember with _$ClubMember {
  const factory ClubMember({
    required String userId,
    required String name,
    required bool isOwner,
    required int points,
    required int games,
    required int wins,
  }) = _ClubMember;
}

/// A tournament between two clubs.
@freezed
abstract class ClubEvent with _$ClubEvent {
  const factory ClubEvent({
    required String code,
    required String name,
    required TournamentStatus status,
    required String clubA,
    required String clubB,

    /// This club is club A.
    required bool isClubA,
    String? winnerClubId,
  }) = _ClubEvent;
}

/// A club as someone with its invite sees it.
@freezed
abstract class ClubPreview with _$ClubPreview {
  const factory ClubPreview({
    required ClubBadge badge,
    required String code,
    required bool isMember,

    /// Already in some club, so leaving it comes first.
    required bool inAClub,
  }) = _ClubPreview;
}

@freezed
abstract class ClubStanding with _$ClubStanding {
  const factory ClubStanding({
    required ClubBadge badge,
    required int place,
    required int points,
    required int games,
    required int wins,
  }) = _ClubStanding;
}

abstract interface class ClubsRepository {
  /// The club with this id, or the player's own. Null when there is none.
  Kept<Club?> club({String? id});
  Future<Result<ClubPreview?>> preview(String code);
  Future<Result<List<ClubBadge>>> search(String text);

  /// This month's table, or that of [month], such as `2026-11`.
  Kept<List<ClubStanding>> standings({String? month});

  /// Makes a club and returns its code.
  Future<Result<String>> create({
    required String name,
    required String tag,
    required ClubEmblem emblem,
  });
  Future<Result<void>> join(String code);
  Future<Result<void>> leave();
  Future<Result<void>> remove(String userId);
  Future<Result<void>> makeOwner(String userId);

  /// Sets up a tournament against another club and returns its code.
  Future<Result<String>> challenge(
    String clubId,
    GameRules rules, {
    String? name,
  });
}
