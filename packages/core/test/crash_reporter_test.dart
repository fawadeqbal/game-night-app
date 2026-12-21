import 'package:gn_core/gn_core.dart';
import 'package:test/test.dart';

final class _Broken implements CrashReporter {
  @override
  Future<void> record(Object error, StackTrace stack, {bool fatal = false}) =>
      Future.error(StateError('reporter down'));

  @override
  Future<void> setUser(String? userId) => throw StateError('reporter down');
}

void main() {
  test('sends every report to each reporter, even after one fails', () async {
    final a = RecordingCrashReporter();
    final b = RecordingCrashReporter();
    final multi = MultiCrashReporter([a, _Broken(), b]);

    await multi.record('boom', StackTrace.empty, fatal: true);
    await multi.setUser('u1');

    for (final r in [a, b]) {
      expect(r.reports.single.error, 'boom');
      expect(r.reports.single.fatal, isTrue);
      expect(r.userId, 'u1');
    }
  });

  test('the log reporter marks fatal errors', () async {
    final lines = <String>[];
    await LogCrashReporter(lines.add)
        .record('x', StackTrace.empty, fatal: true);
    expect(lines.single, startsWith('FATAL: x'));
  });
}
