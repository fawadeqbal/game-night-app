import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gn_testing/gn_testing.dart';

import 'fake_services.dart';

/// The six ways every web screen was shot, one folder in `test/reference`
/// each. A new screen compares itself in all of them.
enum Look {
  base,
  dark(mode: 'dark'),
  small(size: Size(375, 667)),
  large(size: Size(412, 915)),
  royal(board: 'royal'),
  arcade(mode: 'dark', board: 'arcade');

  const Look({
    this.size = const Size(390, 844),
    this.mode = 'light',
    this.board = 'classic',
  });

  final Size size;
  final String mode;
  final String board;

  /// Sets the phone and the player's choices. Call it before `pumpApp`.
  void wear(WidgetTester tester, FakeServices fakes) {
    usePhone(tester, size);
    fakes.settings.values.addAll({'mode': mode, 'board': board});
  }

  /// What is on the screen now is the web's [shot], such as `home/menu`, but
  /// for the share [within] of its pixels.
  Future<void> check(
    WidgetTester tester,
    String shot, {
    required double within,
  }) async {
    final diff = await screenAgainstWeb(tester, '$name/$shot.png');
    expect(diff.over, lessThan(within), reason: '$diff');
  }

  /// What is on the screen now is the app's own [shot], beside the test. For a
  /// screen that has gone its own way. After a change on purpose:
  /// `flutter test --update-goldens`.
  Future<void> checkOwn(String shot) => expectLater(
    find.byType(ScreenShot),
    matchesGoldenFile('goldens/${name}_$shot.png'),
  );
}
