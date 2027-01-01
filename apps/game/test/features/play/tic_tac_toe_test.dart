import 'dart:async';
import 'dart:math';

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

const _engine = TicTacToeEngine();

/// A game of Ali with X and Sara, after [cells] were marked in turn.
RoomSnapshot _game([List<int> cells = const []]) => _engine.write(
  cells.fold(
    _engine.start(const TicTacToeRules(), 2),
    (state, cell) => _engine.play(state, TicTacToeMove(cell)).state,
  ),
  RoomSnapshot(
    room: sampleRoom(
      name: 'Tic night',
      status: RoomStatus.playing,
      rules: const GameRules.ticTacToe(),
    ).copyWith(round: 1),
    players: const [aliInRoom, saraInRoom],
  ),
);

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
    fakes.rooms.current = room;
    look.wear(tester, fakes);
    final app = await pumpApp(tester, fakes, locale: locale);
    if (isMoving) {
      tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
    }
    app.navigation.open('/room/${room.room.code}');
    await wait(tester, 3000);
  }

  final board = find.byType(TicTacToeBoardView);
  TicTacToeBoardView view(WidgetTester tester) => tester.widget(board);

  /// What is drawn.
  String marks(WidgetTester tester) {
    final TicTacToeBoardView(:showing, :position) = view(tester);
    return (showing?.film.position ?? position).text;
  }

  String? line(WidgetTester tester) =>
      tester.widget<StatusPill>(find.byType(StatusPill)).text;
  String hint(WidgetTester tester) =>
      tester.widget<HintPill>(find.byType(HintPill)).title;

  Future<void> tap(WidgetTester tester, int cell) async {
    final box = tester.getRect(board);
    final side = box.width / 3;
    await tester.tapAt(
      box.topLeft + Offset((cell % 3 + .5) * side, (cell ~/ 3 + .5) * side),
    );
    await tester.pump();
    await tester.pump();
  }

  group('on every phone', () {
    for (final look in Look.values) {
      testWidgets('your first mark (${look.name})', (tester) async {
        await open(tester, _game(), look: look);
        expect(line(tester), 'Tap any square to start');
        await look.checkOwn('tic-tac-toe-start');
      });

      testWidgets('in the middle of it (${look.name})', (tester) async {
        await open(tester, _game([4, 0, 2]), look: look);
        expect(hint(tester), "Sara's turn");
        await look.checkOwn('tic-tac-toe-playing');
      });

      testWidgets('in Urdu (${look.name})', (tester) async {
        await open(
          tester,
          _game([4, 0]),
          look: look,
          locale: const Locale('ur'),
        );
        expect(hint(tester), 'اپنا X لگائیں');
        expect(tester.takeException(), isNull);
      });
    }
  });

  testWidgets('a mark is there at once, and shown only once', (tester) async {
    fakes.moves.wait = Completer();
    await open(tester, _game(), isMoving: true);
    await tap(tester, 4);
    // The referee hasn't answered yet.
    expect(marks(tester), '000010000');
    expect(hint(tester), "Sara's turn");
    expect(view(tester).onTap, isNull);
    await wait(tester, 400);
    final film = view(tester).showing!.film;
    fakes.moves.wait!.complete();
    await wait(tester, 100);
    expect(view(tester).showing?.film, same(film));
    await wait(tester, 1000);
    expect(marks(tester), '000010000');
    expect(fakes.moves.seen, hasLength(1));
  });

  testWidgets('a square that is taken says so', (tester) async {
    await open(tester, _game([4, 0]));
    await tap(tester, 0);
    expect(line(tester), 'That square is taken. Tap an empty one');
    expect(fakes.moves.seen, isEmpty);
    await tap(tester, 2);
    await wait(tester, 800);
    expect(marks(tester), '201010000');
  });

  testWidgets('a mark that was refused goes back', (tester) async {
    await open(tester, _game());
    fakes.moves.failure = const NetworkFailure();
    await tap(tester, 4);
    await wait(tester, 500);
    expect(marks(tester), '000000000');
    expect(hint(tester), 'Place your X');
    fakes.moves.failure = null;
    await tap(tester, 4);
    await wait(tester, 800);
    expect(marks(tester), '000010000');
  });

  testWidgets('three in a row win', (tester) async {
    await open(tester, _game([4, 0, 2, 1]), isMoving: true);
    await tap(tester, 6);
    await wait(tester, 1300);
    expect(line(tester), 'You win! · Three in a row');
    await wait(tester, 4000);
    expect(find.text('Victory!'), findsOne);
    expect(find.text('Three in a row.'), findsOne);
  });

  testWidgets('their three in a row are seen before the result', (
    tester,
  ) async {
    await open(tester, _game([0, 4, 8, 2, 1]), isMoving: true);
    await fakes.moves.theirMark(6);
    await wait(tester, 1300);
    expect(line(tester), 'Sara wins! · Three in a row');
    await wait(tester, 4000);
    expect(find.text('Defeat'), findsOne);
  });

  testWidgets('a full board is a draw', (tester) async {
    await open(tester, _game([0, 4, 8, 1, 7, 6, 2, 5]), isMoving: true);
    await tap(tester, 3);
    await wait(tester, 900);
    expect(line(tester), 'A draw · The board is full');
    await wait(tester, 4000);
    expect(find.text('The board is full.'), findsOne);
    expect(find.text('Victory!'), findsNothing);
    expect(find.text('Defeat'), findsNothing);
  });

  testWidgets('a draw for coins gives the entry back, without a cheer', (
    tester,
  ) async {
    final room = _game([0, 4, 8, 1, 7, 6, 2, 5]);
    await open(
      tester,
      room.copyWith(room: room.room.copyWith(stake: 100, pot: 200)),
      isMoving: true,
    );
    await tap(tester, 3);
    await wait(tester, 1000);
    fakes.room.tell(
      RoomUpdate.happened(
        RoomEvent(
          id: 900,
          kind: 'pot',
          round: 1,
          at: DateTime(2026, 12, 22),
          data: const {
            'pot': 200,
            'each': 100,
            'names': ['Ali', 'Sara'],
          },
        ),
      ),
    );
    await wait(tester, 6000);
    expect(find.text('Your entry is back'), findsOne);
    expect(find.byType(CelebrationMoment), findsNothing);
  });

  testWidgets('says when the clock marked for you', (tester) async {
    await open(tester, _game());
    await fakes.moves.theirMark(5, isAuto: true);
    await wait(tester, 1000);
    expect(line(tester), 'Your time ran out, so a move was made for you');
  });

  testWidgets('a screen reader can play it', (tester) async {
    final handle = tester.ensureSemantics();
    await open(tester, _game([4, 0]));
    expect(find.bySemanticsLabel('Centre, X'), findsOne);
    expect(find.bySemanticsLabel('Top left, O'), findsOne);
    tester.semantics.tap(find.semantics.byLabel('Top right, empty'));
    await wait(tester, 800);
    expect(find.bySemanticsLabel('Top right, X'), findsOne);
    handle.dispose();
  });

  testWidgets('against the computer, which answers by itself', (tester) async {
    Look.small.wear(tester, fakes);
    final app = await pumpApp(tester, fakes, chance: Random(1));
    await app.open('/cpu/tic_tac_toe');
    // Nothing to set up but the computer.
    expect(find.text('Customize'), findsNothing);
    expect(find.text('Hard'), findsOne);
    await tester.tap(find.byType(DockButton).last);
    await wait(tester, 3000);
    await tap(tester, 4);
    await wait(tester, 3000);
    expect(marks(tester).replaceAll('0', ''), hasLength(2));
    expect(hint(tester), 'Place your X');
    expect(tester.takeException(), isNull);
  });
}
