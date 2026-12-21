import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_night/bootstrap/error_handlers.dart';
import 'package:game_night/bootstrap/firebase_settings.dart';
import 'package:gn_core/gn_core.dart';

void main() {
  test('framework errors are reported, not fatal', () {
    final saved = FlutterError.onError;
    final crash = RecordingCrashReporter();
    FlutterError.onError = (d) {}; // keep the test output quiet
    installErrorHandlers(crash);

    FlutterError.reportError(
      FlutterErrorDetails(exception: StateError('layout')),
    );
    FlutterError.onError = saved;

    expect(crash.reports.single.error, isA<StateError>());
    expect(crash.reports.single.fatal, isFalse);
  });

  test('platform errors are reported as fatal and handled', () {
    final saved = PlatformDispatcher.instance.onError;
    final crash = RecordingCrashReporter();
    installErrorHandlers(crash);

    final handled = PlatformDispatcher.instance.onError!(
      'lost',
      StackTrace.empty,
    );
    PlatformDispatcher.instance.onError = saved;

    expect(handled, isTrue);
    expect(crash.reports.single.fatal, isTrue);
  });

  test('a build without Firebase settings runs without Crashlytics', () {
    expect(firebaseOptionsFromEnvironment(TargetPlatform.android), isNull);
    expect(firebaseOptionsFromEnvironment(TargetPlatform.iOS), isNull);
  });
}
