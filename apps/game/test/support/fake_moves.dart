import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

import 'fake_rooms.dart';

/// A server that plays by the real rules, with dice a test chose.
final class FakeMoves extends Fake implements GameMoves {
  FakeMoves(this._rooms, this._channel);

  final FakeRooms _rooms;
  final FakeRoomChannel _channel;
  final dice = <Dice>[];
  Failure? failure;

  /// Holds every answer until it is done.
  Completer<void>? wait;

  /// The newest move the phone had seen, for each of its rolls.
  final seen = <int?>[];
  int lateCalls = 0;
  int skips = 0;
  int _id = 100;

  static (Map<String, Object?>, RoomSnapshot) _play<S extends GameState, M>(
    GameEngine<S, M> engine,
    RoomSnapshot now,
    M move,
  ) {
    final played = engine.play(engine.read(now), move);
    return (played.event, engine.write(played.state, now));
  }

  /// Rolls for whoever is on turn, and gives what the server would answer.
  Map<String, Object?> _roll({bool isAuto = false}) {
    final now = _rooms.current!;
    final player = now.turnPlayer!;
    final faces = dice.removeAt(0);
    final (event, after) = switch (now.room.game) {
      GameKind.snakes => _play(const SnakesEngine(), now, faces.single),
      _ => _play(const DoubleSixEngine(), now, faces),
    };
    final data = {...event, 'name': player.name, if (isAuto) 'auto': true};
    final id = ++_id;
    _rooms.current = after.copyWith(
      room: after.room.copyWith(turnDeadline: null),
      lastMove: RoomEvent(
        id: id,
        kind: 'roll',
        round: now.room.round,
        at: now.room.updatedAt,
        userId: player.userId,
        seat: player.seat,
        data: data,
      ),
    );
    return {'id': id, ...data};
  }

  /// The player on turn rolls [faces] on another phone.
  Future<void> theirRoll(Dice faces, {bool isAuto = false}) async {
    dice.add(faces);
    _roll(isAuto: isAuto);
    _channel.tell(RoomUpdate.happened(_rooms.current!.lastMove!));
    await _channel.refresh();
  }

  @override
  Future<Result<Map<String, Object?>>> rollSnakes(String roomId, {int? seen}) =>
      rollDoubleSix(roomId, seen: seen);

  @override
  Future<Result<Map<String, Object?>>> rollDoubleSix(
    String roomId, {
    int? seen,
  }) async {
    this.seen.add(seen);
    await wait?.future;
    return failure == null ? Ok(_roll()) : Err(failure!);
  }

  @override
  Future<Result<Map<String, Object?>>> rerollDoubleSix(
    String roomId, {
    int? seen,
  }) async {
    final now = _rooms.current!;
    final player = now.turnPlayer!;
    final results = [...player.state['results']! as List];
    final last = results.removeLast() as Map;
    _rooms.current = now.copyWith(
      players: [
        for (final one in now.players)
          one.userId == player.userId
              ? one.copyWith(
                  score: one.score - (last['value'] as int),
                  state: {'results': results},
                )
              : one,
      ],
    );
    return Ok({..._roll(), 'rerolled': last['value']});
  }

  @override
  Future<Result<void>> playForLate(String roomId) async {
    lateCalls++;
    if (dice.isNotEmpty) {
      _roll(isAuto: true);
      _channel.tell(RoomUpdate.happened(_rooms.current!.lastMove!));
    }
    return const Ok(null);
  }

  @override
  Future<Result<void>> skipTurn(String roomId) async {
    skips++;
    return const Ok(null);
  }
}
