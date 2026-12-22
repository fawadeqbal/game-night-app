import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';

/// What an emailed code is for.
enum CodeUse { signIn, save }

/// The code we are waiting for. It is kept on the phone, so a trip to the
/// mail app comes straight back to the code box, even when the phone closed
/// the app meanwhile.
final class WaitingCode {
  const WaitingCode(this.use, this.email, this.sentAt);

  final CodeUse use;
  final String email;
  final DateTime sentAt;

  /// The mail server sends one a minute.
  static const _pause = Duration(minutes: 1);

  /// How long to wait before asking for another.
  Duration left(DateTime now) {
    final left = sentAt.add(_pause).difference(now);
    if (left <= Duration.zero) return Duration.zero;
    // A clock that was set back must not lock the button.
    return left > _pause ? _pause : left;
  }
}

final waitingCodeProvider = NotifierProvider<WaitingCodeNotifier, WaitingCode?>(
  WaitingCodeNotifier.new,
);

final class WaitingCodeNotifier extends Notifier<WaitingCode?> {
  static const _setting = 'waiting_code';
  static const _emailSetting = 'last_email';
  static const _good = Duration(hours: 1);

  @override
  WaitingCode? build() {
    final saved = ref.watch(settingsProvider.select((all) => all[_setting]));
    if (saved == null) return null;
    final code = _read(saved);
    final now = ref.watch(servicesProvider).clock.now();
    return code == null || now.difference(code.sentAt) > _good ? null : code;
  }

  static WaitingCode? _read(String saved) {
    final Object? json;
    try {
      json = jsonDecode(saved);
    } on FormatException {
      return null;
    }
    // Anything else is from another version of the app.
    if (json
        case {
          'use': final String use,
          'email': final String email,
          'at': final int at,
        }
        when CodeUse.values.asNameMap().containsKey(use)) {
      return WaitingCode(
        CodeUse.values.byName(use),
        email,
        DateTime.fromMillisecondsSinceEpoch(at),
      );
    }
    return null;
  }

  void sent(CodeUse use, String email) {
    final at = ref.read(servicesProvider).clock.now().millisecondsSinceEpoch;
    ref.read(settingsProvider.notifier)
      ..set(_setting, jsonEncode({'use': use.name, 'email': email, 'at': at}))
      ..set(_emailSetting, email);
  }

  void clear() => ref.read(settingsProvider.notifier).set(_setting, null);

  /// The address typed last on this phone.
  String get lastEmail => ref.read(settingsProvider)[_emailSetting] ?? '';

  set lastEmail(String email) =>
      ref.read(settingsProvider.notifier).set(_emailSetting, email);
}
