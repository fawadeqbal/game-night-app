import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/src/account/account.dart';

/// Signing in, out, and turning a guest into a saved player.
abstract interface class AuthRepository {
  /// The signed-in player, or null.
  Account? get current;

  /// [current] now and every time it changes.
  Stream<Account?> watch();

  /// Loads the session kept on the phone. Works without a connection and never
  /// waits for the network, so the app can open straight to home.
  Future<Account?> restore();

  /// Emails a sign-in code. Makes the account when the address is new.
  Future<Result<void>> sendCode(String email);

  Future<Result<Account>> verifyCode({
    required String email,
    required String code,
  });

  /// Starts playing with no email, under a guest name.
  Future<Result<Account>> playAsGuest();

  /// Emails a code that will tie this guest, and everything they earned, to
  /// [email]. Fails with `AuthProblem.emailTaken` when it has an account.
  Future<Result<Account>> sendUpgradeCode(String email, {String? name});

  /// Turns the guest into a saved player. Their id stays the same.
  Future<Result<Account>> verifyUpgradeCode({
    required String email,
    required String code,
  });

  /// Saves the name friends see. Also ends a guest's upgrade.
  Future<Result<Account>> setName(String name);

  /// Signs out on this phone. Always works, even offline.
  Future<void> signOut();

  /// Deletes the account on the server for good, with the [photo] in it, and
  /// signs out. Needs a connection; if it fails, nothing is gone.
  Future<Result<void>> deleteAccount({String? photo});
}
