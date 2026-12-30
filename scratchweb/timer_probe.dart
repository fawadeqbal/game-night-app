// ignore_for_file: type=lint
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/router/app_router.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/gn_game_render.dart';
import 'package:gn_testing/gn_testing.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fake_services.dart';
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


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final asked = Uri.base.queryParameters;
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

  games['four'] = () => _snakes([12, 34, 51, 73], turn: 2);
  final fakes = FakeServices(account: ali);
  fakes.progress.kept.value = sampleProgress(coins: 12480, gems: 36);
  fakes.settings.values.addAll({'mode': 'dark', 'board': 'midnight'});
  final room = games[asked['g']]!();
  fakes.rooms.current = room.copyWith(
    room: room.room.copyWith(
      turnDeadline: fakes.clock.now().add(Duration(seconds: int.parse(asked['t'] ?? '9'))),
    ),
  );
  await BoardGrain.carrom.load();
  await BoardGrain.tiles.load();
  final container = ProviderContainer(
    overrides: [servicesProvider.overrideWithValue(fakes.services)],
  );
  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const GameNightApp(locale: Locale('en')),
    ),
  );
  Timer(
    const Duration(seconds: 3),
    () => AppNavigation(container.read(routerProvider)).open('/room/mkem2k'),
  );
}
