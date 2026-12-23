import 'dart:async';

import 'package:gn_core/gn_core.dart';
import 'package:gn_data/src/backend_config.dart';
import 'package:gn_data/src/remote/failures.dart';
import 'package:gn_data/src/remote/shared_trip.dart';
import 'package:gn_data/src/sync/kept_answer.dart';
import 'package:gn_data/src/sync/local_copies.dart';
import 'package:gn_domain/gn_domain.dart' show Kept;
import 'package:http/http.dart' as http;
import 'package:supabase/supabase.dart';

/// Reads a server answer. Throwing (a missing key, a wrong type) is fine: the
/// caller gets an [UnexpectedFailure], never a crash.
typedef Decode<T> = T Function(Object? json);

/// The one door to Supabase. Every repository goes through [rpc] or [guard],
/// so time limits and errors are handled in one way.
final class Backend {
  Backend(
    this.client, {
    this.copies,
    this.timeout = const Duration(seconds: 12),
  });

  /// Connects to the backend in [config].
  factory Backend.connect(
    BackendConfig config, {
    LocalCopies? copies,
    http.Client? httpClient,
    Duration timeout = const Duration(seconds: 12),
  }) => Backend(
    SupabaseClient(
      config.url,
      config.anonKey,
      httpClient: httpClient,
      // Sign-in uses typed codes, never a link back into the app, so there is
      // no redirect for PKCE to protect.
      authOptions: const AuthClientOptions(authFlowType: AuthFlowType.implicit),
    ),
    copies: copies,
    timeout: timeout,
  );

  final SupabaseClient client;

  /// The copies on this phone, which every answer goes through. Null where
  /// nothing is kept, such as in a test of one repository.
  final LocalCopies? copies;

  /// How long to wait before saying the connection is too slow. The same 12
  /// seconds as the web app.
  final Duration timeout;

  late final _trip = SharedTrip(
    (names) => client.rpc<Object?>('read_many', params: {'p_names': names}),
    alone: (name) => _call(name, const {}),
  );

  /// Calls the database function [name] and reads its answer with [decode].
  ///
  /// Null [params] are left out, so the function's own defaults apply.
  Future<Result<T>> rpc<T>(
    String name, {
    Map<String, Object?> params = const {},
    required Decode<T> decode,
  }) => guard(() async {
    final sent = {
      for (final MapEntry(:key, :value) in params.entries) key: ?value,
    };
    final asked = copies?.asking(name, sent, playerId);
    final json = await _call(name, sent);
    final value = decode(json);
    if (asked != null) unawaited(copies!.answered(asked, json, playerId));
    return value;
  });

  /// A server that hasn't had Ludo's update (0083) refuses [_games], so it is
  /// asked again without them. It has no game that this app can't show.
  Future<Object?> _call(String name, Map<String, Object> sent) async {
    try {
      return await client.rpc<Object?>(name, params: sent);
    } on PostgrestException catch (error) {
      if (error.code != _noSuchFunction || !sent.containsKey(_games)) rethrow;
      return client.rpc<Object?>(name, params: {...sent}..remove(_games));
    }
  }

  static const _games = 'p_games';
  static const _noSuchFunction = 'PGRST202';

  /// The same as [rpc], for an answer the phone keeps a copy of. A [fetch]
  /// asks in another way than calling the function [name].
  Kept<T> kept<T>(
    String name, {
    Map<String, Object?> params = const {},
    required Decode<T> decode,
    Future<Object?> Function()? fetch,
  }) {
    final sent = {
      for (final MapEntry(:key, :value) in params.entries) key: ?value,
    };
    return KeptAnswer(
      this,
      name,
      sent,
      decode: decode,
      // Only copies travel together: they change nothing on the server that a
      // player waits for, and many are renewed at once.
      fetch:
          fetch ??
          () => sent.isEmpty && SharedTrip.carries(name)
              ? _trip.ask(name)
              : _call(name, sent),
    );
  }

  /// Who is signed in.
  String? get playerId => client.auth.currentUser?.id;

  /// Calls a function whose answer doesn't matter.
  Future<Result<void>> run(
    String name, [
    Map<String, Object?> params = const {},
  ]) => rpc<void>(name, params: params, decode: (_) {});

  /// Does something that is safe to do later: [show] changes the copies now,
  /// and the call to the function [action] waits in the outbox until there is
  /// a connection. Never for coins or a move in a game.
  Future<void> act(
    String action,
    Map<String, Object?> params, {
    required Future<void> Function(LocalCopies copies) show,
  }) => switch (copies) {
    null => throw StateError('This backend keeps no copies'),
    final copies => copies.queue(action, params, show: () => show(copies)),
  };

  /// Runs any other Supabase call (tables, auth, storage) under the same time
  /// limit and with the same failures.
  Future<Result<T>> guard<T>(Future<T> Function() call) async {
    try {
      return Ok(await call().timeout(timeout));
    } on Object catch (error) {
      // Object, not Exception: a decoder that meets a surprise throws a
      // TypeError, and that must not take the app down either.
      return Err(mapFailure(error));
    }
  }

  Future<void> dispose() => client.dispose();
}
