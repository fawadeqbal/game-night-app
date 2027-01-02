import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

import 'fake_cards.dart';
import 'fake_rooms.dart';

/// A server that plays by the real rules, with dice a test chose.
final class FakeMoves extends Fake implements GameMoves {
  FakeMoves(this._rooms, this._channel);

  final FakeRooms _rooms;
  final FakeRoomChannel _channel;
  final dice = <Dice>[];
  final katMoves = <KatMove>[];
  final strokes = <CarromStroke>[];

  /// The arrows of archery. Null is one that was lost.
  final arrows = <ArcheryShot?>[];

  /// The cells of Tic tac toe.
  final cells = <int>[];

  /// The Ludo pieces asked for. A die is only thrown when there is none.
  final pieces = <int>[];

  /// A game where everyone holds cards. Null for any other.
  FakeCards? cards;

  /// The moves with cards that were asked for, as the phone sent them.
  final cardMoves = <Map<String, Object?>>[];

  /// What was asked besides moves.
  final asked = <String>[];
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
    final (event, after) = switch (now.room.game) {
      GameKind.kat => _play(const KatEngine(), now, katMoves.removeAt(0)),
      GameKind.carrom => _play(const CarromEngine(), now, strokes.removeAt(0)),
      GameKind.ticTacToe => _play(
        const TicTacToeEngine(),
        now,
        TicTacToeMove(cells.removeAt(0)),
      ),
      GameKind.archery => _play(
        const ArcheryEngine(),
        now,
        ArcheryMove(
          arrows.removeAt(0),
          next: const ArcheryAir(seed: 20270102, wind: ArcheryWind(14, 3)),
        ),
      ),
      GameKind.snakes => _play(
        const SnakesEngine(),
        now,
        dice.removeAt(0).single,
      ),
      GameKind.ludo => _play(
        const LudoEngine(),
        now,
        pieces.isEmpty
            ? LudoRoll(dice.removeAt(0).single)
            : LudoPick(pieces.removeAt(0)),
      ),
      _ => _play(const DoubleSixEngine(), now, dice.removeAt(0)),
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
  Future<void> theirRoll(Dice faces, {bool isAuto = false}) {
    dice.add(faces);
    return _theirTurn(isAuto: isAuto);
  }

  /// Moves a Ludo piece with the die they rolled.
  Future<void> theirPiece(int piece) {
    pieces.add(piece);
    return _theirTurn(isAuto: false);
  }

  Future<void> theirKat(KatMove move, {bool isAuto = false}) {
    katMoves.add(move);
    return _theirTurn(isAuto: isAuto);
  }

  Future<void> theirMark(int cell, {bool isAuto = false}) {
    cells.add(cell);
    return _theirTurn(isAuto: isAuto);
  }

  Future<void> theirArrow(ArcheryShot? shot, {bool isAuto = false}) {
    arrows.add(shot);
    return _theirTurn(isAuto: isAuto);
  }

  Future<void> theirStroke(CarromStroke stroke) {
    strokes.add(stroke);
    return _theirTurn(isAuto: false);
  }

  Future<void> _theirTurn({required bool isAuto}) async {
    _roll(isAuto: isAuto);
    _channel.tell(RoomUpdate.happened(_rooms.current!.lastMove!));
    await _channel.refresh();
  }

  @override
  Future<Result<Map<String, Object?>>> moveKat(
    String roomId,
    Map<String, Object?> move,
  ) {
    katMoves.add(KatMove.fromMap(move));
    return rollDoubleSix(roomId, seen: move['from'] as int?);
  }

  @override
  Future<Result<Map<String, Object?>>> shootCarrom(
    String roomId,
    Map<String, Object?> shot,
  ) {
    strokes.add(
      CarromStroke.tryParse({
        ...shot,
        'shot': shot,
        'potted': shot['p'],
        'nobreak': shot['t'] == false,
      })!,
    );
    return rollDoubleSix(roomId, seen: shot['from'] as int?);
  }

  @override
  Future<Result<Map<String, Object?>>> markTicTacToe(
    String roomId,
    int cell, {
    int? seen,
  }) {
    if (failure == null) cells.add(cell);
    return rollDoubleSix(roomId, seen: seen);
  }

  @override
  Future<Result<Map<String, Object?>>> shootArrow(
    String roomId,
    Map<String, Object?> shot, {
    int? seen,
  }) {
    if (failure == null) arrows.add(ArcheryEvent.shotIn({'mv': shot}));
    return rollDoubleSix(roomId, seen: seen);
  }

  @override
  Future<Result<Map<String, Object?>>> playCards(
    String roomId,
    Map<String, Object?> move, {
    int? seen,
  }) async {
    cardMoves.add(move);
    this.seen.add(seen);
    await wait?.future;
    if (failure case final failure?) return Err(failure);
    final event = cards!.act(move, seat: cards!.mine);
    _rooms.current = cards!.shown;
    return Ok({'id': event.id, 'seat': event.seat, ...event.data});
  }

  /// Another player does what they can with their cards, or what is asked.
  Future<void> theirCards({
    Map<String, Object?>? move,
    int? seat,
    bool isAuto = false,
  }) async {
    final event = move == null
        ? cards!.actForThem(isAuto: isAuto)
        : cards!.act(move, seat: seat, isAuto: isAuto);
    _rooms.current = cards!.shown;
    _channel.tell(RoomUpdate.happened(event));
    await _channel.refresh();
  }

  Future<Result<void>> _ask(String what) async {
    asked.add(what);
    return const Ok(null);
  }

  @override
  Future<Result<void>> resignKat(String roomId) => _ask('resign');

  @override
  Future<Result<void>> offerKatDraw(String roomId) => _ask('offer');

  @override
  Future<Result<void>> answerKatDraw(String roomId, {required bool accept}) =>
      _ask(accept ? 'accept' : 'refuse');

  @override
  Future<Result<Map<String, Object?>>> rollSnakes(String roomId, {int? seen}) =>
      rollDoubleSix(roomId, seen: seen);

  @override
  Future<Result<Map<String, Object?>>> rollLudo(String roomId, {int? seen}) =>
      rollDoubleSix(roomId, seen: seen);

  @override
  Future<Result<Map<String, Object?>>> moveLudo(
    String roomId,
    int piece, {
    int? seen,
  }) {
    if (failure == null) pieces.add(piece);
    return rollDoubleSix(roomId, seen: seen);
  }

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
    if (dice.isNotEmpty || katMoves.isNotEmpty) {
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
