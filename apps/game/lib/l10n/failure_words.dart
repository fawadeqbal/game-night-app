import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/gn_domain.dart';

extension FailureWords on AppLocalizations {
  /// What to tell the player when something didn't work.
  String problem(Failure failure) => switch (failure) {
    NetworkFailure() => problemNetwork,
    RuleFailure(:final message) => message,
    UnexpectedFailure() => problemOther,
    AuthFailure(:final problem) => switch (problem) {
      AuthProblem.signedOut => problemSignedOut,
      AuthProblem.codeRejected => problemCode,
      AuthProblem.emailTaken => problemOther,
      AuthProblem.tooManyTries => problemTooMany,
      AuthProblem.guestsOff => problemGuestsOff,
      AuthProblem.methodOff => problemMethodOff,
      AuthProblem.badEmail => enterValidEmail,
      AuthProblem.banned => problemBanned,
      AuthProblem.other => problemOther,
    },
  };

  String nameProblem(NameProblem problem) => switch (problem) {
    NameProblem.empty => enterName,
    NameProblem.tooLong => nameTooLong,
    NameProblem.guestName => nameIsGuest,
  };
}
