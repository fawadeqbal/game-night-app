import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:gn_design_system/gn_design_system.dart';

/// Gets the Urdu letters, which `tool/web_build.py` keeps out of what a page
/// loads first because they are the biggest files of all.
///
/// Whoever reads Urdu waits for them. For others they come a little later: a
/// friend's name can be in Urdu too. All text is measured again then, so they
/// wait for a moment in which no finger is on the screen.
Future<void> prepareUrdu({required String? language}) async {
  const later = Duration(seconds: 4);
  final spoken = language ?? PlatformDispatcher.instance.locale.languageCode;
  if (spoken == 'ur') return _load();
  Timer(later, () => _whenQuiet(() => unawaited(_load())));
}

/// Calls [then] once nothing was touched for a while.
void _whenQuiet(VoidCallback then) {
  const quiet = Duration(seconds: 2);
  final touches = GestureBinding.instance.pointerRouter;
  late Timer timer;
  late void Function(PointerEvent) touched;
  void done() {
    touches.removeGlobalRoute(touched);
    then();
  }

  touched = (_) {
    timer.cancel();
    timer = Timer(quiet, done);
  };
  timer = Timer(quiet, done);
  touches.addGlobalRoute(touched);
}

Future<void> _load() async {
  const package = 'packages/${GameFonts.package}';
  final letters = FontLoader('$package/${GameFonts.urdu}');
  for (final weight in const [400, 700]) {
    letters.addFont(
      rootBundle.load('$package/fonts/${GameFonts.urdu}-$weight.ttf'),
    );
  }
  try {
    await letters.load();
  } on Object catch (error) {
    // The browser's own Urdu letters do until the next time.
    debugPrint('No Urdu letters: $error');
  }
}
