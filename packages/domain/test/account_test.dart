import 'dart:math';

import 'package:gn_domain/gn_domain.dart';
import 'package:test/test.dart';

void main() {
  test('the step a player is on', () {
    const guest = Account(id: 'a', isGuest: true, chosenName: 'Guest 1234');
    expect(guest.step, AccountStep.guest);
    expect(guest.copyWith(pendingEmail: 'a@b.co').step, AccountStep.codeSent);
    // A saved player who still has the guest name picks a real one.
    final saved = guest.copyWith(isGuest: false, email: 'zara@b.co');
    expect(saved.step, AccountStep.needsName);
    final named = saved.copyWith(chosenName: 'Zara');
    expect(named.step, AccountStep.ready);
    expect(named.copyWith(upgrading: true).step, AccountStep.needsName);
  });

  test('the name to show', () {
    const a = Account(id: 'a', isGuest: false, email: 'zara@b.co');
    expect(a.name, 'zara');
    expect(a.copyWith(chosenName: 'Zara K').name, 'Zara K');
    expect(const Account(id: 'a', isGuest: true).name, 'Player');
  });

  test('names', () {
    expect(PlayerName.check('  '), NameProblem.empty);
    expect(PlayerName.check('x' * 25), NameProblem.tooLong);
    expect(PlayerName.check('Guest 1234'), NameProblem.guestName);
    expect(PlayerName.check(' Zara '), isNull);
    expect(PlayerName.isGuestName(PlayerName.guest(Random(1))), isTrue);
  });

  test('emails and codes', () {
    expect(EmailAddress.clean(' Zara@B.co '), 'zara@b.co');
    expect(EmailAddress.isValid('zara@b'), isFalse);
    expect(EmailAddress.isValid('zara@b.co'), isTrue);
    expect(EmailAddress.isCode('12345'), isFalse);
    expect(EmailAddress.isCode('12345678'), isTrue);
  });
}
