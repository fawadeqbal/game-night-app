import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_night/bootstrap/phone_database.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_data/gn_data.dart';

final class _Refusing implements SessionStore {
  @override
  Future<String?> read() async => null;

  @override
  Future<void> write(String session) async {}

  @override
  Future<void> clear() async => throw PlatformException(code: 'locked');
}

void main() {
  late Directory folder;
  late RecordingCrashReporter crash;

  setUp(() {
    folder = Directory.systemTemp.createTempSync('kept');
    crash = RecordingCrashReporter();
  });
  tearDown(() => folder.deleteSync(recursive: true));

  Future<void> start(SessionStore sessions) async {
    final database = await openPhoneDatabase(
      () async => folder,
      sessions,
      crash,
    );
    await database.close();
  }

  test('a new install forgets who was signed in before the app was '
      'deleted', () async {
    final sessions = MemorySessionStore('left in the keychain');
    await start(sessions);
    expect(sessions.value, isNull);
  });

  test('later starts keep the player signed in', () async {
    final sessions = MemorySessionStore();
    await start(sessions);
    await sessions.write('ali');
    await start(sessions);
    expect(sessions.value, 'ali');
  });

  test('a keychain that refuses is reported and the app still opens', () async {
    await start(_Refusing());
    expect(crash.reports, hasLength(1));
    expect(File('${folder.path}/game.db').existsSync(), isTrue);
  });

  test('a phone without room for the file plays without it and keeps the '
      'player signed in', () async {
    final sessions = MemorySessionStore('ali');
    final database = await openPhoneDatabase(
      () async => throw const FileSystemException('full'),
      sessions,
      crash,
    );
    addTearDown(database.close);
    expect(sessions.value, 'ali');
    expect(crash.reports, hasLength(1));
  });
}
