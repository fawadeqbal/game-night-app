import 'dart:typed_data';

import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/src/kept.dart';
import 'package:gn_domain/src/profile/profile.dart';

/// The player's own profile and everyone else's.
abstract interface class ProfileRepository {
  Kept<Profile> mine();

  /// Null when there is no such player.
  Future<Result<PlayerProfile?>> player(String userId);

  Future<Result<PlayerStanding>> standing(String userId);
  Future<Result<HeadToHead>> headToHead(String userId);

  /// Looks for up to 300 players. Those who have none yet are left out.
  Future<Result<Map<String, PlayerLook>>> looks(Iterable<String> userIds);

  /// Photos for up to 300 players. Those without one are left out.
  Future<Result<Map<String, String>>> photos(Iterable<String> userIds);

  /// The link to show [photo].
  Uri photoUrl(String photo);

  /// Saves a square WebP or JPEG of at most 512 KB, and returns where it is.
  /// [oldPhoto] is removed once the new one is in place.
  Future<Result<String>> setPhoto(Uint8List image, {String? oldPhoto});
  Future<Result<void>> removePhoto(String photo);

  /// False when this player was already reported today.
  Future<Result<bool>> report(
    String userId,
    ReportReason reason, {
    String? note,
    String? roomCode,
  });

  /// Whether friends may watch this player's games.
  Kept<bool> friendsCanWatch();

  /// Goes through the `Outbox`.
  Future<void> setFriendsCanWatch({required bool allowed});
}
