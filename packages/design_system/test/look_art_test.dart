import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gn_design_system/gn_design_system.dart';

void main() {
  /// Answers for the pictures of looks, failing the first [failures] times.
  List<String> serve(WidgetTester tester, {required int failures}) {
    final asked = <String>[];
    final picture = ByteData.sublistView(
      File('assets/looks/onyx_edge.webp').readAsBytesSync(),
    );
    tester.binding.defaultBinaryMessenger.setMockMessageHandler(
      'flutter/assets',
      (message) async {
        asked.add(String.fromCharCodes(Uint8List.sublistView(message!)));
        return asked.length <= failures ? null : picture;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMessageHandler(
        'flutter/assets',
        null,
      ),
    );
    return asked;
  }

  testWidgets('a picture that fails once is read again and then drawn', (
    tester,
  ) async {
    final asked = serve(tester, failures: 1);
    final art = LookArt.of('onyx', 'dice');
    var redraws = 0;
    art.addListener(() => redraws++);
    await tester.runAsync(art.load);
    expect(asked, hasLength(2));
    expect(art.isLoaded, isTrue);
    expect(redraws, 1);
  });

  testWidgets('a picture that keeps failing can be asked for later', (
    tester,
  ) async {
    final asked = serve(tester, failures: 3);
    final art = LookArt.of('truck', 'dice');
    await tester.runAsync(() => expectLater(art.load(), throwsA(anything)));
    expect(asked, hasLength(3));
    expect(art.isLoaded, isFalse);
    await tester.runAsync(art.load);
    expect(art.isLoaded, isTrue);
  });
}
