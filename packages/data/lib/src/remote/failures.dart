import 'dart:async';

import 'package:gn_core/gn_core.dart';
import 'package:http/http.dart' as http;
import 'package:supabase/supabase.dart';

/// Turns whatever Supabase threw into the app's own [Failure].
///
/// The one place that knows Supabase's errors; everything above reads
/// [Failure] only.
Failure mapFailure(Object error) => switch (error) {
  final Failure f => f,
  TimeoutException() => const NetworkFailure('timeout'),
  http.ClientException(:final message) => NetworkFailure(message),
  final PostgrestException e => _postgrest(e),
  AuthRetryableFetchException(:final message) => NetworkFailure(message),
  AuthSessionMissingException(:final message) => AuthFailure(message),
  final AuthException e => _auth(e),
  final StorageException e => _storage(e),
  // SocketException, HandshakeException and friends: matched by name, because
  // `dart:io` doesn't exist on the web.
  _ when _isSocket(error) => NetworkFailure('$error'),
  _ => UnexpectedFailure('$error', error),
};

bool _isSocket(Object error) {
  final text = '$error';
  return const [
    'SocketException',
    'HandshakeException',
    'HttpException',
    'WebSocketChannelException',
  ].any(text.startsWith);
}

/// The server is there but can't answer now: worth trying again later.
bool _isUnavailable(String? status) =>
    const {'408', '502', '503', '504', '522', '524'}.contains(status);

Failure _postgrest(PostgrestException e) {
  final code = e.code ?? '';
  if (_isUnavailable(code)) return NetworkFailure(e.message);
  // PGRST301..303: the token is missing, broken or too old. 28000: the
  // backend's own "who are you".
  if (code.startsWith('PGRST30') || code == '401' || code == '28000') {
    return AuthFailure(e.message);
  }
  if (e.message == 'Sign in first') return AuthFailure(e.message);
  // 57014: the statement ran out of time.
  if (code == '57014') return NetworkFailure(e.message);
  if (_isRule(e)) return RuleFailure.fromMessage(e.message);
  return UnexpectedFailure('$code ${e.message}', e);
}

/// Whether the backend refused on purpose. Its functions raise with these
/// codes; the message is then a sentence for the player. Postgres itself uses
/// some of them too, always with a lower-case message.
bool _isRule(PostgrestException e) {
  const codes = {'P0001', 'P0002', '22023', '23503', '23505', '42501'};
  final first = e.message.isEmpty ? '' : e.message[0];
  return codes.contains(e.code) &&
      (e.code == 'P0001' || first != first.toLowerCase());
}

Failure _storage(StorageException e) {
  if (_isUnavailable(e.statusCode)) return NetworkFailure(e.message);
  if (e.statusCode == '401') return AuthFailure(e.message);
  return UnexpectedFailure('${e.statusCode} ${e.message}', e);
}

Failure _auth(AuthException e) {
  if (_isUnavailable(e.statusCode)) return NetworkFailure(e.message);
  if (e is AuthUnknownException && _isTransport(e.originalError)) {
    return NetworkFailure(e.message);
  }
  final problem = switch (e.code) {
    'otp_expired' || 'otp_disabled' => AuthProblem.codeRejected,
    'email_exists' ||
    'user_already_exists' ||
    'identity_already_exists' => AuthProblem.emailTaken,
    'over_request_rate_limit' ||
    'over_email_send_rate_limit' => AuthProblem.tooManyTries,
    'anonymous_provider_disabled' => AuthProblem.guestsOff,
    'signup_disabled' ||
    'email_provider_disabled' ||
    'provider_disabled' ||
    'manual_linking_disabled' => AuthProblem.methodOff,
    'email_address_invalid' || 'validation_failed' => AuthProblem.badEmail,
    'user_banned' => AuthProblem.banned,
    'session_not_found' ||
    'session_expired' ||
    'session_missing' ||
    'refresh_token_not_found' ||
    'refresh_token_already_used' ||
    'user_not_found' ||
    'bad_jwt' ||
    'invalid_jwt' ||
    'no_authorization' => AuthProblem.signedOut,
    _ => e.statusCode == '429' ? AuthProblem.tooManyTries : AuthProblem.other,
  };
  return AuthFailure(e.message, problem);
}

bool _isTransport(Object error) =>
    error is http.ClientException ||
    error is TimeoutException ||
    _isSocket(error);
