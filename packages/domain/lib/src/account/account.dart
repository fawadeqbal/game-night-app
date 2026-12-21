import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gn_domain/src/account/player_name.dart';

part 'account.freezed.dart';

/// Where a player is on the way from guest to saved account.
enum AccountStep {
  /// Playing as a guest, nothing asked yet.
  guest,

  /// A guest whose email code was sent; [Account.pendingEmail] waits for it.
  codeSent,

  /// Saved or new, but still without the name friends will see.
  needsName,

  /// A saved player with a name.
  ready,
}

/// The signed-in player, as the sign-in server knows them.
@freezed
abstract class Account with _$Account {
  const factory Account({
    required String id,
    required bool isGuest,
    String? email,

    /// The address a guest asked to save their progress to, not confirmed yet.
    String? pendingEmail,

    /// The name the player chose, or null when they haven't.
    String? chosenName,

    /// The guest just became a saved player and hasn't finished the last step.
    @Default(false) bool upgrading,
  }) = _Account;

  const Account._();

  /// The name to show. Falls back like the web app: the start of the email,
  /// then "Player".
  String get name => chosenName ?? email?.split('@').first ?? 'Player';

  AccountStep get step {
    if (isGuest) {
      return pendingEmail == null ? AccountStep.guest : AccountStep.codeSent;
    }
    final named = chosenName != null && !PlayerName.isGuestName(chosenName!);
    return upgrading || !named ? AccountStep.needsName : AccountStep.ready;
  }
}
