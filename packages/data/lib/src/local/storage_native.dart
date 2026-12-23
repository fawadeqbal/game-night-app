import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';

/// Storage on a phone: a file.
abstract final class Storage {
  static QueryExecutor inMemory() => NativeDatabase.memory();

  /// Opens the file at [path], on its own thread so reading never makes the
  /// game stutter.
  static Future<QueryExecutor> open(String path) async =>
      NativeDatabase.createInBackground(
        File(path),
        setup: (database) => database
          // Reading goes on while something is written.
          ..execute('PRAGMA journal_mode = WAL')
          ..execute('PRAGMA synchronous = NORMAL')
          ..execute('PRAGMA busy_timeout = 5000'),
      );

  static Future<void> delete(String path) async {
    for (final suffix in const ['', '-wal', '-shm']) {
      final part = File('$path$suffix');
      if (part.existsSync()) part.deleteSync();
    }
  }
}
