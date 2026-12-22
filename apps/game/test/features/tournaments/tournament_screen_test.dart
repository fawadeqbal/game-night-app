import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_testing/gn_testing.dart';

import '../../support/fake_services.dart';
import '../../support/looks.dart';
import '../../support/pump_app.dart';
import '../../support/samples.dart';
import '../../support/tournament_samples.dart';

void main() {
  setUpAll(loadFonts);

  late FakeServices fakes;

  setUp(() {
    fakes = FakeServices(account: ali);
    fakes.progress.kept.value = sampleProgress(coins: 1200, gems: 5, level: 7);
    fakes.tournaments.own.value = const [];
    fakes.tournaments.public.value = const [];
  });

  /// It is live for as long as it is open, so nothing here ever settles.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<TestApp> start(
    WidgetTester tester,
    TournamentDetail? cup, {
    Look look = Look.base,
  }) async {
    fakes.tournaments.current = cup;
    look.wear(tester, fakes);
    final app = await pumpApp(tester, fakes);
    await app.open('/t/CUP234');
    await settle(tester);
    return app;
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    // In the middle, clear of the bar at the top and the dock.
    await Scrollable.ensureVisible(tester.element(finder), alignment: .5);
    await settle(tester);
    await tester.tap(finder);
    await settle(tester);
  }

  group('the sign-up', () {
    testWidgets('has the code, the players and the plan', (tester) async {
      await start(tester, cupWith(sampleCup()));
      expect(find.text("Ali's Cup"), findsOne);
      expect(find.text('CUP234'), findsOne);
      expect(find.text('4 of 8'), findsOne);
      expect(find.text('Ali (you)'), findsOne);
      expect(find.text('More players can still join'), findsOne);
      expect(
        find.text('The draw: 4 players · 2 rounds: Semi-final, Final'),
        findsOne,
      );
      expect(find.text('Draw fixtures and start'), findsOne);
    });

    testWidgets('only starts with two', (tester) async {
      await start(tester, cupWith(sampleCup(), players: ['ali']));
      expect(find.text('Needs 2 players to start'), findsOne);
      expect(find.text('Draw fixtures and start'), findsNothing);
    });

    testWidgets('starts, and tells everyone', (tester) async {
      await start(tester, cupWith(sampleCup()));
      await tester.tap(find.text('Draw fixtures and start'));
      fakes.tournaments.change(
        cupWith(
          sampleCup(status: TournamentStatus.playing, rounds: 2),
          matches: [
            cupMatch(1, 0, MatchStatus.ready, first: 'ali', second: 'sara'),
            cupMatch(1, 1, MatchStatus.ready, first: 'omar', second: 'zoya'),
            cupMatch(2, 0, MatchStatus.waiting),
          ],
        ),
      );
      await settle(tester);
      expect(fakes.tournaments.asked, ['start']);
      expect(find.text('The draw is made. Good luck!'), findsOne);
      expect(find.text('Play match'), findsOne);
    });

    testWidgets('the organiser takes someone out at once', (tester) async {
      await start(tester, cupWith(sampleCup()));
      await tap(tester, find.bySemanticsLabel('Remove Omar'));
      expect(find.text('Remove Omar?'), findsOne);
      fakes.tournaments.current = cupWith(
        sampleCup(),
        players: ['ali', 'sara', 'zoya'],
      );
      await tester.tap(find.text('Remove'));
      await settle(tester);
      expect(fakes.tournaments.asked, ['remove omar']);
      expect(find.text('Omar'), findsNothing);
      expect(find.text('3 of 8'), findsOne);
    });

    testWidgets('a change shows at once, and goes back when it fails', (
      tester,
    ) async {
      await start(tester, cupWith(sampleCup(isPublic: true)));
      fakes.tournaments
        ..failure = const NetworkFailure()
        ..asksOnly = true;
      await tap(tester, find.text('Invite only'));
      expect(fakes.tournaments.asked, ['public false']);
      expect(find.textContaining('Anyone can find it under Open'), findsOne);
    });

    testWidgets('the size and the rules are saved together', (tester) async {
      await start(tester, cupWith(sampleCup()));
      await tap(tester, find.text('16'));
      expect(fakes.tournaments.asked, ["update Ali's Cup 16"]);
      // Fewer than are in it already is no choice.
      expect(find.text('4'), findsOne);
    });

    testWidgets('the fee is fixed once someone joined', (tester) async {
      await start(tester, cupWith(sampleCup(fee: 100, pot: 400)));
      expect(
        find.textContaining('Entry fee 100 coins. Pot so far: 400.'),
        findsOne,
      );
      expect(
        find.textContaining('only change before anyone else joins'),
        findsOne,
      );
    });

    testWidgets('a player waits, and can leave', (tester) async {
      final app = await start(tester, cupWith(sampleCup(hostId: 'sara')));
      expect(find.text('Waiting for Sara to make the draw'), findsOne);
      expect(find.text('Customize'), findsNothing);
      await tap(tester, find.text('Leave tournament'));
      await tester.tap(find.text('Tap again to leave'));
      await settle(tester);
      expect(fakes.tournaments.asked, ['leave cup-CUP234']);
      expect(app.path.last, '/tournaments');
    });

    testWidgets('sets and clears the start time', (tester) async {
      await start(
        tester,
        cupWith(sampleCup(startsAt: DateTime(2030, 1, 2, 20))),
      );
      expect(find.textContaining('Jan 2'), findsOne);
      await tap(tester, find.text('Clear the start time'));
      expect(fakes.tournaments.asked, ['schedule null']);
      expect(find.text('Start time cleared'), findsOne);
    });

    testWidgets('one who was removed is told', (tester) async {
      final app = await start(tester, cupWith(sampleCup(hostId: 'sara')));
      fakes.tournaments.found = _invitation();
      fakes.tournaments.change(null);
      await settle(tester);
      expect(find.text('You are no longer in this tournament'), findsOne);
      expect(app.path.last, '/tournaments');
    });

    testWidgets('a deleted one says so', (tester) async {
      await start(tester, cupWith(sampleCup(hostId: 'sara')));
      fakes.tournaments.change(null);
      await settle(tester);
      expect(find.text('This tournament was deleted'), findsOne);
    });
  });

  group('the invitation', () {
    testWidgets('joins, and is in', (tester) async {
      fakes.tournaments.found = _invitation(fee: 50, pot: 150);
      await start(tester, null);
      expect(find.text('Sara invited you to a tournament'), findsOne);
      expect(find.text('spots left'), findsOne);
      fakes.tournaments.current = cupWith(sampleCup(hostId: 'sara'));
      await tap(tester, find.text('Join · 50'));
      expect(fakes.tournaments.asked, ['join CUP234']);
      expect(find.text("You're in! 50 coins paid"), findsOne);
      expect(find.text('Waiting for Sara to make the draw'), findsOne);
    });

    testWidgets('a full one has no button', (tester) async {
      fakes.tournaments.found = _invitation(players: 8);
      await start(tester, null);
      expect(find.text('This tournament is full.'), findsOne);
      expect(find.text('Join tournament'), findsNothing);
    });

    testWidgets('no such code', (tester) async {
      await start(tester, null);
      expect(find.text('Tournament not found'), findsOne);
      expect(find.textContaining('CUP234'), findsOne);
    });

    testWidgets('no answer can be tried again', (tester) async {
      fakes.tournaments.failure = const NetworkFailure();
      await start(tester, null);
      expect(find.text("Couldn't open the tournament"), findsOne);
      fakes.tournaments
        ..failure = null
        ..current = cupWith(sampleCup());
      await tester.tap(find.text('Try again'));
      await settle(tester);
      expect(find.text("Ali's Cup"), findsOne);
    });
  });

  final knockout = cupWith(
    sampleCup(status: TournamentStatus.playing, rounds: 2),
    out: {'zoya': 1},
    matches: [
      cupMatch(1, 0, MatchStatus.ready, first: 'ali', second: 'sara'),
      cupMatch(
        1,
        1,
        MatchStatus.done,
        first: 'omar',
        second: 'zoya',
        score: (31, 24),
        winnerId: 'omar',
      ),
      cupMatch(2, 0, MatchStatus.waiting, second: 'omar'),
    ],
  );

  group('a knockout', () {
    testWidgets('opens my match', (tester) async {
      final app = await start(tester, knockout);
      expect(find.text('Your match is ready'), findsOne);
      expect(find.text('Out in semi-final · 0 wins'), findsOne);
      await tap(tester, find.text('Play match'));
      expect(fakes.tournaments.asked, ['play match-1-0']);
      expect(app.path.last, '/room/ROOM23');
    });

    testWidgets('says who may come to the final', (tester) async {
      await start(tester, knockout);
      expect(find.text('Ali or Sara'), findsOne);
    });

    testWidgets('the organiser gives a match away', (tester) async {
      await start(tester, knockout);
      await tap(tester, find.text('YOUR MATCH'));
      expect(find.text('Ali vs Sara'), findsOne);
      await tester.tap(find.text('Sara goes through'));
      await settle(tester);
      expect(fakes.tournaments.asked, isEmpty);
      await tester.tap(find.text('Tap again to confirm'));
      await settle(tester);
      expect(fakes.tournaments.asked, ['award match-1-0 sara']);
      expect(find.text('Match awarded'), findsOne);
      expect(find.text('Ali vs Sara'), findsNothing);
    });

    testWidgets('who is out can watch the rest', (tester) async {
      fakes.tournaments.room = 'ROOM23';
      final app = await start(
        tester,
        cupWith(
          sampleCup(
            status: TournamentStatus.playing,
            rounds: 2,
            hostId: 'sara',
          ),
          out: {'ali': 1},
          matches: [
            cupMatch(
              1,
              0,
              MatchStatus.done,
              first: 'ali',
              second: 'sara',
              score: (20, 25),
              winnerId: 'sara',
            ),
            cupMatch(
              1,
              1,
              MatchStatus.playing,
              first: 'omar',
              second: 'zoya',
              roomId: 'r1',
            ),
            cupMatch(2, 0, MatchStatus.waiting, first: 'sara'),
          ],
        ),
      );
      expect(find.text('Knocked out'), findsOne);
      expect(find.textContaining('Sara went through 25 to 20.'), findsOne);
      await tap(tester, find.text('Watch'));
      expect(app.path.last, '/room/ROOM23');
    });

    testWidgets('has its champion', (tester) async {
      await start(tester, _finished);
      expect(find.text('Ali (you!)'), findsOne);
      expect(find.text('Champion · 2 wins'), findsOne);
      expect(find.text('Runner-up · 1 win'), findsOne);
    });
  });

  testWidgets('a league has its table and matchdays', (tester) async {
    await start(tester, _league);
    expect(find.text('Table'), findsOne);
    expect(find.text('1 of 3 played'), findsOne);
    expect(find.text('Your match is ready · 1 to play'), findsOne);
    expect(
      find.bySemanticsLabel(RegExp(r'^1\. Ali\. Played 1 · Won 1')),
      findsOne,
    );
    expect(find.text('MATCHDAY 3'), findsOne);
  });

  group('looks right', () {
    final cups = {
      'sign-up': cupWith(sampleCup(isPublic: true)),
      'knockout': knockout,
      'finished': _finished,
      'league': _league,
    };
    for (final look in Look.values) {
      for (final MapEntry(key: name, value: cup) in cups.entries) {
        testWidgets('$name in ${look.name}', (tester) async {
          await start(tester, cup, look: look);
          final list = find.byType(Scrollable).first;
          for (var page = 0; page < 6; page++) {
            expect(tester.takeException(), isNull);
            await tester.drag(list, const Offset(0, -600));
            await settle(tester);
          }
        });
      }
    }
  });
}

