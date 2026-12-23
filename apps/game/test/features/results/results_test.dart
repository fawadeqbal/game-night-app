import 'package:flutter_test/flutter_test.dart';
import 'package:game_night/app/alert_phone.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_testing/gn_testing.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_services.dart';
import '../../support/history_samples.dart';
import '../../support/looks.dart';
import '../../support/pump_app.dart';
import '../../support/samples.dart';

const _sara = Account(id: 'sara', isGuest: false, chosenName: 'Sara');

Map<String, Object?> _roll(List<List<int>> throws, int value) => {
  'rolls': throws,
  'value': value,
  'cancelled': value == 0,
};

/// The game in the web's screenshots: Ali 36, Sara 29.
final _players = [
  aliInRoom.copyWith(
    score: 36,
    state: {
      'results': [
        _roll([
          [6, 6],
          [6, 6],
          [5, 4],
        ], 33),
        _roll([
          [6, 6],
          [6, 6],
          [6, 6],
        ], 0),
        _roll([
          [1, 2],
        ], 3),
      ],
    },
  ),
  saraInRoom.copyWith(
    score: 29,
    state: {
      'results': [
        _roll([
          [4, 5],
        ], 9),
        _roll([
          [6, 6],
          [2, 4],
        ], 18),
        _roll([
          [1, 1],
        ], 2),
      ],
    },
  ),
];

final _omar = _players.last.copyWith(
  userId: 'omar',
  name: 'Omar',
  seat: 2,
  score: 20,
);

RoomSnapshot _room(
  RoomStatus status, {
  List<RoomPlayer>? players,
  List<String> ready = const [],
  String hostId = 'ali',
  required DateTime at,
}) => RoomSnapshot(
  room:
      sampleRoom(
        code: 'U5F9H2',
        name: 'Friday night',
        status: status,
        hostId: hostId,
        rules: const GameRules.doubleSix(results: 3),
      ).copyWith(
        round: 1,
        turnSeat: status == RoomStatus.playing ? 0 : null,
        updatedAt: at,
        state: {if (ready.isNotEmpty) 'rematch': ready},
      ),
  players: players ?? _players,
);

