import 'dart:async';

import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/gn_domain.dart';

/// Whether this phone shows notifications while the game is closed.
enum AlertAccess {
  /// It can't, so nothing offers them.
  missing,

  /// An iPhone does once the game is on its Home Screen.
  needsInstall,

  /// The player said no to the phone, and only its settings can change that.
  blocked,

  /// The phone asks the player first.
  askable,
  allowed,
}

/// Notifications while the game is closed, as this phone allows them.
abstract interface class AlertPhone {
  AlertAccess get access;

  /// Finds out about [access] again, after the player was somewhere else.
  Future<void> look();

  /// Asks the player if it must, which browsers allow only as the answer to a
  /// tap. Null when they say no.
  Future<Result<AlertAddress?>> turnOn();

  /// Where they come in now, if they do.
  Future<AlertAddress?> address();

  /// Nothing comes in here any more, whatever the server still sends.
  Future<void> turnOff();

  /// The address in the game behind each one that is tapped while it is open.
  Stream<String> get opened;
}

/// How long signing out waits for a server that doesn't answer.
const _patience = Duration(seconds: 3);

/// Takes this phone off the player's list and stops it here. The second works
/// without a connection, and the server forgets an address that is gone.
Future<void> stopAlerts(AlertPhone phone, AlertsRepository alerts) async {
  Future<void> stop() async {
    final address = await phone.address();
    if (address == null) return;
    await Future.wait<void>([alerts.remove(address), phone.turnOff()]);
  }

  await stop().timeout(_patience, onTimeout: () {});
}

final class NoAlerts implements AlertPhone {
  const NoAlerts();

  @override
  AlertAccess get access => AlertAccess.missing;
  @override
  Future<void> look() async {}
  @override
  Future<Result<AlertAddress?>> turnOn() async => const Ok(null);
  @override
  Future<AlertAddress?> address() async => null;
  @override
  Future<void> turnOff() async {}
  @override
  Stream<String> get opened => const Stream.empty();
}
