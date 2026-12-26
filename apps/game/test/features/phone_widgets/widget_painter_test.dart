import 'package:flutter_test/flutter_test.dart';
import 'package:game_night/app/home_widgets.dart';
import 'package:game_night/features/phone_widgets/widget_moments.dart';
import 'package:game_night/features/phone_widgets/widget_painter.dart';
import 'package:game_night/features/phone_widgets/widget_source.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_testing/gn_testing.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_services.dart';
import '../../support/samples.dart';
import '../../support/store_samples.dart';

final _now = DateTime(2026, 12, 25, 9);

DailyChallenge _challenge(String id, int progress) => DailyChallenge(
  id: id,
  goal: 3,
  progress: progress,
  xp: 40,
  coins: 0,
  done: progress == 3,
);

final _source = WidgetSource(
  account: ali,
  prices: samplePrices,
  progress: sampleProgress(coins: 2450, level: 12).copyWith(
    today: DateTime(2026, 12, 25),
    streak: 4,
    nextRewardDay: 5,
    items: {'freeze': 3},
    challenges: [
      _challenge('play3', 2),
      _challenge('ladders3', 3),
      _challenge('lastroll', 0),
    ],
  ),
  ranked: const RankedSeason(
    season: '2026-12',
    daysLeft: 6,
    points: 460,
    bestPoints: 460,
    record: PlayRecord(),
    tier: RankTier.silver,
    players: 41,
    medals: [],
    place: 9,
  ),
  cups: const [],
  weekly: [
    WeeklyCup(
      id: 'w',
      name: 'The cup of all our friends on Friday',
      game: GameKind.snakes,
      hostId: 'ali',
      hostName: 'Ali',
      nextAt: DateTime(2026, 12, 25, 20),
      isOn: true,
      isInvited: true,
      code: 'CUP234',
      champions: [PastChampion(tournamentId: 't', name: 'Hina', at: _now)],
    ),
  ],
  people: const [
    Person(userId: 'sara', name: 'Sara', relation: Relation.friend),
  ],
);

/// A widget is drawn where nobody sees that something didn't fit.
void main() {
  setUpAll(() async {
    await loadFonts();
    await initializeDateFormatting();
  });

  for (final language in ['en', 'ur']) {
    for (final kind in HomeWidgetKind.values) {
      testWidgets('all of ${kind.name} fits in any size in $language', (
        tester,
      ) async {
        final words = lookupAppLocalizations(Locale(language));
        final look = (
          board: Board.classic,
          mode: ThemeMode.light,
          logo: LogoColor.standard,
          locale: Locale(language),
          direction: language == 'ur' ? TextDirection.rtl : TextDirection.ltr,
        );
        await tester.runAsync(() async {
          for (final source in [_source, const WidgetSource()]) {
            for (final moment in widgetMoments(kind, source, words, _now)) {
              for (final size in const [
                Size(150, 150),
                Size(160, 215),
                Size(340, 150),
                Size(340, 460),
              ]) {
                final picture = await WidgetPainter.paint(
                  PlacedWidget(key: 'one', kind: kind, size: size, scale: 1),
                  moment,
                  look,
                );
                expect(picture.light, isNotEmpty);
                expect(tester.takeException(), isNull, reason: moment.says);
              }
            }
          }
        });
      });
    }
  }
}
