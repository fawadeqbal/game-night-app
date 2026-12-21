import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_testing/gn_testing.dart';

import '../../support/fake_services.dart';
import '../../support/pump_app.dart';

void main() {
  setUpAll(loadFonts);

  for (final language in ['en', 'ur']) {
    testWidgets(
      'closed screens fit a small phone with large text ($language)',
      (tester) async {
        usePhone(tester, const Size(320, 568));
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearAllTestValues);
        final fakes = FakeServices(account: guest);
        final app = await pumpApp(tester, fakes, locale: Locale(language));
        // Every gate, a screen that isn't there yet and one that is off. An
        // overflow fails the test.
        fakes.config.kept.value = const AppConfig(off: {'store'});
        for (final screen in AppScreen.values) {
          await app.open(screen.path);
        }
        fakes.config.kept.value = AppConfig(
          maintenance: Maintenance(
            title: 'Back soon',
            message: 'Moving to a bigger server. ' * 5,
          ),
        );
        await tester.pumpAndSettle();
      },
    );
  }
}
