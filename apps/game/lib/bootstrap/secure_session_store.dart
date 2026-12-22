import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:gn_data/gn_data.dart';

/// Keeps the sign-in in the phone's keychain (iOS) or encrypted with a key
/// from its keystore (Android).
final class SecureSessionStore implements SessionStore {
  const SecureSessionStore([this._storage = const FlutterSecureStorage()]);

  static const _key = 'session';

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read() async {
    try {
      return await _storage.read(key: _key);
    } on PlatformException {
      // The key is gone, such as after moving to a new phone. What it locked
      // can't be read any more, so the player signs in again.
      await _storage.deleteAll();
      return null;
    }
  }

  @override
  Future<void> write(String session) =>
      _storage.write(key: _key, value: session);

  @override
  Future<void> clear() => _storage.delete(key: _key);
}
