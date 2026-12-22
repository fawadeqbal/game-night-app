import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:game_night/app/home_widgets.dart';
import 'package:game_night/features/phone_widgets/widget_moment.dart';
import 'package:game_night/features/phone_widgets/widget_moments.dart';
import 'package:game_night/features/phone_widgets/widget_source.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../../support/fake_services.dart';
import '../../support/samples.dart';

final _words = lookupAppLocalizations(const Locale('en'));

/// 5 PM on December 22 in Pakistan.
final _now = DateTime.utc(2026, 12, 22, 12);

List<WidgetMoment> _moments(HomeWidgetKind kind, WidgetSource source) =>
    widgetMoments(kind, source, _words, _now);

List<String> _says(HomeWidgetKind kind, WidgetSource source) => [
  for (final moment in _moments(kind, source)) moment.says,
];

const _stage = MatchStage(
  tournament: 'Friday cup',
  format: TournamentFormat.knockout,
  round: 2,
  rounds: 3,
);

WeeklyCup _weekly(DateTime at) => WeeklyCup(
  id: 'w',
  name: 'Friday cup',
  game: GameKind.carrom,
  hostId: 'ali',
  hostName: 'Ali',
  nextAt: at,
  isOn: true,
  isInvited: true,
  code: 'CUP234',
  champions: [PastChampion(tournamentId: 't', name: 'Hina', at: _now)],
);

void main() {
  setUpAll(initializeDateFormatting);

  test('Play leads to a game, or back to the one that waits', () {
    expect(_says(HomeWidgetKind.play, const WidgetSource()), ['Pick a game']);
    final waiting = _moments(
      HomeWidgetKind.play,
      const WidgetSource(
        account: ali,
        ongoing: [
          Ongoing.room(
            id: 'r',
            code: 'ABC234',
            name: "Sara's room",
            status: RoomStatus.playing,
            kind: RoomKind.casual,
          ),
        ],
      ),
    );
    expect(waiting.first.says, contains("Sara's room"));
    expect(waiting.first.location, '/room/ABC234');
    expect(waiting.last.says, 'Pick a game');
    expect(waiting.last.from!.isAfter(_now), isTrue);
  });

  test('signed out, every other one asks to sign in', () {
    for (final kind in HomeWidgetKind.values.skip(1)) {
      final [only] = _moments(kind, const WidgetSource());
      expect(only.location, '/login');
    }
  });

  test('a guest is asked to save first where the app asks too', () {
    const source = WidgetSource(account: guest);
    for (final (kind, place) in [
      (HomeWidgetKind.rank, '/ranked'),
      (HomeWidgetKind.cup, '/tournaments'),
      (HomeWidgetKind.friends, '/friends'),
    ]) {
      final [only] = _moments(kind, source);
      expect(only.says, contains('Save your progress'));
      expect(only.location, place);
    }
  });

  test('what is not known yet changes nothing', () {
    const source = WidgetSource(account: ali);
    for (final kind in HomeWidgetKind.values.skip(1)) {
      expect(_moments(kind, source), isEmpty, reason: kind.name);
    }
  });

  test('the streak goes on after midnight, then ends', () {
    final moments = _moments(
      HomeWidgetKind.daily,
      WidgetSource(
        account: ali,
        progress: sampleProgress(claimedToday: true).copyWith(streak: 4),
      ),
    );
    expect(
      [for (final m in moments) (m.from?.toUtc(), m.says)],
      [
        (null, '4-day streak. Come back tomorrow for the next reward'),
        (DateTime.utc(2026, 12, 22, 19), '4-day streak. Day 5. Claim day 5'),
        (
          DateTime.utc(2026, 12, 23, 19),
          'Start a new streak. Day 1. Claim day 1',
        ),
      ],
    );
    expect(moments.first.facts!.title, '4');
  });

  test('challenges count, and are new the day after', () {
    final says = _says(
      HomeWidgetKind.goals,
      WidgetSource(
        account: ali,
        progress: sampleProgress().copyWith(
          challenges: const [
            DailyChallenge(
              id: 'play3',
              goal: 3,
              progress: 2,
              xp: 40,
              coins: 0,
              done: false,
            ),
            DailyChallenge(
              id: 'unknown',
              goal: 3,
              progress: 2,
              xp: 40,
              coins: 0,
              done: false,
            ),
          ],
        ),
      ),
    );
    expect(says, hasLength(2));
    expect(says.first, endsWith('2 of 3'));
    expect(says.last, 'Three new challenges are ready');
  });

  test('ranked counts the days, then says the season is new', () {
    final moments = _moments(
      HomeWidgetKind.rank,
      const WidgetSource(
        account: ali,
        ranked: RankedSeason(
          season: '2026-12',
          daysLeft: 9,
          points: 460,
          bestPoints: 460,
          record: PlayRecord(),
          tier: RankTier.silver,
          players: 41,
          medals: [],
          place: 9,
        ),
      ),
    );
    expect(
      moments.first.says,
      'Silver. 460 points · #9 of 41. 240 points to Gold. 9 days left',
    );
    expect(moments[1].says, endsWith('8 days left'));
    expect(moments[1].from, DateTime.utc(2026, 12, 22, 19));
    expect(moments.last.from, DateTime.utc(2026, 12, 31, 19));
    expect(moments.last.says, contains('A new season has started'));
  });

  test('a cup: its day, a clock on the day, then next week', () {
    final at = DateTime(2026, 12, 25, 20);
    final moments = _moments(
      HomeWidgetKind.cup,
      WidgetSource(account: ali, cups: const [], weekly: [_weekly(at)]),
    );
    expect(
      [for (final m in moments) (m.from, m.facts!.until, m.location)],
      [
        (null, null, '/t/CUP234'),
        (DateTime(2026, 12, 25), at, '/t/CUP234'),
        (at, null, '/t/CUP234'),
        (at.add(const Duration(hours: 3)), null, '/tournaments'),
      ],
    );
    expect(moments.first.says, contains('Last champion: Hina'));
    expect(moments.last.says, contains('Jan 1'));
  });

  test('a match that is ready comes before the next cup', () {
    final moments = _moments(
      HomeWidgetKind.cup,
      const WidgetSource(
        account: ali,
        cups: [],
        ongoing: [
          Ongoing.match(
            tournamentCode: 'CUP234',
            stage: _stage,
            isStarted: false,
          ),
        ],
      ),
    );
    expect(moments.first.says, 'Friday cup. Match ready. Semi-final');
    expect(moments.last.says, contains('No cup is planned'));
  });

  test('friends: invites, then games, which are soon over', () {
    final moments = _moments(
      HomeWidgetKind.friends,
      WidgetSource(
        account: ali,
        people: const [
          Person(userId: 'sara', name: 'Sara', relation: Relation.friend),
        ],
        invites: [
          GameInvite(
            id: 'i',
            fromId: 'sara',
            fromName: 'Sara',
            isTournament: false,
            code: 'ABC234',
            title: "Sara's room",
            at: _now,
            dismissed: false,
          ),
        ],
        live: const [
          LiveGame(
            roomId: 'r',
            code: 'DEF234',
            roomName: 'Late night',
            game: GameKind.carrom,
            kind: RoomKind.casual,
            players: [aliInRoom, saraInRoom],
            friendIds: {'sara'},
          ),
        ],
      ),
    );
    expect(moments.first.says, contains('Sara invited you'));
    expect(moments.first.says, contains('Sara is playing, Carrom'));
    expect(moments.last.says, isNot(contains('is playing')));
  });
}
