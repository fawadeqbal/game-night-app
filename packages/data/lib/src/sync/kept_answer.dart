import 'package:collection/collection.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_data/src/local/local_database.dart';
import 'package:gn_data/src/remote/backend.dart';
import 'package:gn_data/src/sync/local_copies.dart';
import 'package:gn_domain/gn_domain.dart';

/// One question to the server, whose last answer stays on the phone. Both are
/// read by the same decoder.
final class KeptAnswer<T> implements Kept<T> {
  const KeptAnswer(
    this._backend,
    this.name,
    this.params, {
    required this._decode,
    required this._fetch,
  });

  final Backend _backend;
  final String name;
  final Map<String, Object?> params;
  final Decode<T> _decode;
  final Future<Object?> Function() _fetch;

  @override
  Future<Result<T>> load() async {
    final copies = _backend.copies;
    final asked = copies?.asking(name, params, _backend.playerId);
    Object? json;
    final result = await _backend.guard(() async {
      json = await _fetch();
      return _decode(json);
    });
    // An answer this version can't read never replaces one it can.
    if (asked != null && result.isOk) {
      await copies!.keep(asked, json, _backend.playerId);
    }
    return result;
  }

  @override
  Copy<T>? get atHand =>
      _read(_backend.copies?.documents.atHand(copyName(name, params)));

  @override
  Stream<Copy<T>?> watch() => switch (_backend.copies) {
    null => throw StateError('This backend keeps no copies'),
    final copies =>
      copies.documents
          .watch(copyName(name, params))
          // The database speaks up after any change to the table.
          .distinct(_same)
          .map(_read),
  };

  Copy<T>? _read(SavedDocument? saved) {
    if (saved == null) return null;
    try {
      return Copy(_decode(saved.body), at: saved.savedAt);
    } on Object {
      // Kept by another version of the app. The next sync replaces it.
      return null;
    }
  }

  static bool _same(SavedDocument? a, SavedDocument? b) =>
      a?.savedAt == b?.savedAt &&
      const DeepCollectionEquality().equals(a?.body, b?.body);
}
