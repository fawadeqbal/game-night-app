import 'dart:io';

import 'package:test/test.dart';

/// The browser runs SQLite from files that are released with the packages.
/// After an upgrade, get the new ones:
/// https://github.com/simolus3/sqlite3.dart/releases (sqlite3.wasm)
/// https://github.com/simolus3/drift/releases (drift_worker.js)
void main() {
  final locked = File('../../pubspec.lock').readAsStringSync();
  final code = File('lib/src/local/storage_web.dart').readAsStringSync();

  String versionOf(String package) => RegExp(
    '^  $package:\n(?:    .*\n)*?    version: "(.*)"',
    multiLine: true,
  ).firstMatch(locked)![1]!;

  for (final (package, name) in [
    ('sqlite3', 'sqlite3-VERSION.wasm'),
    ('drift', 'drift_worker-VERSION.js'),
  ]) {
    test('the browser gets the $package this app is made with', () {
      final file = name.replaceFirst('VERSION', versionOf(package));
      expect(code, contains("'db/$file'"));
      expect(File('../../apps/game/web/db/$file').existsSync(), isTrue);
    });
  }
}
