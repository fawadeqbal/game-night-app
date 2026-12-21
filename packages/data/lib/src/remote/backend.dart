import 'dart:async';

import 'package:gn_core/gn_core.dart';
import 'package:gn_data/src/backend_config.dart';
import 'package:gn_data/src/remote/failures.dart';
import 'package:http/http.dart' as http;
import 'package:supabase/supabase.dart';

/// Reads a server answer. Throwing (a missing key, a wrong type) is fine: the
/// caller gets an [UnexpectedFailure], never a crash.
typedef Decode<T> = T Function(Object? json);

/// The one door to Supabase. Every repository goes through [rpc] or [guard],
/// so time limits and errors are handled in one way.
final class Backend {
  Backend(this.client, {this.timeout = const Duration(seconds: 12)});

  /// Connects to the backend in [config].
  factory Backend.connect(
    BackendConfig config, {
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
    timeout: timeout,
  );

  final SupabaseClient client;

  /// How long to wait before saying the connection is too slow. The same 12
  /// seconds as the web app.
  final Duration timeout;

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
    final Object? json = await client.rpc<Object?>(name, params: sent);
    return decode(json);
  });

  /// Calls a function whose answer doesn't matter.
  Future<Result<void>> run(
    String name, [
    Map<String, Object?> params = const {},
  ]) => rpc<void>(name, params: params, decode: (_) {});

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
