import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:gn_core/gn_core.dart';

/// Sends reports to Firebase Crashlytics (decision F0.5).
final class CrashlyticsReporter implements CrashReporter {
  const CrashlyticsReporter(this._crashlytics);

  final FirebaseCrashlytics _crashlytics;

  @override
  Future<void> record(Object error, StackTrace stack, {bool fatal = false}) =>
      _crashlytics.recordError(error, stack, fatal: fatal);

  @override
  Future<void> setUser(String? userId) =>
      _crashlytics.setUserIdentifier(userId ?? '');
}
