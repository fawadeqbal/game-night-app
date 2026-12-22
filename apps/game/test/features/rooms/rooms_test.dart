import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_testing/gn_testing.dart';

import '../../support/fake_services.dart';
import '../../support/looks.dart';
import '../../support/pump_app.dart';
import '../../support/room_samples.dart';
import '../../support/samples.dart';

void main() {
  setUpAll(loadFonts);

  late FakeServices fakes;

  setUp(() {
    fakes = FakeServices(account: ali);
    fakes.progress.kept.value = sampleProgress(coins: 1200, gems: 5, level: 7);
    fakes.online.everyone.value = const Online({
      'ali': Doing(DoingWhat.menu),
      'sara': Doing(DoingWhat.menu),
      'hina': Doing(DoingWhat.menu),
    });
  });

  Future<TestApp> start(
    WidgetTester tester,
    String at, {
    Look look = Look.base,
  }) async {
    look.wear(tester, fakes);
    final app = await pumpApp(tester, fakes);
    await app.open(at);
    await tester.pumpAndSettle();
    return app;
  }

  group('open rooms', () {
    for (final look in Look.values) {
      testWidgets('none, in ${look.name}', (tester) async {
        await start(tester, '/open', look: look);
        await look.check(tester, 'competitive/open-rooms', within: .1);
      });
    }

    testWidgets('opened again shows at once what it had', (tester) async {
      fakes.rooms.openOnes = [openRoom('AAA222')];
      final app = await start(tester, '/open');
      await app.back();
      final wait = fakes.rooms.wait = Completer();
      fakes.rooms.openOnes = [];
      await app.open('/open');
      expect(find.text("Sara's table"), findsOne);
      wait.complete();
      await tester.pumpAndSettle();
      expect(find.text("Sara's table"), findsNothing);
    });

    testWidgets('a tab shows the rooms of its game', (tester) async {
      fakes.rooms.openOnes = [
        openRoom('AAA222'),
        openRoom('BBB333', rules: const GameRules.kat(), name: 'Kat with Hina'),
      ];
      await start(tester, '/open');
      expect(find.text("Sara's table"), findsOne);
      expect(find.text('Kat with Hina'), findsOne);

      await tester.ensureVisible(find.text('Kat'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kat'));
      // Before the server has answered.
      await tester.pump();
      expect(find.text('Kat with Hina'), findsOne);
      expect(find.text("Sara's table"), findsNothing);
      await tester.pumpAndSettle();
      expect(find.text('Kat with Hina'), findsOne);
    });

    testWidgets('joins a room at once', (tester) async {
      fakes.rooms.openOnes = [openRoom('AAA222')];
      final app = await start(tester, '/open');
      await tester.tap(find.text('Join'));
      await tester.pumpAndSettle();
      expect(fakes.rooms.asked, contains('join AAA222'));
      expect(app.path.last, '/room/AAA222');
    });

    testWidgets('a full room says so and leaves the list', (tester) async {
      fakes.rooms
        ..openOnes = [openRoom('AAA222')]
        ..choiceFailure = const RuleFailure('room_full');
      final app = await start(tester, '/open');
      fakes.rooms.openOnes = const [];
      await tester.tap(find.text('Join'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text("Sara's table"), findsNothing);
      expect(app.path.last, startsWith('/open'));
    });

    testWidgets('a room for more coins than there are', (tester) async {
      fakes.rooms.openOnes = [openRoom('AAA222', stake: 5000)];
      await start(tester, '/open');
      await tester.tap(find.text('Join'));
      await tester.pump();
      expect(fakes.rooms.asked, isNot(contains('join AAA222')));
      expect(find.textContaining('You need'), findsOne);
      await tester.pumpAndSettle();
    });

    testWidgets('a room already joined opens', (tester) async {
      fakes.rooms.openOnes = [openRoom('AAA222', joined: true)];
      final app = await start(tester, '/open');
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(app.path.last, '/room/AAA222');
      expect(fakes.rooms.asked, isNot(contains('join AAA222')));
    });

    testWidgets('a new room is of the game on show', (tester) async {
      final app = await start(tester, '/open/snakes');
      await tester.tap(find.text('New room'));
      await tester.pumpAndSettle();
      expect(app.path.last, '/new/snakes');
    });
  });

  group('own rooms', () {
    for (final look in Look.values) {
      testWidgets('one, in ${look.name}', (tester) async {
        fakes.rooms.own = [ownRoom('Y5FF5L', status: RoomStatus.finished)];
        await start(tester, '/rooms', look: look);
        await look.check(tester, 'competitive/rooms', within: .1);
      });
    }

    testWidgets('none yet leads to a new one', (tester) async {
      final app = await start(tester, '/rooms');
      await tester.tap(find.text('New room').last);
      await tester.pumpAndSettle();
      expect(app.path.last, '/play');
    });

    testWidgets('a deleted room is gone before the server knows', (
      tester,
    ) async {
      fakes.rooms.own = [ownRoom('AAA222'), ownRoom('BBB333', name: 'Kat')];
      await start(tester, '/rooms');
      await tester.longPress(find.text('Friday night'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      fakes.rooms.wait = Completer();
      await tester.tap(find.text('Delete room'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Friday night'), findsNothing);
      expect(find.text('Kat'), findsOne);

      fakes.rooms
        ..own = [ownRoom('BBB333', name: 'Kat')]
        ..wait!.complete();
      await tester.pumpAndSettle();
      expect(fakes.rooms.asked, contains('close'));
      expect(find.text('Friday night'), findsNothing);
    });

    testWidgets('a room that could not be left comes back', (tester) async {
      fakes.rooms.own = [ownRoom('AAA222', hostId: 'sara')];
      await start(tester, '/rooms');
      await tester.longPress(find.text('Friday night'));
      await tester.pumpAndSettle();
      expect(find.text('Delete'), findsNothing);
      await tester.tap(find.text('Leave'));
      await tester.pumpAndSettle();
      fakes.rooms.failure = const NetworkFailure('gone');
      await tester.tap(find.text('Leave room'));
      await tester.pumpAndSettle();
      expect(fakes.rooms.left, ['room-AAA222']);
      expect(find.text('Friday night'), findsOne);
    });

    testWidgets('a swipe the whole way invites', (tester) async {
      fakes.rooms.own = [ownRoom('AAA222')];
      await start(tester, '/rooms');
      await tester.drag(find.byType(RoomRow), const Offset(320, 0));
      await tester.pumpAndSettle();
      expect(fakes.sharing.done.single, contains('AAA222'));
    });

    testWidgets("a tournament's room has nothing to swipe", (tester) async {
      fakes.rooms.own = [
        ownRoom('AAA222', matchId: 'm1', status: RoomStatus.finished),
      ];
      await start(tester, '/rooms');
      expect(find.byType(SwipeActions), findsNothing);
      expect(find.textContaining('Closes in 60 min'), findsOne);
    });
  });
}
