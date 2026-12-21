/// Every error that crosses a layer boundary is one of these.
///
/// Raw exceptions never leave the data layer: repositories catch them and
/// return a [Failure] inside a `Result`.
sealed class Failure implements Exception {
  const Failure(this.message);

  /// A short description. Only a [RuleFailure]'s is written for players.
  final String message;

  @override
  String toString() => '$runtimeType($message)';
}

/// No connection, or the request timed out.
final class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'network']);
}

/// Sign-in went wrong, or the player is signed out. [problem] says which, so
/// the UI can pick the right text.
final class AuthFailure extends Failure {
  const AuthFailure([
    super.message = 'auth',
    this.problem = AuthProblem.signedOut,
  ]);

  final AuthProblem problem;
}

/// What can go wrong with an account, in the words of the app.
enum AuthProblem {
  /// Nobody is signed in, or the session ended.
  signedOut,

  /// The email code is wrong, was used already, or is too old.
  codeRejected,

  /// The email belongs to another account.
  emailTaken,

  /// Too many tries; wait a minute.
  tooManyTries,

  /// Guest play is switched off on the server.
  guestsOff,

  /// New accounts, or this way of signing in, are switched off.
  methodOff,

  /// The email address isn't one.
  badEmail,

  /// The account is banned.
  banned,

  /// Anything else the sign-in server refused.
  other,
}

/// The server refused the action (not your turn, not enough coins, room full...).
///
/// The backend raises plain English sentences. [message] is that sentence and
/// [code] is a stable key made from it (`It is not your turn` becomes
/// `it_is_not_your_turn`, numbers become `n`), so the UI can translate the ones
/// it knows and show [message] for the rest.
final class RuleFailure extends Failure {
  const RuleFailure(this.code, [super.message = 'rule']);

  /// Builds the key from the server's sentence.
  factory RuleFailure.fromMessage(String message) => RuleFailure(
    message
        .toLowerCase()
        .replaceAll(RegExp("['\u2019]"), '')
        .replaceAll(RegExp(r'\d[\d,.]*'), 'n')
        .replaceAll(RegExp('[^a-z]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), ''),
    message,
  );

  final String code;
}

/// Anything we did not expect. Reported to crash reporting.
final class UnexpectedFailure extends Failure {
  const UnexpectedFailure(super.message, [this.cause]);

  final Object? cause;
}