void main() {
  setUpAll(loadFonts);

  late FakeServices fakes;
  setUp(() => fakes = FakeServices(account: ali));

  DateTime now() => fakes.clock.now();

  GameRecord record() => GameRecord(
    id: 'game-1',
    game: GameKind.doubleSix,
    roomName: 'Friday night',
    round: 1,
    rules: const GameRules.doubleSix(results: 3),
    startedAt: now().subtract(const Duration(minutes: 1)),
    finishedAt: now(),
    moves: const ['a move'],
    players: [
      for (final (index, player) in _players.indexed)
        GameRecordPlayer(
          userId: player.userId,
          name: player.name,
          seat: player.seat,
          score: player.score,
          rank: index + 1,
        ),
    ],
  );

  /// Opens the room during the game's last moment, and ends it.
  Future<TestApp> finish(
    WidgetTester tester, {
    Look look = Look.base,
    List<RoomPlayer>? players,
    String hostId = 'ali',
    Progress? before,
    Progress? after,
    WaitingCounts? waiting,
    Locale locale = const Locale('en'),
    bool rewardsFail = false,
  }) async {
    fakes.progress.kept
      ..value = before ?? sampleProgress(coins: 100)
      ..answer = rewardsFail
          ? const Err(NetworkFailure())
          : Ok(after ?? sampleProgress(coins: 150, intoLevel: 20));
    if (waiting != null) fakes.notifications.counts.answer = Ok(waiting);
    fakes.history.record = record();
    fakes.rooms.current = _room(
      RoomStatus.playing,
      players: players,
      hostId: hostId,
      at: now(),
    );
    look.wear(tester, fakes);
    final app = await pumpApp(tester, fakes, locale: locale);
    app.navigation.open('/room/u5f9h2');
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(seconds: 3));
    await fakes.room.change(
      _room(RoomStatus.finished, players: players, hostId: hostId, at: now()),
    );
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(seconds: 1));
    return app;
  }

  /// Past the rewards, clear of the rematch at the bottom.
  Future<void> scroll(WidgetTester tester) async {
    await tester.drag(find.byType(ResultHero), const Offset(0, -300));
    await tester.pump();
  }

  Future<void> ready(
    WidgetTester tester,
    List<String> ids, {
    List<RoomPlayer>? players,
  }) async {
    await fakes.room.change(
      _room(RoomStatus.finished, players: players, ready: ids, at: now()),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }

  final challenge = sampleProgress().copyWith(
    challenges: const [
      DailyChallenge(
        id: 'dsix2',
        goal: 2,
        progress: 2,
        xp: 50,
        coins: 0,
        done: true,
      ),
    ],
  );

  group('on every phone', () {
    for (final look in Look.values) {
      testWidgets('victory (${look.name})', (tester) async {
        await finish(
          tester,
          look: look,
          after: challenge.copyWith(balance: const Money(coins: 150), level: 2),
          waiting: const WaitingCounts(activities: 2),
        );
        await look.check(tester, 'double-six/results-victory', within: .4);
      });

      testWidgets('defeat (${look.name})', (tester) async {
        fakes = FakeServices(account: _sara);
        await finish(
          tester,
          look: look,
          after: sampleProgress(coins: 110, intoLevel: 20),
          waiting: const WaitingCounts(activities: 1),
        );
        await look.check(tester, 'double-six/results-defeat', within: .3);
      });

      testWidgets('a rematch asked, in Urdu (${look.name})', (tester) async {
        await finish(tester, look: look, locale: const Locale('ur'));
        await ready(tester, ['sara']);
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('notifications', () {
    final offer = find.text('Never miss your turn');

    testWidgets('are offered once the results were read', (tester) async {
      fakes.alertPhone.access = AlertAccess.askable;
      await finish(tester);
      expect(offer, findsNothing);
      await tester.pump(const Duration(seconds: 4));
      await tester.pump(const Duration(seconds: 1));
      expect(offer, findsOne);
      await tester.tap(find.text('Not now'));
      await tester.pump(const Duration(seconds: 1));
      expect(offer, findsNothing);
      expect(fakes.alertPhone.asked, 0);
      expect(fakes.settings.values['alerts_offers'], startsWith('1 '));
    });

    testWidgets('are not again within three days', (tester) async {
      fakes.alertPhone.access = AlertAccess.askable;
      final yesterday = now().subtract(const Duration(days: 1));
      fakes.settings.values['alerts_offers'] =
          '1 ${yesterday.millisecondsSinceEpoch}';
      await finish(tester);
      await tester.pump(const Duration(seconds: 6));
      expect(offer, findsNothing);
    });

    testWidgets('are not once switched off', (tester) async {
      fakes.alertPhone.access = AlertAccess.askable;
      fakes.settings.values['alerts_for'] = 'off';
      await finish(tester);
      await tester.pump(const Duration(seconds: 6));
      expect(offer, findsNothing);
    });
  });

  group('the result', () {
    testWidgets('says who won, by how much and how long it took', (
      tester,
    ) async {
      await finish(tester);
      expect(find.text('Victory!'), findsOneWidget);
      expect(find.text('Top score of 36.'), findsOneWidget);
      expect(find.text('1 min'), findsOneWidget);
      expect(find.text('3 rolls · 1 cancelled'), findsOneWidget);
      expect(find.text('6+6 6+6 6+6'), findsOneWidget);
    });

    testWidgets('third of three is a place, not a defeat', (tester) async {
      fakes = FakeServices(
        account: const Account(id: 'omar', isGuest: false, chosenName: 'Omar'),
      );
      await finish(tester, players: [..._players, _omar]);
      expect(find.text('3rd place'), findsOneWidget);
    });

    testWidgets('level at the top is a draw', (tester) async {
      await finish(
        tester,
        players: [_players.first, _players.last.copyWith(score: 36)],
      );
      expect(find.text('Draw!'), findsOneWidget);
      expect(
        find.text('Ali and Sara share the top score of 36.'),
        findsOneWidget,
      );
    });

    testWidgets('the other one leaving is a win without a score to beat', (
      tester,
    ) async {
      await finish(
        tester,
        players: [_players.first, _players.last.copyWith(forfeited: true)],
      );
      expect(find.text('Victory!'), findsOneWidget);
      expect(find.text('Sara left the game.'), findsOneWidget);
      expect(find.text('Left during the game'), findsOneWidget);
    });

    testWidgets('someone who leaves after it stays on the podium', (
      tester,
    ) async {
      await finish(tester);
      await ready(tester, [], players: [_players.first]);
      expect(find.text('Sara'), findsWidgets);
      expect(find.text('GONE'), findsOneWidget);
    });

    testWidgets('an old result opens quietly, without rewards', (tester) async {
      fakes.history.record = record();
      fakes.rooms.current = _room(RoomStatus.finished, at: now());
      final app = await pumpApp(tester, fakes);
      app.navigation.open('/room/u5f9h2');
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Victory!'), findsOneWidget);
      expect(find.byType(RewardsCard), findsNothing);
      expect(tester.widget<Confetti>(find.byType(Confetti)).isOn, isFalse);
    });

    void tellPot(List<String> names, {required int each}) => fakes.room.tell(
      RoomUpdate.happened(
        RoomEvent(
          id: 9,
          kind: 'pot',
          round: 1,
          at: now(),
          data: {'pot': 2000, 'each': each, 'names': names},
        ),
      ),
    );

    testWidgets('the winner collects the pot, then the new level', (
      tester,
    ) async {
      await finish(tester, after: sampleProgress(coins: 2150, level: 2));
      tellPot(['Ali'], each: 2000);
      await tester.pump();
      expect(find.byType(CelebrationMoment), findsNothing);
      await tester.pump(const Duration(seconds: 2));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('You won the pot!'), findsOneWidget);
      expect(find.text('+2,000'), findsWidgets);
      expect(find.text('150'), findsOneWidget);
      await tester.tap(find.text('Collect'));
      await tester.pumpAndSettle();
      expect(find.text('You won the pot!'), findsNothing);
      expect(find.text("You're level 2"), findsOneWidget);
      await tester.tap(find.text('Great!'));
      await tester.pumpAndSettle();
      expect(find.byType(CelebrationMoment), findsNothing);
    });

    testWidgets('a shared pot says with whom', (tester) async {
      await finish(
        tester,
        players: [for (final p in _players) p.copyWith(score: 20)],
      );
      tellPot(['Ali', _players.last.name], each: 1000);
      await tester.pump(const Duration(seconds: 2));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Pot split!'), findsOneWidget);
      expect(find.text('Shared with ${_players.last.name}'), findsOneWidget);
    });

    testWidgets('a pot that went to someone else has no moment', (
      tester,
    ) async {
      await finish(tester);
      tellPot(['Sara'], each: 2000);
      await tester.pump(const Duration(seconds: 3));
      expect(find.byType(CelebrationMoment), findsNothing);
    });

    testWidgets('the pot goes to who won it', (tester) async {
      await finish(tester);
      tellPot(['Ali'], each: 2000);
      await tester.pump();
      expect(find.text('+2,000'), findsOneWidget);
      expect(find.text('You won the pot'), findsOneWidget);
    });
  });

  group('rewards', () {
    testWidgets('are the difference the game made', (tester) async {
      await finish(tester);
      expect(find.text('+50'), findsOneWidget);
      expect(find.text('20% to Lv 2'), findsOneWidget);
    });

    testWidgets('a new level gets its own moment', (tester) async {
      await finish(tester, after: sampleProgress(coins: 150, level: 2));
      expect(find.byType(CelebrationMoment), findsNothing);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.text("You're level 2"), findsOneWidget);
      await tester.tap(find.text('Great!'));
      await tester.pumpAndSettle();
      expect(find.byType(CelebrationMoment), findsNothing);
      expect(find.text('Victory!'), findsOneWidget);
    });

    testWidgets('are left out when the server cannot tell', (tester) async {
      await finish(tester, rewardsFail: true);
      expect(find.text('Victory!'), findsOneWidget);
      expect(find.byType(RewardsCard), findsNothing);
    });
  });

  group('a rematch', () {
    testWidgets('is asked for, and waits for everyone', (tester) async {
      await finish(tester);
      expect(
        find.text('Asks Sara to play again. It starts when they say yes.'),
        findsOneWidget,
      );
      await tester.tap(find.text('REMATCH'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(fakes.rooms.asked, contains('rematch'));
      expect(find.text('Waiting for Sara to say yes'), findsOneWidget);
    });

    testWidgets('of someone else can be accepted, and starts', (tester) async {
      await finish(tester);
      await ready(tester, ['sara']);
      expect(find.text('Sara wants a rematch!'), findsOneWidget);
      fakes.rooms.everyoneIsIn = true;
      await tester.tap(find.text('ACCEPT'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Rematch!'), findsOneWidget);
      await skipSteps(tester);
      expect(find.byType(RollButton), findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
    });

    testWidgets('can be turned down, with a second tap', (tester) async {
      await finish(tester);
      await ready(tester, ['sara']);
      await tester.tap(find.text('No thanks'));
      await tester.pump();
      expect(fakes.rooms.left, isEmpty);
      await tester.tap(find.text('Tap again to leave'));
      await tester.pumpAndSettle();
      expect(fakes.rooms.left, hasLength(1));
      expect(find.text('No rematch. You left the room'), findsOneWidget);
    });

    testWidgets('of three shows who is in', (tester) async {
      final three = [..._players, _omar];
      await finish(tester, players: three);
      await ready(tester, ['sara'], players: three);
      expect(find.byType(RematchFace), findsNWidgets(3));
      expect(find.bySemanticsLabel('Sara is in'), findsOneWidget);
      expect(find.bySemanticsLabel("Omar hasn't answered yet"), findsOneWidget);
    });

    testWidgets('needs someone: a host alone can invite', (tester) async {
      await finish(tester);
      await ready(tester, [], players: [_players.first]);
      expect(find.text('REMATCH'), findsNothing);
      await tester.tap(find.text('INVITE FRIENDS'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(fakes.rooms.asked, contains('reopen'));
    });
  });

  testWidgets('says when the room closes', (tester) async {
    await finish(tester);
    expect(find.textContaining('closes in 15 min'), findsOneWidget);
  });

  testWidgets('shows the games before this one, not this one', (tester) async {
    fakes.history.inRoom = [playedGame('g1')];
    await finish(tester);
    expect(find.text('Earlier games in this room'), findsNothing);
  });

  testWidgets('shares a picture with the link', (tester) async {
    await finish(tester);
    await scroll(tester);
    await tester.tap(find.text('Share'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Ali wins!'), findsOneWidget);
    await tester.runAsync(() async {
      await tester.tap(find.text('Share picture'));
      while (fakes.sharing.done.isEmpty) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
    });
    expect(
      fakes.sharing.done.single,
      'share Ali won "Friday night" on Game Night\n'
      'https://play.fawadiqbal.dev/game/game-1/',
    );
    final picture = await tester.runAsync(
      () => decodeImageFromList(fakes.sharing.picture!),
    );
    expect((picture!.width, picture.height), (1080, 1500));
    await tester.pump();
    await tester.tap(find.text('Copy link'));
    expect(
      fakes.sharing.done.last,
      'copy https://play.fawadiqbal.dev/game/game-1/',
    );
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('a kind word goes to everyone with one tap', (tester) async {
    await finish(tester);
    await scroll(tester);
    await tester.tap(find.text('Good game'));
    await tester.pump();
    expect(fakes.room.sent.last, isA<EmoteSignal>());
    await tester.pump(const Duration(seconds: 6));
  });
}
