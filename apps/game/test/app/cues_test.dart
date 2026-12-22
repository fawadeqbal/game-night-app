import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:game_night/app/cues.dart';
import 'package:gn_testing/gn_testing.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fake_services.dart';
import '../support/pump_app.dart';

void main() {
  setUpAll(loadFonts);

  test('every sound of every pack is there', () {
    for (final pack in ['classic', 'stadium', 'quiet', 'arcade', 'chimes']) {
      for (final file in SoundPacks.filesOf(pack)) {
        expect(File(file).existsSync(), isTrue, reason: '$pack: $file');
      }
    }
  });

  test('the quiet pack has no cheers and no crowd', () {
    expect(SoundPacks.file('quiet', GameSound.win), endsWith('points.wav'));
    expect(
      SoundPacks.file('quiet', GameSound.roll),
      'assets/sounds/classic/roll.wav',
    );
    expect(
      SoundPacks.file('stadium', GameSound.win),
      'assets/sounds/stadium/win.wav',
    );
  });

  group('settings', () {
    late FakeServices fakes;
    setUp(() => fakes = FakeServices(account: ali));

    Future<void> tap(WidgetTester tester, Finder finder) async {
      await Scrollable.ensureVisible(tester.element(finder), alignment: .5);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    testWidgets('a pack is heard when it is chosen', (tester) async {
      usePhone(tester);
      final app = await pumpApp(tester, fakes);
      await app.open('/settings');
      expect(fakes.sounds.loaded, isNotEmpty);
      await tap(tester, find.text('Stadium crowd'));
      expect(fakes.sounds.played.last, 'stadium/great');
    });

    testWidgets('nothing is heard with the sound off', (tester) async {
      usePhone(tester);
      fakes.settings.values['sound'] = 'off';
      final app = await pumpApp(tester, fakes);
      await app.open('/settings');
      await tap(tester, find.text('Stadium crowd'));
      expect(fakes.sounds.played, isEmpty);
    });

    testWidgets('buttons tick when the player wants it', (tester) async {
      usePhone(tester);
      fakes.settings.values['tap_sound'] = 'on';
      final app = await pumpApp(tester, fakes);
      await app.open('/settings');
      await tap(tester, find.text('Stadium crowd'));
      expect(fakes.sounds.played, contains('classic/tap'));
    });
  });
}
