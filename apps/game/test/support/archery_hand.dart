import 'package:flutter_test/flutter_test.dart';
import 'package:game_night/features/play/archery/archery_board_area.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/gn_game_render.dart';

import 'samples.dart';

const _engine = ArcheryEngine();

/// A match of the players of `samples.dart` after [shots], in an easy wind
/// that is always the same.
RoomSnapshot archeryMatch({
  List<ArcheryShot?> shots = const [],
  ArcheryRules rules = const ArcheryRules(),
  int players = 2,
  int seed = 20270102,
  int wind = 14,
}) {
  final air = ArcheryAir(seed: seed, wind: ArcheryWind(wind, 3));
  final start = _engine.start(rules, players);
  var state = ArcheryState(
    rules: start.rules,
    seats: start.seats,
    round: start.round,
    arrow: start.arrow,
    first: start.first,
    turn: start.turn,
    air: air,
  );
  for (final shot in shots) {
    state = _engine.play(state, ArcheryMove(shot, next: air)).state;
  }
  return _engine.write(
    state,
    RoomSnapshot(
      room: sampleRoom(
        name: 'Friday night',
        status: RoomStatus.playing,
        rules: rules,
      ).copyWith(round: 1, maxPlayers: 4),
      players: const [
        aliInRoom,
        saraInRoom,
        RoomPlayer(userId: 'omar', name: 'Omar', seat: 2),
        RoomPlayer(userId: 'zara', name: 'Zara', seat: 3),
      ].sublist(0, players),
    ),
  );
}

/// A shot that lands [right] and [up] millimetres from the middle, for who is
/// on turn in [room].
ArcheryShot shotAt(
  RoomSnapshot room, {
  int right = 0,
  int up = 0,
  int held = 2100,
}) {
  final state = _engine.read(room);
  var shot = ArcheryShot(x: 0, y: 0, held: held);
  for (var i = 0; i < 4; i++) {
    final landed = ArcheryFlight.of(
      shot,
      target: state.target,
      wind: state.air.wind,
      seed: state.air.seed,
    );
    int by(int tenths) => (tenths * 100 / state.target.distance).round();
    shot = ArcheryShot(
      x: shot.x + by(right * 10 - landed.x!),
      y: shot.y + by(up * 10 - landed.z!),
      held: held,
    );
  }
  return shot;
}

/// Plays [shots] one after the other, each given by where it lands.
RoomSnapshot archeryAfter(
  List<(int, int)> landed, {
  ArcheryRules rules = const ArcheryRules(),
  int players = 2,
}) {
  final shots = <ArcheryShot>[];
  for (final (right, up) in landed) {
    final now = archeryMatch(shots: shots, rules: rules, players: players);
    shots.add(shotAt(now, right: right, up: up));
  }
  return archeryMatch(shots: shots, rules: rules, players: players);
}

/// What the range shows now.
ArcheryScene sceneOn(WidgetTester tester) =>
    tester.widget<ArcheryView>(find.byType(ArcheryView)).scene.value!;

/// A finger on the range that pulls down by [far], and by itself all the way.
Future<TestGesture> drawBow(WidgetTester tester, {double far = 130}) async {
  final gesture = await tester.startGesture(
    tester.getCenter(find.byType(ArcheryBoardArea)),
  );
  for (var i = 0; i < 10; i++) {
    await gesture.moveBy(Offset(0, far / 10));
    await tester.pump(const Duration(milliseconds: 90));
  }
  return gesture;
}
