import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/gn_game_render.dart';
import 'package:gn_testing/gn_testing.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fake_services.dart';
import '../support/looks.dart';
import '../support/pump_app.dart';
import '../support/samples.dart';


const _sara = Account(id: 'sara', isGuest: false, chosenName: 'Sara');
const _players = [
  aliInRoom,
  saraInRoom,
  RoomPlayer(userId: 'omar', name: 'Omar', seat: 2),
  RoomPlayer(userId: 'zoya', name: 'Zoya', seat: 3),
];

RoomSnapshot _game<S extends GameState, M>(
  GameEngine<S, M> engine,
  GameRules rules, {
  int players = 2,
  List<M> moves = const [],
}) {
  var state = engine.start(rules, players);
  for (final move in moves) {
    state = engine.play(state, move).state;
  }
  return engine.write(
    state,
    RoomSnapshot(
      room: sampleRoom(
        code: 'MKEM2K',
        name: 'Friday night',
        status: RoomStatus.playing,
        rules: rules,
      ).copyWith(round: 1),
      players: [..._players.take(players)],
    ),
  );
}

RoomSnapshot _snakes(List<int> squares, {int turn = 0}) => RoomSnapshot(
  room: sampleRoom(
    code: 'MKEM2K',
    name: 'Snakes night',
    status: RoomStatus.playing,
    rules: const GameRules.snakes(level: SnakesLevel.medium, timer: 15),
  ).copyWith(round: 1, turnSeat: turn),
  players: [
    for (final (at, square) in squares.indexed)
      _players[at].copyWith(
        score: square,
        state: {'pos': square, 'results': const <Object?>[]},
      ),
  ],
);

typedef _Skin = ({String mode, String board, Size size});
const _night = (mode: 'dark', board: 'midnight', size: Size(393, 873));
const _day = (mode: 'light', board: 'classic', size: Size(393, 873));

