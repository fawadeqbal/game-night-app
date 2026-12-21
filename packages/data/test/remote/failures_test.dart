import 'package:gn_core/gn_core.dart';
import 'package:gn_data/src/remote/failures.dart';
import 'package:supabase/supabase.dart';
import 'package:test/test.dart';

PostgrestException pg(String? code, String message) =>
    PostgrestException(message: message, code: code);

void main() {
  test('database errors', () {
    expect(mapFailure(pg('P0001', 'Sign in first')), isA<AuthFailure>());
    expect(mapFailure(pg('PGRST303', 'JWT expired')), isA<AuthFailure>());
    expect(mapFailure(pg('503', 'x')), isA<NetworkFailure>());
    expect(mapFailure(pg('57014', 'canceling')), isA<NetworkFailure>());
    expect(mapFailure(pg('P0002', 'Room not found')), isA<RuleFailure>());
    // Postgres's own words are never shown to a player.
    expect(
      mapFailure(pg('23505', 'duplicate key value violates "x"')),
      isA<UnexpectedFailure>(),
    );
    expect(
      mapFailure(pg('42501', 'permission denied for table x')),
      isA<UnexpectedFailure>(),
    );
    expect(mapFailure(pg('PGRST202', 'No fn')), isA<UnexpectedFailure>());
  });

  test('sign-in errors say what went wrong', () {
    AuthProblem problem(String? code, [String? status]) => (mapFailure(
      AuthApiException('m', code: code, statusCode: status),
    ) as AuthFailure).problem;
    expect(problem('otp_expired'), AuthProblem.codeRejected);
    expect(problem('email_exists'), AuthProblem.emailTaken);
    expect(problem('over_email_send_rate_limit'), AuthProblem.tooManyTries);
    expect(problem(null, '429'), AuthProblem.tooManyTries);
    expect(problem('anonymous_provider_disabled'), AuthProblem.guestsOff);
    expect(problem('session_expired'), AuthProblem.signedOut);
    expect(problem('something_new'), AuthProblem.other);
    expect(mapFailure(AuthRetryableFetchException()), isA<NetworkFailure>());
  });

  test('a failure passes through', () {
    const f = RuleFailure('x');
    expect(mapFailure(f), same(f));
  });
}
