import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_testing/gn_testing.dart';

import '../../support/fake_services.dart';
import '../../support/pump_app.dart';

void main() {
  setUpAll(loadFonts);
  final folder = '${Directory.current.path}/../../shots';
  SupportMessage said(int id, bool isMine, int hour, int minute, String body,
          {List<String> pictures = const [], SupportEvent? event}) =>
      SupportMessage(
          id: id,
          isMine: isMine,
          at: DateTime(2026, 12, 22, hour, minute),
          body: body,
          pictures: pictures,
          event: event);
  for (final language in ['en', 'ur']) {
    testWidgets('shots $language', (tester) async {
      final fakes = FakeServices(account: ali);
      final picture =
          File('${Directory.current.path}/../../test/reference/base/auth/email.png');
      if (picture.existsSync()) fakes.support.image = picture.readAsBytesSync();
      fakes.photos.picture = fakes.support.image;
      fakes.support.kept.answer = Ok([
        sampleTicket(isUnread: true, stage: SupportStage.waiting),
        sampleTicket(
            id: 1000,
            topic: SupportTopic.bug,
            subject: 'Carrom board stays black',
            lastAt: DateTime(2026, 12, 22, 9)),
        sampleTicket(
            id: 998,
            topic: SupportTopic.account,
            subject: 'I want to change my name',
            stage: SupportStage.resolved,
            lastAt: DateTime(2026, 12, 20, 9)),
      ]);
      fakes.support.threads[1001] = SupportThread(
          sampleTicket(
              stage: SupportStage.waiting, seenAt: DateTime(2026, 12, 22, 12)),
          [
            said(1, true, 11, 30, 'I won a Snakes game but my 500 coins are not there.',
                pictures: ['a', 'b']),
            said(2, false, 11, 38,
                'Sorry about that! Do you remember about what time you played?'),
            said(3, true, 11, 41, 'Around 9 last night, with Zara.'),
            said(4, false, 11, 55,
                'Found it. The 500 coins are back in your wallet. Can you check?'),
          ]);
      usePhone(tester);
      final app = await pumpApp(tester, fakes, locale: Locale(language));
      Future<void> settle() async {
        for (var n = 0; n < 5; n++) {
          await tester.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 100)));
          await tester.pumpAndSettle();
        }
      }

      await app.open('/support');
      await settle();
      await shoot(tester, '$folder/player-1-list-$language.png');
      await tester.tap(find.byType(GameButton).first);
      await settle();
      await shoot(tester, '$folder/player-2-new-$language.png');
      await app.open('/support/1001');
      await settle();
      await shoot(tester, '$folder/player-3-chat-$language.png');
      await tester.enterText(find.byType(GameField), 'Yes, they are back. Thank you!');
      await settle();
      await shoot(tester, '$folder/player-4-writing-$language.png');
      await tester.enterText(find.byType(GameField), '');
      fakes.support.arrives(
          1001, said(5, true, 11, 59, '', event: SupportEvent.resolved),
          stage: SupportStage.resolved);
      await settle();
      await shoot(tester, '$folder/player-5-solved-$language.png');
      if (language == 'en') {
        await app.open('/menu');
        await settle();
        await shoot(tester, '$folder/player-0-menu.png');
        await app.open('/settings');
        await settle();
        await tester.scrollUntilVisible(find.text('Write to support'), 200);
        await settle();
        await shoot(tester, '$folder/player-0-settings.png');
        usePhone(tester, const Size(1280, 800));
        await app.open('/support/1001');
        await settle();
        await shoot(tester, '$folder/player-6-web.png');
      }
      await tester.pumpAndSettle(const Duration(seconds: 5));
    });
  }
}
