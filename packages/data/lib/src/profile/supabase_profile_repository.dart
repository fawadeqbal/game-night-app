import 'dart:async';
import 'dart:typed_data';

import 'package:gn_core/gn_core.dart';
import 'package:gn_data/src/profile/profile_mappers.dart';
import 'package:gn_data/src/remote/backend.dart';
import 'package:gn_data/src/remote/json.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:supabase/supabase.dart' show FileOptions, StorageFileApi;

final class SupabaseProfileRepository implements ProfileRepository {
  const SupabaseProfileRepository(
    this._backend, {
    this._clock = const SystemClock(),
  });

  /// The most players one call to the server reads.
  static const _batch = 300;

  final Backend _backend;
  final Clock _clock;

  StorageFileApi get _photos => _backend.client.storage.from('avatars');

  @override
  Kept<Profile> mine() => _backend.kept(
    'my_profile',
    decode: (json) => profileFromJson(asJson(json)),
  );

  @override
  Kept<PlayerProfile?> player(String userId) => _backend.kept(
    'player_profile',
    params: {'p_user': userId},
    decode: (json) => json == null ? null : playerProfileFromJson(asJson(json)),
  );

  @override
  Kept<PlayerStanding> standing(String userId) => _backend.kept(
    'player_wallet',
    params: {'p_user': userId},
    decode: (json) => standingFromJson(asJson(json)),
  );

  @override
  Kept<HeadToHead> headToHead(String userId) => _backend.kept(
    'head_to_head',
    params: {'p_user': userId},
    decode: (json) => headToHeadFromJson(asJson(json)),
  );

  @override
  Future<Result<Map<String, PlayerLook>>> looks(Iterable<String> userIds) =>
      _forPlayers('profile_cosmetics', userIds, lookFromRow);

  @override
  Future<Result<Map<String, String>>> photos(Iterable<String> userIds) =>
      _forPlayers('profile_avatars', userIds, (row) => row.text('avatar_path'));

  Future<Result<Map<String, T>>> _forPlayers<T>(
    String name,
    Iterable<String> userIds,
    T Function(Json row) read,
  ) async {
    final ids = userIds.toSet().take(_batch).toList();
    if (ids.isEmpty) return const Ok({});
    return _backend.rpc(
      name,
      params: {'p_ids': ids},
      decode: (json) => Map.fromEntries(
        asList(json, (row) => MapEntry(row.text('user_id'), read(row))),
      ),
    );
  }

  @override
  Uri photoUrl(String photo) => Uri.parse(_photos.getPublicUrl(photo));

  @override
  Future<Result<String>> setPhoto(Uint8List image, {String? oldPhoto}) async {
    final (extension, type) = _isWebp(image)
        ? ('webp', 'image/webp')
        : ('jpg', 'image/jpeg');
    final uploaded = await _backend.guard(() async {
      final userId = _backend.client.auth.currentUser!.id;
      final path = '$userId/${_clock.now().millisecondsSinceEpoch}.$extension';
      await _photos.uploadBinary(
        path,
        image,
        // A new photo gets a new path, so this one can be kept for a year.
        fileOptions: FileOptions(cacheControl: '31536000', contentType: type),
      );
      return path;
    });
    if (uploaded case Ok(value: final path)) {
      final saved = await _use(path);
      _forget(saved.isOk ? oldPhoto : path);
      return saved.map((_) => path);
    }
    return uploaded;
  }

  @override
  Future<Result<void>> removePhoto(String photo) async {
    final saved = await _use(null);
    if (saved.isOk) _forget(photo);
    return saved;
  }

  Future<Result<void>> _use(String? path) async {
    final result = await _backend.guard(
      // Not `run`: it leaves nulls out, and here null means no photo.
      () => _backend.client.rpc<void>(
        'profile_set_avatar',
        params: {'p_path': path},
      ),
    );
    if (result.isOk) {
      _backend.copies
        ?..changed(const {'my_profile'})
        ..restyle();
    }
    return result;
  }

  /// Clears up a file nothing points to. If that fails, it only takes space.
  void _forget(String? path) {
    if (path == null) return;
    unawaited(_backend.guard(() => _photos.remove([path])));
  }

  static bool _isWebp(Uint8List image) =>
      image.length > 12 &&
      String.fromCharCodes(image.sublist(0, 4)) == 'RIFF' &&
      String.fromCharCodes(image.sublist(8, 12)) == 'WEBP';

  @override
  Future<Result<bool>> report(
    String userId,
    ReportReason reason, {
    String? note,
    String? roomCode,
  }) => _backend.rpc(
    'report_player',
    params: {
      'p_user': userId,
      'p_reason': reason.name,
      'p_note': note,
      'p_room': roomCode,
    },
    decode: (json) => json! as bool,
  );

  @override
  Kept<bool> friendsCanWatch() =>
      _backend.kept('watch_setting', decode: (json) => json! as bool);

  @override
  Future<void> setFriendsCanWatch({required bool allowed}) => _backend.act(
    'watch_setting',
    {'p_on': allowed},
    show: (copies) => copies.edit('watch_setting', (_) => allowed),
  );
}
