import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/src/game_kind.dart';
import 'package:gn_domain/src/kept.dart';
import 'package:gn_domain/src/profile/profile.dart';
import 'package:gn_domain/src/rooms/room.dart';

part 'friends.freezed.dart';

/// Another player, and how this one knows them.
@freezed
abstract class Person with _$Person {
  const factory Person({
    required String userId,
    required String name,
    required Relation relation,
    @Default(0) int gamesTogether,

    /// The friendship or request between them, when there is one.
    String? friendshipId,

    /// When they became friends, or when the request was sent.
    DateTime? since,
  }) = _Person;
}

/// An invite from a friend to a room or a tournament.
@freezed
abstract class GameInvite with _$GameInvite {
  const factory GameInvite({
    required String id,
    required String fromId,
    required String fromName,
    required bool isTournament,
    required String code,
    required String title,
    required DateTime at,

    /// Put away without answering.
    required bool dismissed,
  }) = _GameInvite;
}

/// A game a friend is playing now.
@freezed
abstract class LiveGame with _$LiveGame {
  const factory LiveGame({
    required String roomId,
    required String code,
    required String roomName,
    required GameKind game,
    required RoomKind kind,
    required List<RoomPlayer> players,
    required Set<String> friendIds,
    DateTime? startedAt,
  }) = _LiveGame;
}

/// Friends, invites, and games to watch.
abstract interface class FriendsRepository {
  /// Friends, and requests both ways.
  Kept<List<Person>> all();

  /// People played with lately who aren't friends yet.
  Kept<List<Person>> suggestions();

  /// Players by the start of their name, from two letters.
  Future<Result<List<Person>>> search(String name);

  /// The player with this friend code, or null.
  Future<Result<Person?>> byCode(String code);

  // These go through the `Outbox`: `all` and `invites` change at once.

  /// Asks to be friends, or says yes when they had already asked.
  Future<void> request(String userId, {required String name});
  Future<void> respond(String friendshipId, {required bool accept});

  /// Ends a friendship or takes a request back.
  Future<void> remove(String userId);

  /// Takes an invite away. Dismissing only puts it aside.
  Future<void> declineInvite(String inviteId);
  Future<void> dismissInvite(String inviteId);

  /// Those this player blocked, the latest first.
  Kept<List<Person>> blocked();

  /// Ends the friendship and keeps the two apart, or lifts that again. The
  /// other player isn't told.
  Future<Result<void>> block(String userId, {required bool isOn});

  Kept<List<GameInvite>> invites();
  Future<Result<void>> invite(String userId, {required String code});

  Kept<List<LiveGame>> gamesToWatch();

  /// Says when friends, requests or invites may have changed: once on
  /// connecting, and after each change.
  Stream<void> changes();
}
