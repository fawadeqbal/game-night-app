/// Where unexpected errors go. The app wires real reporters at start-up
/// (Crashlytics, the `log_client_error` RPC); tests use [RecordingCrashReporter].
abstract interface class CrashReporter {
  /// Records one error. [fatal] is true when the app cannot carry on.
  Future<void> record(Object error, StackTrace stack, {bool fatal = false});

  /// Tags later reports with the signed-in player, or clears it with null.
  Future<void> setUser(String? userId);
}

/// Sends every report to each reporter in turn. One reporter failing never
/// stops the others, and never throws back into the app.
final class MultiCrashReporter implements CrashReporter {
  const MultiCrashReporter(this.reporters);

  final List<CrashReporter> reporters;

  @override
  Future<void> record(Object error, StackTrace stack, {bool fatal = false}) =>
      _each((r) => r.record(error, stack, fatal: fatal));

  @override
  Future<void> setUser(String? userId) => _each((r) => r.setUser(userId));

  Future<void> _each(Future<void> Function(CrashReporter) call) async {
    for (final r in reporters) {
      try {
        await call(r);
      } on Object {
        // A broken reporter must not crash the app it reports on.
      }
    }
  }
}

/// Writes reports through [log]. Used in debug builds and when no other
/// reporter is set up.
final class LogCrashReporter implements CrashReporter {
  const LogCrashReporter(this.log);

  final void Function(String line) log;

  @override
  Future<void> record(
    Object error,
    StackTrace stack, {
    bool fatal = false,
  }) async => log('${fatal ? 'FATAL' : 'error'}: $error\n$stack');

  @override
  Future<void> setUser(String? userId) async {}
}

/// Keeps reports in memory, for tests.
final class RecordingCrashReporter implements CrashReporter {
  final List<({Object error, bool fatal})> reports = [];
  String? userId;

  @override
  Future<void> record(
    Object error,
    StackTrace stack, {
    bool fatal = false,
  }) async => reports.add((error: error, fatal: fatal));

  @override
  Future<void> setUser(String? userId) async => this.userId = userId;
}
