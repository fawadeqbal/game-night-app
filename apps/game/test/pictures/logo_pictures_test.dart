import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:game_night/app/home_widgets.dart';
import 'package:game_night/features/phone_widgets/widget_moments.dart';
import 'package:game_night/features/phone_widgets/widget_painter.dart';
import 'package:game_night/features/phone_widgets/widget_source.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_testing/gn_testing.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fake_services.dart';
import '../support/pump_app.dart';
import '../support/samples.dart';

const _out = '/tmp/out/pictures';

void main() {
  setUpAll(() async {
    await loadFonts();
    await initializeDateFormatting();
    await loadAllLookArt();
  });

  for (final (board, mode) in [
    ('midnight', 'dark'),
    ('midnight', 'light'),
    ('classic', 'light'),
    ('wood', 'light'),
  ]) {
    for (final color in LogoColor.values) {
      for (final place in ['home', 'settings']) {
        testWidgets('$board $mode ${color.name} $place', (tester) async {
          final fakes = FakeServices(account: ali);
          fakes.progress.kept.value = sampleProgress().copyWith(
            equipped: {'theme': board, 'dice': 'classic'},
          );
          fakes.settings.values.addAll({
            'mode': mode,
            'board': board,
            'logo_color': color.name,
          });
          usePhone(tester);
          final app = await pumpApp(tester, fakes);
          if (place == 'settings') {
            await app.open('/settings');
            await Scrollable.ensureVisible(
              tester.element(find.byType(LogoColorField)),
              alignment: .4,
            );
            await tester.pumpAndSettle();
          }
          await shoot(tester, '$_out/${place}_${board}_${mode}_${color.name}.png');
        });
      }
    }
  }

  testWidgets('urdu', (tester) async {
    final fakes = FakeServices(account: ali);
    fakes.settings.values.addAll({'mode': 'dark', 'logo_color': 'teal'});
    usePhone(tester);
    final app = await pumpApp(tester, fakes, locale: const Locale('ur'));
    await app.open('/settings');
    await Scrollable.ensureVisible(
      tester.element(find.byType(LogoColorField)),
      alignment: .4,
    );
    await tester.pumpAndSettle();
    await shoot(tester, '$_out/settings_urdu.png');
  });

  testWidgets('small phone, large text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final fakes = FakeServices(account: ali);
    fakes.settings.values.addAll({'mode': 'light', 'logo_color': 'green'});
    usePhone(tester, const Size(320, 568));
    final app = await pumpApp(tester, fakes);
    await app.open('/settings');
    await Scrollable.ensureVisible(
      tester.element(find.byType(LogoColorField)),
      alignment: .2,
    );
    await tester.pumpAndSettle();
    await shoot(tester, '$_out/settings_large_text.png');
  });

  testWidgets('sign in', (tester) async {
    final fakes = FakeServices();
    fakes.settings.values.addAll({'mode': 'dark', 'logo_color': 'pink'});
    usePhone(tester);
    await pumpApp(tester, fakes);
    await shoot(tester, '$_out/sign_in.png');
  });

  for (final color in [LogoColor.red, LogoColor.blue]) {
    testWidgets('share card ${color.name}', (tester) async {
      usePhone(tester, ShareCard.size);
      await tester.pumpWidget(
        ScreenShot(
          child: WornLogo(
            color: color,
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: GameTheme.build(Board.midnight, Brightness.dark),
              home: const ShareCard(
                invitation: 'Play with us',
                address: 'play.fawadiqbal.dev',
                child: SizedBox(height: 200),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await shoot(tester, '$_out/share_${color.name}.png');
    });
    testWidgets('widget ${color.name}', (tester) async {
      final words = lookupAppLocalizations(const Locale('en'));
      await tester.runAsync(() async {
        final moment = widgetMoments(
          HomeWidgetKind.play,
          WidgetSource(account: ali),
          words,
          DateTime(2026, 12, 26, 12),
        ).first;
        final picture = await WidgetPainter.paint(
          const PlacedWidget(
            key: 'one',
            kind: HomeWidgetKind.play,
            size: Size(340, 150),
            scale: 2,
          ),
          moment,
          (
            board: Board.midnight,
            mode: ThemeMode.dark,
            logo: color,
            locale: const Locale('en'),
            direction: TextDirection.ltr,
          ),
        );
        File('$_out/widget_${color.name}.png')
          ..parent.createSync(recursive: true)
          ..writeAsBytesSync(picture.light!);
      });
    });
  }
}
