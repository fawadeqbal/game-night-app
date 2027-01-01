import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_night/app/home_widgets.dart';

import '../../support/fake_services.dart';
import '../../support/pump_app.dart';
import '../../support/samples.dart';

const _daily = PlacedWidget(
  key: 'daily',
  kind: HomeWidgetKind.daily,
  size: Size(170, 170),
);

/// Drawing goes on outside a test's own time.
Future<void> _calm(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 2));
  for (var i = 0; i < 40; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump();
  }
}

void main() {
  late FakeServices fakes;

  setUp(() {
    fakes = FakeServices(account: ali)
      ..progress.kept.value = sampleProgress(claimedToday: true)
          .copyWith(streak: 4);
  });

  testWidgets('nothing is drawn without a widget', (tester) async {
    await pumpApp(tester, fakes);
    await _calm(tester);
    expect(fakes.homeWidgets.shows, 0);
  });

  testWidgets('a widget is drawn once, and again when it changes', (
    tester,
  ) async {
    fakes.homeWidgets.on = const [_daily];
    await pumpApp(tester, fakes);
    await _calm(tester);
    expect(fakes.homeWidgets.shows, 1);
    final [now, tomorrow, later] = fakes.homeWidgets.shown['daily']!;
    expect(now.from, isNull);
    expect(tomorrow.from!.isBefore(later.from!), isTrue);
    expect(now.light, isNotEmpty);
    expect(now.dark, isNot(now.light));

    // More coins, which it doesn't show.
    fakes.progress.kept.value = fakes.progress.kept.value!.copyWith(xp: 20);
    await _calm(tester);
    expect(fakes.homeWidgets.shows, 1);

    fakes.progress.kept.value = fakes.progress.kept.value!.copyWith(streak: 5);
    await _calm(tester);
    expect(fakes.homeWidgets.shows, 2);
  });

  testWidgets('a game is left alone until it is over', (tester) async {
    fakes.homeWidgets.on = const [_daily];
    final app = await pumpApp(tester, fakes);
    await app.open('/cpu');
    await _calm(tester);
    expect(fakes.homeWidgets.shows, 0);
    await app.back();
    await _calm(tester);
    expect(fakes.homeWidgets.shows, 1);
  });

  testWidgets('each part of a wide one knows where it leads', (tester) async {
    fakes.homeWidgets.on = const [
      PlacedWidget(
        key: 'play',
        kind: HomeWidgetKind.play,
        size: Size(364, 170),
      ),
      PlacedWidget(
        key: 'lock',
        kind: HomeWidgetKind.daily,
        size: Size.zero,
        isPlain: true,
      ),
    ];
    await pumpApp(tester, fakes);
    await _calm(tester);
    final [play] = fakes.homeWidgets.shown['play']!;
    expect(play.links.map((link) => link.location), [
      '/quick',
      '/new/double_six',
      '/new/snakes',
      '/new/carrom',
      '/new/kat',
      '/new/ludo',
      '/new/tic_tac_toe',
    ]);
    for (final (:place, location: _) in play.links) {
      expect(place.left, greaterThan(0));
      expect(place.right, lessThan(1));
    }
    final lock = fakes.homeWidgets.shown['lock']!.first;
    expect(lock.light, isNull);
    expect(lock.facts!.title, '4');
  });
}
