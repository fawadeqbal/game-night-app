import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:gn_design_system/gn_design_system.dart';

/// Gets the Urdu letters, which `tool/web_build.py` keeps out of what a page
/// loads first because they are the biggest files of all.
///
/// Whoever reads Urdu waits for them. For others they come a little later:
/// a friend's name can be in Urdu too.
Future<void> prepareUrdu({required String? language}) async {
  const later = Duration(seconds: 4);
  final spoken = language ?? PlatformDispatcher.instance.locale.languageCode;
  if (spoken == 'ur') return _load();
  Timer(later, () => unawaited(_load()));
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
