import 'package:flutter_test/flutter_test.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_render/gn_game_render.dart';
import 'package:gn_testing/gn_testing.dart';

import '../support/drawing_work.dart';
import '../support/fake_services.dart';
import '../support/friend_samples.dart';
import '../support/looks.dart';
import '../support/pump_app.dart';
import '../support/reward_samples.dart';
import '../support/samples.dart';
import '../support/store_samples.dart';

/// No screen may ask much of a phone while it scrolls or slides in. A screen
/// that fails here draws the same soft shadows again for every frame: draw them
/// once, with a `KeptPaint` or a `BakedPaint`.
const _layers = 6;
const _blurs = 42;

void main() {
  setUpAll(() async {
    await loadFonts();
    await BoardGrain.carrom.load();
    await loadAllLookArt();
  });

  late FakeServices fakes;
  setUp(() {
    fakes = FakeServices(account: ali);
    fakes.profile.kept.value = aliProfile;
    fakes.store.keptPrices.value = samplePrices;
    fakes.store.keptStore.value = sampleStore;
    fakes.store.keptOdds.value = sampleOdds;
    fakes.progress.kept.value = sampleProgress(
      coins: 12460,
      gems: 45,
    ).copyWith(challenges: sampleChallenges, nextRewardDay: 3, luckyLeft: 3);
    fakes.rewards.kept.value = sampleInviteActivities;
    fakes.rewards.month.value = sampleCalendar;
  });

  final screens = [
    for (final screen in AppScreen.values)
      if (!screen.signedOut) screen.path,
    for (final kind in LookKind.values) '/shop/${kind.name}',
    '/new/carrom',
    '/quick/double_six',
    '/cpu/double_six',
    '/offline/kat',
  ];

  Future<void> isLight(WidgetTester tester, String screen) async {
    Look.base.wear(tester, fakes);
    final app = await pumpApp(tester, fakes);
    await app.open(screen);
    // The first time, what is drawn once isn't there yet.
    drawingWork(tester);
    final work = drawingWork(tester);
    expect(work.layers, lessThanOrEqualTo(_layers));
    expect(work.blurs, lessThanOrEqualTo(_blurs));
  }

  for (final screen in screens) {
    testWidgets(
      '$screen is light to draw',
      (tester) => isLight(tester, screen),
    );
  }

  for (final id in ['onyx', 'mughal', 'truck']) {
    group('wearing $id', () {
      setUp(() {
        final progress = fakes.progress.kept.value!;
        fakes.progress.kept.value = progress.copyWith(
          equipped: {'dice': id, 'theme': id, 'frame': id},
          owned: {'dice:$id', 'theme:$id', 'frame:$id'},
        );
      });

      for (final screen in screens) {
        testWidgets(
          '$screen is light to draw',
          (tester) => isLight(tester, screen),
        );
      }
    });
  }
}