TournamentPreview _invitation({int players = 3, int fee = 0, int pot = 0}) =>
    TournamentPreview(
      code: 'CUP234',
      name: "Sara's Cup",
      game: GameKind.doubleSix,
      rules: const GameRules.doubleSix(),
      format: TournamentFormat.knockout,
      status: TournamentStatus.registration,
      players: players,
      maxPlayers: 8,
      fee: fee,
      pot: pot,
      joined: false,
      canJoin: true,
      hostName: 'Sara',
    );

final _finished = cupWith(
  sampleCup(
    status: TournamentStatus.finished,
    rounds: 2,
    championId: 'ali',
    championName: 'Ali',
  ),
  out: {'sara': 1, 'zoya': 1, 'omar': 2},
  matches: [
    cupMatch(
      1,
      0,
      MatchStatus.done,
      first: 'ali',
      second: 'sara',
      score: (30, 25),
      winnerId: 'ali',
    ),
    cupMatch(
      1,
      1,
      MatchStatus.done,
      first: 'omar',
      second: 'zoya',
      score: (31, 24),
      winnerId: 'omar',
    ),
    cupMatch(
      2,
      0,
      MatchStatus.done,
      first: 'ali',
      second: 'omar',
      score: (28, 27),
      winnerId: 'ali',
    ),
  ],
);

final _league = cupWith(
  sampleCup(
    format: TournamentFormat.roundRobin,
    status: TournamentStatus.playing,
    rounds: 3,
  ),
  players: ['ali', 'sara', 'omar'],
  matches: [
    cupMatch(
      1,
      0,
      MatchStatus.done,
      first: 'ali',
      second: 'sara',
      score: (30, 25),
      winnerId: 'ali',
    ),
    cupMatch(2, 0, MatchStatus.ready, first: 'omar', second: 'ali'),
    cupMatch(3, 0, MatchStatus.ready, first: 'sara', second: 'omar'),
  ],
);
