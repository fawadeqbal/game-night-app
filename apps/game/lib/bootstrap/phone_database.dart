import 'dart:async';
import 'dart:io';

import 'package:gn_core/gn_core.dart';
import 'package:gn_data/gn_data.dart';
import 'package:path/path.dart' as p;

/// Opens what the app keeps in [folder].
///
/// A phone that is full or refuses the file still gets to play; it only
/// forgets when the app closes.
Future<LocalDatabase> openPhoneDatabase(
  Future<Directory> Function() folder,
  SessionStore sessions,
  CrashReporter crash,
) async {
  try {
    final file = File(p.join((await folder()).path, 'game.db'));
    final isNewInstall = !file.existsSync();
    final database = await LocalDatabase.open(file.path);
    if (isNewInstall) await _forgetEarlierInstall(sessions, crash);
    return database;
  } on Object catch (error, stack) {
    unawaited(crash.record(error, stack));
    return LocalDatabase.inMemory();
  }
}

/// An iPhone keeps the sign-in after the app is deleted, so whoever installs
/// it next on that phone would be in the last player's account.
Future<void> _forgetEarlierInstall(
  SessionStore sessions,
  CrashReporter crash,
) async {
  try {
    await sessions.clear();
  } on Object catch (error, stack) {
    unawaited(crash.record(error, stack));
  }
}
