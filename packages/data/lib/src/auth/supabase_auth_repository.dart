import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:gn_core/gn_core.dart';
import 'package:gn_data/src/auth/session_store.dart';
import 'package:gn_data/src/remote/backend.dart';
import 'package:gn_data/src/support/supabase_support_repository.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:supabase/supabase.dart';

/// [AuthRepository] on Supabase Auth.
///
/// The upgrade steps live in the user's metadata under the same keys as the
/// web app (`upgrade`: `pending` or `done`), so a guest can start on one and
/// finish on the other.
final class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(
    this._backend,
    this._store, {
    this._clock = const SystemClock(),
    this._beforeSignOut,
    Random? random,
  }) : _random = random ?? Random() {
    _events = _auth.onAuthStateChange.listen(
      (state) => _changed(state.session),
      // A refresh that failed for lack of a connection: the player stays
      // signed in, and Supabase tries again by itself.
      onError: (Object _) {},
    );
  }

  final Backend _backend;
  final SessionStore _store;
  final Clock _clock;

  /// What needs the player to be signed in still, such as telling the server
  /// to send nothing here any more. It must end by itself, even offline.
  final Future<void> Function()? _beforeSignOut;
  final Random _random;
  final _changes = StreamController<Account?>.broadcast();
  late final StreamSubscription<AuthState> _events;

  /// Writes to [_store] one after another, so an old session can never land
  /// on top of a newer one.
  Future<void> _saving = Future.value();
  Account? _current;

  GoTrueClient get _auth => _backend.client.auth;

  @override
  Account? get current => _current;

  @override
  Stream<Account?> watch() async* {
    yield _current;
    yield* _changes.stream;
  }

  @override
  Future<Account?> restore() async {
    try {
      final saved = await _store.read();
      if (saved == null) return null;
      await _auth.setInitialSession(saved);
    } on Object {
      // Unreadable storage or a session from another version: sign in again.
      await _save(null);
      return null;
    }
    _set(_auth.currentUser);
    if (_auth.currentSession?.isExpired ?? false) {
      unawaited(_backend.guard(_auth.refreshSession));
    }
    return _current;
  }

  @override
  Future<Result<void>> sendCode(String email) => _backend.guard(
    () => _auth.signInWithOtp(email: EmailAddress.clean(email)),
  );

  @override
  Future<Result<Account>> verifyCode({
    required String email,
    required String code,
  }) => _verify(email, code, OtpType.email);

  @override
  Future<Result<Account>> playAsGuest() => _signedIn(() async {
    final name = PlayerName.guest(_random);
    return (await _auth.signInAnonymously(data: {'name': name})).user;
  });

  @override
  Future<Result<Account>> sendUpgradeCode(String email, {String? name}) =>
      _update(
        UserAttributes(
          email: EmailAddress.clean(email),
          data: {
            'name': ?name?.trim(),
            'upgrade': 'pending',
            'upgrade_via': 'email',
          },
        ),
      );

  @override
  Future<Result<Account>> verifyUpgradeCode({
    required String email,
    required String code,
  }) => _verify(email, code, OtpType.emailChange);

  @override
  Future<Result<Account>> setName(String name) => _update(
    UserAttributes(
      data: {
        'name': name.trim(),
        if (_current?.upgrading ?? false) ...{
          'upgrade': 'done',
          'upgraded_at': _clock.now().toUtc().toIso8601String(),
        },
      },
    ),
  );

  @override
  Future<void> signOut() async {
    if (_current != null) await _beforeSignOut?.call();
    // The local session goes first and the server is told after, so a missing
    // connection can't keep someone signed in.
    await _backend.guard(_auth.signOut);
    await _saving;
  }

  @override
  Future<Result<void>> deleteAccount({String? photo}) async {
    final player = _backend.playerId;
    final deleted = await _backend.run('account_delete', {
      'p_confirm': 'DELETE',
    });
    if (!deleted.isOk) return deleted;
    // This phone's pass still opens the player's own folder for a while.
    if (photo != null) {
      await _backend.guard(
        () => _backend.client.storage.from('avatars').remove([photo]),
      );
    }
    if (player != null) await _backend.guard(() => _dropPictures(player));
    await signOut();
    return deleted;
  }

  /// What [player] sent to support. The server keeps those in a ticket, and
  /// the tickets went with the account.
  Future<void> _dropPictures(String player) async {
    final folder = _backend.client.storage.from(
      SupabaseSupportRepository.bucket,
    );
    final files = await folder.list(
      path: player,
      searchOptions: const SearchOptions(limit: 1000),
    );
    if (files.isEmpty) return;
    await folder.remove([for (final file in files) '$player/${file.name}']);
  }

  Future<void> dispose() async {
    await _events.cancel();
    await _saving;
    await _changes.close();
  }

  Future<Result<Account>> _verify(String email, String code, OtpType type) =>
      _signedIn(
        () async => (await _auth.verifyOTP(
          email: EmailAddress.clean(email),
          token: code.trim(),
          type: type,
        )).user,
      );

  Future<Result<Account>> _update(UserAttributes changes) =>
      _signedIn(() async => (await _auth.updateUser(changes)).user);

  Future<Result<Account>> _signedIn(Future<User?> Function() call) =>
      _backend.guard(() async {
        final user = await call();
        if (user == null) throw const AuthFailure('no user in the answer');
        _set(user);
        return _current!;
      });

  void _changed(Session? session) {
    unawaited(_save(session));
    _set(session?.user);
  }

  Future<void> _save(Session? session) => _saving = _saving.then((_) async {
    try {
      await (session == null
          ? _store.clear()
          : _store.write(jsonEncode(session.toJson())));
    } on Object {
      // Storage can be full or locked. The player stays signed in for now.
    }
  });

  void _set(User? user) {
    final next = user == null ? null : accountOf(user);
    if (next == _current) return;
    _current = next;
    if (!_changes.isClosed) _changes.add(next);
  }
}

/// Reads a Supabase user.
Account accountOf(User user) {
  final meta = user.userMetadata ?? const <String, dynamic>{};
  String? text(Object? value) {
    final trimmed = value is String ? value.trim() : '';
    return trimmed.isEmpty ? null : trimmed;
  }

  return Account(
    id: user.id,
    isGuest: user.isAnonymous,
    email: text(user.email),
    pendingEmail: text(user.newEmail),
    chosenName: text(meta['name']) ?? text(meta['full_name']),
    upgrading: !user.isAnonymous && meta['upgrade'] == 'pending',
  );
}
