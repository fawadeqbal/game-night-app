import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/bootstrap/crashlytics_reporter.dart';
import 'package:game_night/bootstrap/error_handlers.dart';
import 'package:game_night/bootstrap/firebase_settings.dart';
import 'package:game_night/bootstrap/phone_services.dart'
    if (dart.library.js_interop) 'package:game_night/bootstrap/web_services.dart';
import 'package:game_night/features/shell/start_screen.dart';
import 'package:gn_core/gn_core.dart';
import 'package:material_ui/material_ui.dart';

/// Starts the app inside a guarded zone, so no error goes unreported.
///
/// Every entry point calls this. [app] shows once the crash reporter and the
/// services are ready; until then the dice roll on the [StartScreen], or in a
/// browser the page shows its own.
void bootstrap(Widget app) {
  CrashReporter crash = LogCrashReporter(debugPrint);
  runZonedGuarded(() {
    WidgetsFlutterBinding.ensureInitialized();
    // The page has a start screen of its own, in the colour of the player's
    // theme, which isn't known here yet. It stays until the app draws.
    if (!kIsWeb) runApp(const StartScreen());
    unawaited(() async {
      crash = await _crashReporter();
      installErrorHandlers(crash);
      final services = await liveServices(crash);
      services.auth.watch().listen(
        (account) => unawaited(crash.setUser(account?.id)),
      );
      runApp(
        ProviderScope(
          overrides: [servicesProvider.overrideWithValue(services)],
          child: app,
        ),
      );
    }());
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
