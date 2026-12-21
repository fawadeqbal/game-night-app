import 'dart:io';

import 'package:flutter/services.dart';
import 'package:gn_design_system/gn_design_system.dart';

/// Loads the bundled fonts under the names a package font gets at run time,
/// so tests lay text out with the real fonts instead of the test font.
Future<void> loadGameFonts() async {
  Future<ByteData> bytes(String file) async =>
      ByteData.sublistView(File('fonts/$file').readAsBytesSync());
  final display = FontLoader('packages/gn_design_system/${GameFonts.display}')
    ..addFont(bytes('LilitaOne-Regular.ttf'));
  final body = FontLoader('packages/gn_design_system/${GameFonts.body}');
  for (final w in [500, 700, 800, 900]) {
    body.addFont(bytes('Nunito-$w.ttf'));
  }
  await Future.wait([display.load(), body.load()]);
}
