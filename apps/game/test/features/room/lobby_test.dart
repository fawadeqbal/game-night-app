import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:game_night/features/history/saved_game_row.dart';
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
const _omar = RoomPlayer(userId: 'omar', name: 'Omar', seat: 2);
const _two = [aliInRoom, saraInRoom];

void main() {
  setUpAll(loadFonts);

  late FakeServices fakes;
  setUp(() => fakes = FakeServices(account: ali));

  Future<TestApp> open(
    WidgetTester tester,
    RoomSnapshot? room, {
    Look look = Look.base,
    Locale locale = const Locale('en'),
  }) async {
    fakes.progress.kept.value = sampleProgress(coins: 12480);
    fakes.rooms.current = room;
    look.wear(tester, fakes);
    final app = await pumpApp(tester, fakes, locale: locale);
    await app.open('/room/mkem2k');
    return app;
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    // Clear of the bar at the top and the button at the bottom.
    await Scrollable.ensureVisible(tester.element(finder), alignment: .5);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) =>
      tap(tester, find.text(text).last);

  Future<void> readToast(WidgetTester tester) =>
      tester.pump(const Duration(seconds: 20));

  group('on every phone', () {
    for (final look in Look.values) {
      testWidgets('alone (${look.name})', (tester) async {
        await open(tester, sampleLobby(), look: look);
        await look.check(tester, 'room/lobby-alone', within: .16);
      });

      testWidgets('two, as host (${look.name})', (tester) async {
        await open(tester, sampleLobby(players: _two), look: look);
        await look.check(tester, 'room/lobby-two-host', within: .16);
      });

      testWidgets('two, as guest (${look.name})', (tester) async {
        fakes = FakeServices(account: _sara);
        await open(tester, sampleLobby(players: _two), look: look);
        await look.check(tester, 'room/lobby-two-guest', within: .16);
      });

      testWidgets('teams (${look.name})', (tester) async {
        await open(
          tester,
          sampleLobby(
            rules: const GameRules.carrom(players: 4),
            players: const [..._two, _omar],
          ),
          look: look,
          locale: const Locale('ur'),
        );
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('a game with cards', () {
    testWidgets('with coins is by invitation', (tester) async {
      fakes.config.kept.value = withCards;
      final lobby = sampleLobby(
        rules: const GameRules.rung(),
        players: cardPlayers(4),
        stake: 100,
      );
      // The server closes its door when the coins are set.
      await open(
        tester,
        lobby.copyWith(room: lobby.room.copyWith(isPublic: false)),
      );
      expect(
        find.textContaining('card tables are by invitation only'),
        findsOne,
      );
      expect(find.text('Public'), findsNothing);
    });

    testWidgets('without them anyone may walk in', (tester) async {
      fakes.config.kept.value = withCards;
      await open(
        tester,
        sampleLobby(rules: const GameRules.bluff(), players: cardPlayers(2)),
      );
      expect(find.text('Public'), findsOne);
      expect(find.text('Bluff needs 3 players or more'), findsOne);
    });
  });

  group('inviting', () {
    const link = 'https://play.fawadiqbal.dev/join/MKEM2K/';
    const text =
        'Join my Double six dice room "Friday night" on Game Night: $link';

    testWidgets('by code, link, share and WhatsApp', (tester) async {
      await open(tester, sampleLobby());
      await tapText(tester, 'MKEM2K');
      expect(find.text('Code copied'), findsOneWidget);
      await tapText(tester, 'Copy');
      await tapText(tester, 'Share');
      await tapText(tester, 'WhatsApp');
      expect(fakes.sharing.done, [
        'copy MKEM2K',
        'copy $link',
        'share $text',
        'whatsapp $text',
      ]);
      await readToast(tester);
    });

    testWidgets('from an empty seat', (tester) async {
      await open(tester, sampleLobby());
      await tap(tester, find.byType(InviteDot));
      expect(fakes.sharing.done, ['whatsapp $text']);
    });

    testWidgets('a partner, or someone for the other team', (tester) async {
      await open(
        tester,
        sampleLobby(
          rules: const GameRules.carrom(players: 4),
          players: const [..._two],
        ),
      );
      await tap(tester, find.byType(InviteDot).first);
      await tap(tester, find.byType(InviteDot).last);
      expect(fakes.sharing.done, [
        'whatsapp Be my partner in Carrom! Join my room "Friday night" on '
            'Game Night: $link?place=2',
        'whatsapp Join my Carrom room "Friday night" on Game Night: $link',
      ]);
    });

    testWidgets('says when WhatsApp is not there', (tester) async {
      fakes.sharing.hasWhatsApp = false;
      await open(tester, sampleLobby());
      await tapText(tester, 'WhatsApp');
      expect(find.textContaining("Couldn't open WhatsApp"), findsOneWidget);
      await readToast(tester);
    });

    testWidgets('friends, those online first', (tester) async {
      Person friend(String id, String name) =>
          Person(userId: id, name: name, relation: Relation.friend);
      fakes.friends.people.value = [
        friend('sara', 'Sara'),
        friend('zed', 'Zed'),
        friend('bilal', 'Bilal'),
      ];
      fakes.online.everyone.value = const Online({
        'zed': Doing(DoingWhat.menu),
      });
      await open(tester, sampleLobby(players: _two));
      await tapText(tester, 'Invite friends');
      expect(
        tester.getTopLeft(find.text('Zed')).dy,
        lessThan(tester.getTopLeft(find.text('Bilal')).dy),
      );
      expect(find.text('Joined'), findsOneWidget);

      await tapText(tester, 'Invite');
      expect(fakes.friends.asked, ['bilal to MKEM2K']);
      expect(find.text('Invited ✓'), findsOneWidget);

      // One that fails can be tried again.
      fakes.friends.failure = const RuleFailure('rule', 'They are busy');
      await tapText(tester, 'Invite');
      expect(find.text('Invited ✓'), findsOneWidget);
      expect(find.text('They are busy'), findsOneWidget);
      await readToast(tester);
    });
  });

  group('the host', () {
    testWidgets('changes the room, and everyone sees it', (tester) async {
      await open(tester, sampleLobby(players: _two));
      await tapText(tester, 'Invite only');
      await tapText(tester, 'Customize');
      await tapText(tester, '1 die');
      await tapText(tester, 'Save rules');
      expect(find.textContaining('1 die · 5 rolls each'), findsOneWidget);
      await tapText(tester, 'Free table');
      await tester.drag(find.byType(SwipePager), const Offset(-300, 0));
      await tester.pumpAndSettle();
      await tapText(tester, 'USE THIS TABLE');
      expect(find.textContaining('takes the pot of 200'), findsOneWidget);
      expect(fakes.rooms.asked, ['public false', 'rules', 'stake 100']);
      await readToast(tester);
    });

    testWidgets('sees a change at once, and back when it fails', (
      tester,
    ) async {
      await open(tester, sampleLobby());
      fakes.rooms
        ..wait = Completer()
        ..choiceFailure = const RuleFailure('rule', 'Not now');
      SplitChoice<bool> choice() =>
          tester.widget(find.byType(SplitChoice<bool>));
      await tapText(tester, 'Invite only');
      expect(choice().value, isFalse);
      fakes.rooms.wait!.complete();
      await tester.pumpAndSettle();
      expect(choice().value, isTrue);
      expect(find.text('Not now'), findsOneWidget);
      await readToast(tester);
    });

    testWidgets('takes a player out', (tester) async {
      await open(tester, sampleLobby(players: _two));
      final remove = find.bySemanticsLabel('Remove Sara');
      await tap(tester, remove);
      await tapText(tester, 'Keep them');
      expect(fakes.rooms.asked, isEmpty);
      await tap(tester, remove);
      await tapText(tester, 'Remove');
      expect(fakes.rooms.asked, ['kick sara']);
      expect(find.text('Sara'), findsNothing);
    });

    testWidgets('plays with bots, without coins', (tester) async {
      fakes.rooms.allBots = const RoomBots(
        ids: {'bot'},
        games: {GameKind.doubleSix},
        mostPerRoom: 1,
      );
      await open(tester, sampleLobby());
      await tapText(tester, 'Add a bot');
      expect(find.text('Bot Ali'), findsOneWidget);
      expect(find.text('Add a bot'), findsNothing);
      expect(find.text('Table'), findsNothing);
      await tap(tester, find.bySemanticsLabel('Remove Bot Ali'));
      expect(fakes.rooms.asked, ['add bot', 'remove bot']);
      expect(find.text('Bot Ali'), findsNothing);
      await readToast(tester);
    });

    testWidgets('puts partners together', (tester) async {
      await open(
        tester,
        sampleLobby(
          rules: const GameRules.carrom(players: 4),
          players: const [..._two, _omar],
        ),
      );
      expect(find.text('3 of 4'), findsOneWidget);
      expect(find.text('Doubles needs 4 players'), findsOneWidget);
      await tapText(tester, 'Omar');
      expect(find.text('Now tap where they should sit.'), findsOneWidget);
      await tapText(tester, 'Sara');
      expect(fakes.rooms.asked, ['seat 1 omar']);
      await tapText(tester, 'Shuffle');
      expect(fakes.rooms.asked.last, 'shuffle');
    });

    testWidgets('starts', (tester) async {
      await open(tester, sampleLobby(players: _two));
      await tester.tap(find.text('Start game with 2 players'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(fakes.rooms.asked, ['start']);
      expect(find.text('Get ready!'), findsOneWidget);
      expect(find.text('Friendly game'), findsOneWidget);
      // It goes on by itself.
      await tester.pump(const Duration(seconds: 2));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(StepPage), findsNothing);
      expect(find.byType(GoldPill), findsNothing);
    });

    testWidgets('hears why the game did not start', (tester) async {
      await open(tester, sampleLobby(players: _two));
      fakes.rooms.choiceFailure = const RuleFailure(
        'rule',
        'Sara has no coins',
      );
      await tapText(tester, 'Start game with 2 players');
      expect(find.text('Sara has no coins'), findsOneWidget);
      expect(find.text('Start game with 2 players'), findsOneWidget);
      await readToast(tester);
    });

    testWidgets('closes the room with a second tap', (tester) async {
      final app = await open(tester, sampleLobby(players: _two));
      await tapText(tester, 'Close room');
      expect(fakes.rooms.asked, isEmpty);
      await tapText(tester, 'Tap again to close for everyone');
      expect(fakes.rooms.asked, ['close']);
      expect(fakes.room.sent, [const RoomSignal.closed()]);
      expect(app.path, ['/']);
      expect(fakes.room.isOpen, isFalse);
      await readToast(tester);
    });
  });

  group('a guest of the room', () {
    setUp(() => fakes = FakeServices(account: _sara));

    testWidgets('waits, and can only leave', (tester) async {
      final app = await open(tester, sampleLobby(players: _two));
      expect(find.text('Waiting for Ali to start'), findsOneWidget);
      expect(find.text('Customize'), findsNothing);
      expect(find.byType(RemoveButton), findsNothing);
      expect(fakes.isAwake, isTrue);
      expect(fakes.online.doing?.what, DoingWhat.lobby);
      await tapText(tester, 'Leave room');
      await tapText(tester, 'Tap again to leave');
      expect(fakes.rooms.left, ['room-MKEM2K']);
      expect(app.path, ['/']);
      expect(fakes.online.doing?.what, DoingWhat.menu);
      await readToast(tester);
    });

    testWidgets('hears who comes and who is host', (tester) async {
      await open(tester, sampleLobby(players: _two));
      await fakes.room.change(sampleLobby(players: const [..._two, _omar]));
      await tester.pumpAndSettle();
      expect(find.text('Omar joined'), findsOneWidget);
      fakes.room.tell(
        RoomUpdate.happened(
          RoomEvent(
            id: 9,
            kind: 'host',
            round: 0,
            at: DateTime(2026),
            userId: 'sara',
            data: const {'name': 'Sara'},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text("You're the host now"), findsOneWidget);
      await readToast(tester);
    });

    testWidgets('is told when the room closes', (tester) async {
      final app = await open(tester, sampleLobby(players: _two));
      await fakes.room.change(null);
      await tester.pumpAndSettle();
      expect(find.text('Room closed'), findsOneWidget);
      await tapText(tester, 'Go home');
      expect(app.path, ['/']);
    });

    testWidgets('is told when the host removes them', (tester) async {
      await open(tester, sampleLobby(players: _two));
      fakes.room.tell(
        RoomUpdate.happened(
          RoomEvent(
            id: 9,
            kind: 'kick',
            round: 0,
            at: DateTime(2026),
            userId: 'sara',
          ),
        ),
      );
      await fakes.room.change(null);
      await tester.pumpAndSettle();
      expect(find.textContaining('The host removed you'), findsOneWidget);
    });
  });

  testWidgets('a room they are not in asks to join first', (tester) async {
    fakes.rooms.found = const RoomPreview(
      code: 'MKEM2K',
      name: 'Friday night',
      game: GameKind.doubleSix,
      rules: GameRules.doubleSix(),
      status: RoomStatus.lobby,
      players: 1,
      maxPlayers: 8,
      joined: false,
    );
    final app = await open(tester, null);
    expect(app.path, ['/', '/join/MKEM2K']);
  });

  testWidgets('a room that can not be read is tried again', (tester) async {
    fakes.rooms.failure = const NetworkFailure('');
    await open(tester, sampleLobby());
    expect(find.text("Couldn't open the room"), findsOneWidget);
    fakes.rooms.failure = null;
    await tapText(tester, 'Try again');
    expect(find.text('Friday night'), findsOneWidget);
  });

  testWidgets('shows what was played here before', (tester) async {
    fakes.history.inRoom = [playedGame('g2').copyWith(round: 2)];
    final room = sampleRoom(code: 'MKEM2K', name: 'Friday night');
    await open(tester, RoomSnapshot(room: room, players: _two));
    expect(find.text('Earlier games in this room'), findsNothing);

    await fakes.room.change(
      RoomSnapshot(room: room.copyWith(round: 2), players: _two),
    );
    await tester.pumpAndSettle();
    expect(find.text('Earlier games in this room'), findsOneWidget);
    await tap(tester, find.byType(SavedGameRow));
    expect(find.text('Scorecard'), findsOneWidget);
  });
}
