import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:game_night/bootstrap/crashlytics_reporter.dart';
import 'package:game_night/bootstrap/error_handlers.dart';
import 'package:game_night/bootstrap/firebase_settings.dart';
import 'package:gn_core/gn_core.dart';
import 'package:material_ui/material_ui.dart';

/// Starts the app inside a guarded zone, so no error goes unreported.
///
/// Every entry point calls this; [app] builds the root widget once the
/// crash reporter is ready.
void bootstrap(Widget Function() app) {
  CrashReporter crash = LogCrashReporter(debugPrint);
  runZonedGuarded(() {
    WidgetsFlutterBinding.ensureInitialized();
    unawaited(
      _crashReporter().then((ready) {
        crash = ready;
        installErrorHandlers(ready);
        runApp(app());
      }),
    );
  }, (error, stack) => unawaited(crash.record(error, stack, fatal: true)));
}

/// Crashlytics when the build has Firebase settings, else the debug log.
Future<CrashReporter> _crashReporter() async {
  final log = LogCrashReporter(debugPrint);
  final options = kIsWeb
      ? null
      : firebaseOptionsFromEnvironment(defaultTargetPlatform);
  if (options == null) return log;
  try {
    await Firebase.initializeApp(options: options);
    final crashlytics = FirebaseCrashlytics.instance;
    await crashlytics.setCrashlyticsCollectionEnabled(!kDebugMode);
    return MultiCrashReporter([
      if (kDebugMode) log,
      CrashlyticsReporter(crashlytics),
    ]);
  } on Object catch (error, stack) {
    await log.record(error, stack);
    return log;
  }
}
