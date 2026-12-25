import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:game_night/app/kept_photo.dart';
import 'package:game_night/app/photo_picker.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/gn_domain.dart';

import 'fake_services.dart';

final class FakeProfile extends Fake implements ProfileRepository {
  final kept = FakeKept<Profile>();

  final canWatch = FakeKept<bool>();

  @override
  Kept<Profile> mine() => kept;

  @override
  Kept<bool> friendsCanWatch() => canWatch;

  @override
  Future<void> setFriendsCanWatch({required bool allowed}) async =>
      canWatch.value = allowed;

  /// Everyone who has a photo, and where it is.
  final faces = <String, String>{};

  @override
  Future<Result<Map<String, String>>> photos(Iterable<String> userIds) async =>
      Ok({for (final id in userIds) id: ?faces[id]});

  @override
  Uri photoUrl(String photo) => Uri.parse('https://photos.test/$photo');

  /// The profile on the screen.
  final them = FakeKept<PlayerProfile?>();
  final theirStanding = FakeKept<PlayerStanding>();
  final between = FakeKept<HeadToHead>();
  PlayerLook? look;

  @override
  Kept<PlayerProfile?> player(String userId) => them;

  @override
  Kept<PlayerStanding> standing(String userId) => theirStanding;

  @override
  Kept<HeadToHead> headToHead(String userId) => between;

  @override
  Future<Result<Map<String, PlayerLook>>> looks(
    Iterable<String> userIds,
  ) async => Ok({
    if (look case final look?)
      for (final id in userIds) id: look,
  });

  /// What was done, newest last.
  final done = <String>[];
  Failure? failure;

  Result<T> _answer<T>(String step, T value) {
    done.add(step);
    return failure == null ? Ok(value) : Err(failure!);
  }

  @override
  Future<Result<String>> setPhoto(Uint8List image, {String? oldPhoto}) async =>
      _answer('photo ${image.length} for $oldPhoto', 'new.jpg');

  @override
  Future<Result<void>> removePhoto(String photo) async =>
      _answer('remove $photo', null);

  @override
  Future<Result<bool>> report(
    String userId,
    ReportReason reason, {
    String? note,
    String? roomCode,
  }) async => _answer(
    [
      'report $userId ${reason.name}',
      ?note,
      if (roomCode != null) 'in $roomCode',
    ].join(' '),
    true,
  );
}

/// A phone whose player picks [picture].
final class FakePhotos implements PhotoPicker {
  Uint8List? picture = Uint8List(12);

  /// The chosen file isn't a picture.
  bool isBroken = false;

  @override
  Future<Uint8List?> pick() async =>
      isBroken ? throw const FormatException() : picture;

  @override
  Future<Uint8List?> pickWhole() => pick();
}

/// The internet's pictures. There are none.
final class FakePictures implements PictureFiles {
  final asked = <Uri>[];

  @override
  Future<Uint8List> load(Uri address) async {
    asked.add(address);
    throw const FormatException('no picture');
  }
}
