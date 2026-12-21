/// Every error that crosses a layer boundary is one of these.
///
/// Raw exceptions never leave the data layer: repositories catch them and
/// return a [Failure] inside a `Result`.
sealed class Failure {
  const Failure(this.message);

  /// A short, developer-facing description. Never shown to players as is.
  final String message;

  @override
  String toString() => '$runtimeType($message)';
}

/// No connection, or the request timed out.
final class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'network']);
}

/// The player is signed out, or the session expired.
final class AuthFailure extends Failure {
  const AuthFailure([super.message = 'auth']);
}

/// The server refused the action (not your turn, not enough coins, room full...).
/// [code] is the error code the RPC raised, so the UI can pick the right text.
final class RuleFailure extends Failure {
  const RuleFailure(this.code, [String message = 'rule']) : super(message);

  final String code;
}

/// Anything we did not expect. Reported to crash reporting.
final class UnexpectedFailure extends Failure {
  const UnexpectedFailure(super.message, [this.cause]);

  final Object? cause;
}