void main() {
  const out = String.fromEnvironment('OUT', defaultValue: '/tmp/shots');
  setUpAll(() async {
    await loadFonts();
    await BoardGrain.carrom.load();
    await BoardGrain.tiles.load();
    await loadAllLookArt();
  });
  late FakeServices fakes;
  setUp(() => fakes = FakeServices(account: ali));

  Future<void> wait(WidgetTester tester, int ms) async {
    for (var at = 0; at < ms; at += 50) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> save(WidgetTester tester, String name) async {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pump();
    await shoot(tester, '$out/$name.png');
  }

  RoomSnapshot timed(RoomSnapshot room, int left) => room.copyWith(
    room: room.room.copyWith(
      turnDeadline: fakes.clock.now().add(Duration(seconds: left)),
    ),
  );

  Future<void> open(
    WidgetTester tester,
    RoomSnapshot room, {
    _Skin skin = _night,
    String dice = 'classic',
    int left = 11,
    bool isMoving = true,
    Locale locale = const Locale('en'),
    bool isPhoneX = false,
  }) async {
    fakes.progress.kept.value = sampleProgress(coins: 12480, gems: 36).copyWith(
      equipped: {'dice': dice, 'theme': skin.board},
      owned: {'dice:$dice', 'theme:${skin.board}'},
    );
    fakes.rooms.current = timed(room, left);
    Look.base.wear(tester, fakes);
    fakes.settings.values.addAll({'mode': skin.mode, 'board': skin.board});
    usePhone(tester, skin.size);
    if (isPhoneX) {
      final k = tester.view.devicePixelRatio;
      tester.view.padding = skin.size.width > skin.size.height
          ? FakeViewPadding(left: 59 * k, right: 59 * k, bottom: 21 * k)
          : FakeViewPadding(top: 59 * k, bottom: 34 * k);
      tester.view.viewPadding = tester.view.padding;
      addTearDown(tester.view.reset);
    }
    final app = await pumpApp(tester, fakes, locale: locale);
    if (isMoving) {
      tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
    }
    app.navigation.open('/room/mkem2k');
    await tester.pump(const Duration(milliseconds: 100));
    await wait(tester, 3000);
  }


  const sizes = [
    ('phone', Size(393, 873), false),
    ('iphone', Size(393, 852), true),
    ('short', Size(375, 667), false),
    ('small', Size(360, 640), false),
    ('tiny', Size(320, 568), false),
  ];
  RoomSnapshot doubleSix({int turn = 0}) => _game(
    const DoubleSixEngine(),
    const GameRules.doubleSix(results: 8, timer: 15, rerolls: 1),
    moves: [
      for (var at = 0; at < (turn == 0 ? 6 : 8); at++) [3, 4],
    ],
  );
  RoomSnapshot ludo(List<int> corners, {int turn = 0}) => RoomSnapshot(
    room: sampleRoom(
      code: 'MKEM2K',
      name: 'Ludo night',
      status: RoomStatus.playing,
      rules: const GameRules.ludo(timer: 15),
    ).copyWith(round: 1, turnSeat: turn),
    players: [
      for (final (at, corner) in corners.indexed)
        _players[at].copyWith(
          state: {
            'corner': corner,
            'pos': const [3, 12, -1, -1],
          },
        ),
    ],
  );
  RoomSnapshot kat({int turn = 0}) => _game(
    const KatEngine(),
    const GameRules.kat(timer: 15),
    moves: [
      const KatMove(0),
      const KatMove(9),
      const KatMove(1),
      const KatMove(17),
      if (turn == 1) const KatMove(12),
    ],
  );
  RoomSnapshot carrom({int turn = 0, int players = 2}) {
    final start = const CarromEngine().start(const CarromRules(), players);
    return const CarromEngine().write(
      CarromState(
        rules: start.rules,
        game: start.game.copyWith(hasBroken: true),
        pieces: start.pieces,
        seats: start.seats,
        turn: turn,
      ),
      RoomSnapshot(
        room: sampleRoom(
          code: 'MKEM2K',
          name: 'Carrom night',
          status: RoomStatus.playing,
          rules: const GameRules.carrom(timer: 15),
        ).copyWith(round: 1),
        players: [..._players.take(players)],
      ),
    );
  }

  final games = <String, RoomSnapshot Function()>{
    'snakes': () => _snakes([12, 34]),
    'double': doubleSix,
    'ludo': () => ludo(const [0, 2]),
    'kat': kat,
    'carrom': carrom,
  };
  for (final MapEntry(key: name, value: room) in games.entries) {
    for (final (tag, size, isPhoneX) in sizes) {
      testWidgets('$name $tag', (tester) async {
        await open(
          tester,
          room(),
          skin: (mode: 'dark', board: 'midnight', size: size),
          isPhoneX: isPhoneX,
        );
        await save(tester, '${name}_$tag');
      });
    }
    for (final (tag, left) in [('full', 18), ('red', 7)]) {
      testWidgets('$name $tag', (tester) async {
        await open(tester, room(), left: left);
        await save(tester, '${name}_$tag');
      });
    }
    testWidgets('$name day', (tester) async {
      await open(tester, room(), skin: _day);
      await save(tester, '${name}_day');
    });
  }
  testWidgets('four', (tester) async {
    await open(tester, _snakes([12, 34, 51, 73], turn: 2));
    await save(tester, 'four_snakes');
  });
  testWidgets('four ludo', (tester) async {
    await open(tester, ludo(const [0, 1, 2, 3], turn: 1));
    await save(tester, 'four_ludo');
  });
  testWidgets('four ludo tiny', (tester) async {
    await open(
      tester,
      ludo(const [0, 1, 2, 3], turn: 1),
      skin: (mode: 'dark', board: 'midnight', size: const Size(320, 568)),
    );
    await save(tester, 'four_ludo_tiny');
  });
  testWidgets('four carrom', (tester) async {
    await open(tester, carrom(players: 4));
    await save(tester, 'four_carrom');
  });
  for (final (tag, isPhoneX) in [('side', false), ('side_iphone', true)]) {
    testWidgets('carrom $tag', (tester) async {
      await open(
        tester,
        carrom(),
        skin: (mode: 'dark', board: 'midnight', size: const Size(873, 393)),
        isPhoneX: isPhoneX,
      );
      await save(tester, 'carrom_$tag');
    });
  }
  for (final (name, room) in [
    ('kat', kat(turn: 1)),
    ('carrom', carrom(turn: 1)),
  ]) {
    testWidgets('$name black', (tester) async {
      fakes = FakeServices(account: _sara);
      await open(tester, room);
      await save(tester, '${name}_black');
    });
  }
  testWidgets('double theirs', (tester) async {
    await open(tester, doubleSix(turn: 1));
    await save(tester, 'double_theirs');
  });
  testWidgets('snakes theirs', (tester) async {
    await open(tester, _snakes([12, 34], turn: 1));
    await save(tester, 'snakes_theirs');
  });
  testWidgets('urdu', (tester) async {
    await open(tester, doubleSix(), locale: const Locale('ur'));
    await save(tester, 'urdu');
  });
  testWidgets('no clock', (tester) async {
    final room = _snakes([12, 34]);
    await open(tester, room);
    unawaited(
      fakes.room.change(
        room.copyWith(
          room: room.room.copyWith(
            rules: const GameRules.snakes(level: SnakesLevel.medium, timer: 0),
          ),
        ),
      ),
    );
    await wait(tester, 500);
    await save(tester, 'snakes_untimed');
  });
}
