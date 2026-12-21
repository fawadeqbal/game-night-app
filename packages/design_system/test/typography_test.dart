import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Loads the bundled fonts under the names a package font gets at run time.
Future<void> _loadFonts() async {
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

TextStyle _style(Map<String, Object?> s) {
  final size = (s['size']! as num).toDouble();
  final spacing = (s['letterSpacing']! as num).toDouble();
  return s['family'] == 'LilitaOne'
      ? GameType.display(size, letterSpacing: spacing)
      : GameType.body(
          size,
          weight: FontWeight.values.firstWhere((w) => w.value == s['weight']),
        );
}

void main() {
  setUpAll(_loadFonts);

  final web = jsonDecode(
    File('test/fixtures/web_type.json').readAsStringSync(),
  ) as Map<String, Object?>;

  for (final MapEntry(key: name, value: sample) in web.entries) {
    final s = sample! as Map<String, Object?>;
    test('$name lays out like Chrome', () {
      final painter = TextPainter(
        text: TextSpan(text: s['text']! as String, style: _style(s)),
        textDirection: TextDirection.ltr,
      )..layout();
      expect(painter.width, closeTo((s['width']! as num).toDouble(), .05));
      expect(painter.height, closeTo((s['height']! as num).toDouble(), .5));
      painter.dispose();
    });
  }

  test('the button style is Lilita One 20 with 0.02em spacing', () {
    expect(GameType.button.fontSize, FontSizes.button);
    expect(GameType.button.letterSpacing, closeTo(.4, 1e-9));
  });

  test('the theme text uses the board ink', () {
    final theme = GameTheme.build(Board.ocean, Brightness.dark);
    expect(
      theme.textTheme.bodyMedium!.color,
      GameColors.resolve(Board.ocean, Brightness.dark).ink,
    );
  });
}
