import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/gn_game_render.dart';
import 'package:gn_testing/gn_testing.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_services.dart';
import '../../support/looks.dart';
import '../../support/pump_app.dart';
import '../../support/samples.dart';

const _engine = KatEngine();
const _sara = Account(id: 'sara', isGuest: false, chosenName: 'Sara');

/// Six pieces placed, light and dark in turn.
const _opening = [
  KatMove(0),
  KatMove(9),
  KatMove(1),
  KatMove(17),
  KatMove(12),
  KatMove(4),
];

/// Kat night with Ali as Light, after [moves].
RoomSnapshot _game({
  List<KatMove> moves = const [],
  KatRules rules = const KatRules(),
  KatPosition? position,
  Map<String, Object?> also = const {},
}) {
  var state = _engine.start(rules, 2);
  if (position != null) {
    state = KatState(
      rules: rules,
      position: position,
      lightSeat: 0,
      seats: state.seats,
    );
  }
  for (final move in moves) {
    state = _engine.play(state, move).state;
  }
  final room = _engine.write(
    state,
    RoomSnapshot(
      room: sampleRoom(
        code: 'Y2ZHML',
        name: 'Kat night',
        status: RoomStatus.playing,
        rules: rules,
      ).copyWith(round: 1),
      players: const [aliInRoom, saraInRoom],
    ),
  );
  return room.copyWith(
    room: room.room.copyWith(state: {...room.room.state, ...also}),
  );
}

int _bits(List<int> points) =>
    points.fold(0, (bits, point) => bits | 1 << point);

/// All placed, with these on the board and Ali to move.
KatPosition _placed(List<int> light, List<int> dark) =>
    KatPosition(pieces: (_bits(light), _bits(dark)), hands: (0, 0), made: 18);

