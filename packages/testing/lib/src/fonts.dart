import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_testing/src/workspace.dart';

/// Loads the bundled fonts under the names a package font gets at run time,
/// so tests lay text out with the real fonts instead of the test font. For the
/// design system itself; an app has them in its bundle, for [loadFonts].
Future<void> loadGameFonts() async {
  Future<ByteData> bytes(String file) async => ByteData.sublistView(
    File('${workspace.path}/packages/design_system/fonts/$file')
        .readAsBytesSync(),
  );
  final display = FontLoader('packages/gn_design_system/${GameFonts.display}')
    ..addFont(bytes('LilitaOne-Regular.ttf'));
  final body = FontLoader('packages/gn_design_system/${GameFonts.body}');
  for (final w in [500, 700, 800, 900]) {
    body.addFont(bytes('Nunito-$w.ttf'));
  }
  final urdu = FontLoader('packages/gn_design_system/${GameFonts.urdu}');
  for (final w in [400, 700]) {
    urdu.addFont(bytes('NotoNastaliqUrdu-$w.ttf'));
  }
  await Future.wait([display.load(), body.load(), urdu.load()]);
}

/// Loads every font the app bundles (the game's and the icons), so goldens
/// show real text instead of the test font's boxes.
Future<void> loadFonts() async {
  final manifest = jsonDecode(
    await rootBundle.loadString('FontManifest.json'),
  ) as List<Object?>;
  for (final family in manifest.cast<Map<String, Object?>>()) {
    final loader = FontLoader(family['family']! as String);
    for (final font
        in (family['fonts']! as List<Object?>).cast<Map<String, Object?>>()) {
      loader.addFont(rootBundle.load(font['asset']! as String));
    }
    await loader.load();
  }
}
