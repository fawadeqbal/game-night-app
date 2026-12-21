import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:gn_core/gn_core.dart';

/// Sends every uncaught Flutter and platform error to [crash].
///
/// Framework errors (a widget failed to build or lay out) are not fatal: the
/// app shows the error widget and carries on. Errors that reach the platform
/// dispatcher have no handler left, so they are fatal.
void installErrorHandlers(CrashReporter crash) {
  final previous = FlutterError.onError;
  FlutterError.onError = (details) {
    previous?.call(details);
    unawaited(
      crash.record(details.exception, details.stack ?? StackTrace.empty),
    );
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    unawaited(crash.record(error, stack, fatal: true));
    return true;
  };
}