void main() {
  setUpAll(loadFonts);

  late FakeServices fakes;
  setUp(() => fakes = FakeServices(account: ali));

  Future<void> wait(WidgetTester tester, int milliseconds) async {
    for (var at = 0; at < milliseconds; at += 100) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> open(
    WidgetTester tester,
    RoomSnapshot room, {
    Look look = Look.base,
    Locale locale = const Locale('en'),
    bool isMoving = false,
  }) async {
    fakes.progress.kept.value = sampleProgress(coins: 12480, gems: 36);
    fakes.rooms.current = room;
    look.wear(tester, fakes);
    final app = await pumpApp(tester, fakes, locale: locale);
    if (isMoving) {
      tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
    }
    app.navigation.open('/room/y2zhml');
    await tester.pump(const Duration(milliseconds: 100));
    // With the banner of the first turn.
    await wait(tester, 3000);
  }

  final board = find.byType(KatBoardView);
  KatBoardView view(WidgetTester tester) => tester.widget(board);

  /// What is drawn, light and dark.
  (List<int>, List<int>) pieces(WidgetTester tester) {
    final KatBoardView(:showing, :pieces) = view(tester);
    final (light, dark) = switch (showing) {
      null => pieces,
      (:final film, :final time) => () {
        final frame = film.at(film.total * time.value);
        return (frame.light, frame.dark);
      }(),
    };
    return (pointsIn(light).toList(), pointsIn(dark).toList());
  }

  String? line(WidgetTester tester) =>
      tester.widget<StatusPill>(find.byType(StatusPill)).text;
  String hint(WidgetTester tester) =>
      tester.widget<HintPill>(find.byType(HintPill)).title;

  Future<void> tap(WidgetTester tester, int point) async {
    final box = tester.getRect(board);
    final (x, y) = view(tester).board.points[point];
    await tester.tapAt(box.topLeft + Offset(x, y) * (box.width / 1000));
    await tester.pump();
    await tester.pump();
  }

  group('on every phone', () {
    for (final look in Look.values) {
      testWidgets('your first piece (${look.name})', (tester) async {
        await open(tester, _game(), look: look);
        await look.check(tester, 'kat/board-empty-your-turn', within: .08);
      });

      testWidgets('placing pieces (${look.name})', (tester) async {
        await open(tester, _game(moves: _opening), look: look);
        await look.check(tester, 'kat/board-placing', within: .08);
      });

      testWidgets('their turn (${look.name})', (tester) async {
        fakes = FakeServices(account: _sara);
        await open(tester, _game(), look: look);
        await look.check(tester, 'kat/board-their-turn', within: .08);
      });

      testWidgets('a kat in Urdu (${look.name})', (tester) async {
        await open(
          tester,
          _game(moves: _opening),
          look: look,
          locale: const Locale('ur'),
        );
        await tap(tester, 2);
        await wait(tester, 2000);
        expect(find.text('گوٹی لیں'), findsWidgets);
        expect(tester.takeException(), isNull);
      });
    }
  });

  testWidgets('a piece is there at once, and shown only once', (tester) async {
    fakes.moves.wait = Completer();
    await open(tester, _game(), isMoving: true);
    expect(line(tester), 'Place your first piece anywhere');
    await tap(tester, 4);
    // The referee hasn't answered yet.
    expect(hint(tester), "Sara's turn");
    await wait(tester, 500);
    expect(pieces(tester).$1, [4]);
    final film = view(tester).showing!.film;
    fakes.moves.wait!.complete();
    await wait(tester, 200);
    expect(view(tester).showing?.film, same(film));
    await wait(tester, 1000);
    expect(pieces(tester).$1, [4]);
    expect(find.text('9 left'), findsNWidgets(2));
    expect(view(tester).onTap, isNull);
  });

  testWidgets('three in a row takes a piece', (tester) async {
    await open(tester, _game(moves: _opening), isMoving: true);
    await tap(tester, 2);
    await wait(tester, 500);
    expect(find.text('Kat!'), findsOneWidget);
    expect(line(tester), 'Kat! Tap a glowing piece to take it');
    expect(pointsIn(view(tester).marks.takeable), [4, 9, 17]);
    expect(fakes.moves.seen, isEmpty);

    await tap(tester, 12);
    expect(line(tester), 'Tap one of the glowing pieces');

    // The piece itself takes it back.
    await tap(tester, 2);
    expect(pieces(tester).$1, [0, 1, 12]);
    expect(hint(tester), 'Place a piece');

    await tap(tester, 2);
    await wait(tester, 500);
    await tap(tester, 9);
    expect(fakes.moves.seen, hasLength(1));
    await wait(tester, 2500);
    expect(pieces(tester).$1, [0, 1, 2, 12]);
    expect(pieces(tester).$2, [4, 17]);
    expect(find.text('8 left'), findsOneWidget);
  });

  testWidgets('moves along the lines', (tester) async {
    await open(
      tester,
      _game(position: _placed([0, 1, 7, 12], [9, 17, 20, 22])),
    );
    expect(hint(tester), 'Move a piece');
    expect(find.text('On the board'), findsOneWidget);
    await tap(tester, 2);
    expect(line(tester), 'Tap one of your own pieces first');
    await tap(tester, 0);
    expect(line(tester), "That piece can't move. Try another");
    await tap(tester, 1);
    expect(hint(tester), 'Pick a point');
    expect(pointsIn(view(tester).marks.open), [2]);
    await tap(tester, 6);
    expect(line(tester), 'Move along a line to the next point');
    await tap(tester, 2);
    expect(fakes.moves.seen, hasLength(1));
    await wait(tester, 600);
    expect(pieces(tester).$1, [0, 2, 7, 12]);
  });

  testWidgets('shows what the other player took', (tester) async {
    fakes = FakeServices(account: _sara);
    await open(tester, _game(moves: _opening), isMoving: true);
    await fakes.moves.theirKat(const KatMove(2, takes: [17]));
    await tester.pump();
    await wait(tester, 600);
    expect(find.text('Kat!'), findsOneWidget);
    expect(find.text('Ali took a piece'), findsWidgets);
    // It is still there until the row has been seen.
    expect(pieces(tester).$2, contains(17));
    await wait(tester, 2000);
    expect(pieces(tester).$2, [4, 9]);
    expect(find.text('Your turn'), findsOneWidget);
    await wait(tester, 2000);
  });

  testWidgets('a move that was refused goes back', (tester) async {
    await open(tester, _game());
    fakes.moves.failure = const NetworkFailure();
    await tap(tester, 4);
    await wait(tester, 500);
    expect(pieces(tester).$1, isEmpty);
    expect(hint(tester), 'Place a piece');
    fakes.moves
      ..failure = null
      ..katMoves.clear();
    await tap(tester, 4);
    await wait(tester, 1000);
    expect(pieces(tester).$1, [4]);
  });

  testWidgets('says when the clock moved for you', (tester) async {
    await open(tester, _game());
    await fakes.moves.theirKat(const KatMove(5), isAuto: true);
    await tester.pump();
    await wait(tester, 1000);
    expect(line(tester), 'Your time ran out, so a move was made for you');
  });

  group('ends early', () {
    final flag = find.byWidgetPredicate(
      (widget) => widget is GameBarButton && widget.label == 'End the game',
    );

    testWidgets('by giving up, after a second tap', (tester) async {
      await open(tester, _game());
      await tester.tap(flag);
      await wait(tester, 600);
      expect(find.text('You can offer a draw after 10 moves.'), findsOneWidget);
      await tester.tap(find.text('Resign'));
      await wait(tester, 300);
      expect(fakes.moves.asked, isEmpty);
      await tester.tap(find.text('Tap again to resign'));
      await wait(tester, 600);
      expect(fakes.moves.asked, ['resign']);
    });

    testWidgets('by asking for a draw', (tester) async {
      await open(
        tester,
        _game(position: _placed([0, 1, 7, 12], [9, 17, 20, 22])),
      );
      await tester.tap(flag);
      await wait(tester, 600);
      await tester.tap(find.text('Offer a draw'));
      await wait(tester, 600);
      expect(fakes.moves.asked, ['offer']);
    });

    testWidgets('by answering one', (tester) async {
      await open(tester, _game(moves: _opening, also: {'draw': 1}));
      expect(find.text('Sara offers a draw'), findsOneWidget);
      await tester.tap(find.text('Accept'));
      await wait(tester, 300);
      expect(fakes.moves.asked, ['accept']);
    });

    testWidgets('and hears it when the answer is no', (tester) async {
      await open(tester, _game(moves: _opening, also: {'draw': 0}));
      fakes.rooms.current = _game(moves: _opening);
      await fakes.room.refresh();
      await wait(tester, 600);
      expect(find.text('Sara said no to a draw. Play on!'), findsOneWidget);
      await wait(tester, 5000);
    });
  });

  testWidgets('a screen reader can play it', (tester) async {
    final handle = tester.ensureSemantics();
    await open(tester, _game(moves: _opening));
    expect(find.bySemanticsLabel('a7, Light'), findsOneWidget);
    expect(find.bySemanticsLabel('d6, Dark'), findsOneWidget);
    tester.semantics.tap(find.semantics.byLabel('a1, empty'));
    await wait(tester, 1000);
    expect(find.bySemanticsLabel('a1, Light'), findsOneWidget);
    handle.dispose();
  });
}
