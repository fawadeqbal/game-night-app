import 'dart:math';

import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_nearby/src/nearby_protocol.dart';
import 'package:gn_nearby/src/referee_table.dart';

/// The referee while a game goes on: whose turn it is, what they may do and
/// what comes of it.
final class RefereePlay {
  RefereePlay(this._table, this._random);

  static const _mostOffers = 3;
  static const _movesToDraw = 10;

  final RefereeTable _table;
  final Random _random;

  /// Who won the toss for the first break in carrom, by seat. From then on
  /// they take turns.
  int? _toss;

  /// Draws each player offered in this game.
  final _offers = <String, int>{};

  /// The next game for everyone who is here.
  void begin() {
    final round = _table.room.round + 1;
    _offers.clear();
    // Those who left may have left gaps. Partners stay two apart: teams only
    // play when all four places are taken.
    _table.setPlayers([
      for (final (at, one) in _table.players.indexed)
        fresh(one).copyWith(seat: at),
    ]);
    _table.snapshot = _table.snapshot.copyWith(
      room: _table.room.copyWith(round: round, state: const {}),
      lastMove: null,
    );
    final count = _table.players.length;
    final toss = _table.room.rules is CarromRules
        ? _toss ??= _random.nextInt(count)
        : 0;
    final engine = _table.engine;
    final start = engine.start(_table.room.rules, count, round: round + toss);
    _table.put(
      engine is DealtEngine<GameState>
          ? (engine as DealtEngine<GameState>).deal(start, _random)
          : start,
      isOpening: true,
    );
    _table.happen('start');
  }

  /// [player] before their first move.
  static RoomPlayer fresh(RoomPlayer player) =>
      player.copyWith(score: 0, forfeited: false, state: const {});

  /// Does what [player] asks for in the game.
  Object? play(
    RoomPlayer player,
    NearbyAsk what,
    NearbyNote more, {
    required bool isHost,
  }) {
    if (_table.room.status != RoomStatus.playing) {
      refuse('The game is not running');
    }
    if (player.forfeited) refuse('You are not in this room');
    switch (what) {
      case NearbyAsk.roll || NearbyAsk.move || NearbyAsk.shoot:
        return _move(player, what, more);
      case NearbyAsk.offerDraw:
        _offerDraw(player);
      case NearbyAsk.answerDraw:
        _answerDraw(player, accept: more['accept'] == true);
      case NearbyAsk.resign:
        _conclude(player, gaveUp: player.seat);
      case NearbyAsk.late:
        _playForLate();
      case NearbyAsk.skip:
        if (!isHost) refuse('Only the host can do that');
        _skip();
      default:
        throw ArgumentError(what);
    }
    return null;
  }

  Object? _move(RoomPlayer player, NearbyAsk what, NearbyNote more) {
    if (player.seat != _table.room.turnSeat) refuse('It is not your turn');
    final state = _table.engine.read(_table.snapshot);
    final last = _table.snapshot.lastMove?.round == _table.room.round
        ? _table.snapshot.lastMove!.id
        : 0;
    final Object? move;
    switch (what) {
      case NearbyAsk.roll:
        final seen = (more['seen'] as num?)?.toInt();
        if (seen != null && seen < last) {
          refuse('Wait for the last roll to land');
        }
        move = _table.engine.choose(state, _random);
      case NearbyAsk.shoot:
        final stroke = CarromStroke.fromShotMap(more);
        if (stroke.from != (state as CarromState).from) {
          refuse('The board changed. Try again');
        }
        move = stroke;
      default:
        if ((more['from'] as num?)?.toInt() case final from? when from < last) {
          refuse('The board changed. Try again');
        }
        move = switch (state) {
          TicTacToeState() => _table.engine.readMove(more),
          // The air of the next arrow is the referee's.
          ArcheryState() => ArcheryMove(
            ArcheryEvent.shotIn(more) ?? refuse("That move isn't allowed"),
            next: ArcheryEngine.nextAir(state, _random),
          ),
          _ => KatMove.fromMap(more),
        };
    }
    if (!_table.engine.allows(state, move)) refuse("That move isn't allowed");
    if (player.missedTurns > 0) {
      _table.setPlayer(player.copyWith(missedTurns: 0));
    }
    return _show(_table.engine.play(state, move), player);
  }

  /// The game after a move, and the move for everyone to see.
  Map<String, Object?> _show(
    Played<GameState> played,
    RoomPlayer player, {
    bool isAuto = false,
  }) {
    final event = _table.happen(
      'roll',
      player: player,
      data: {'name': player.name, ...played.event, if (isAuto) 'auto': true},
    );
    final before = _superOver;
    _table.put(played.state);
    _table.snapshot = _table.snapshot.copyWith(lastMove: event);
    if (_superOver > before) {
      _table.happen(
        'superover',
        data: {'score': _table.players.map((p) => p.score).reduce(max)},
      );
    }
    if (_table.room.status == RoomStatus.finished) _table.happen('finish');
    return {'id': event.id, ...event.data};
  }

  int get _superOver => (_table.room.state['so'] as num?)?.toInt() ?? 0;

  void _playForLate() {
    final deadline = _table.room.turnDeadline;
    if (deadline == null || _table.clock.now().isBefore(deadline)) return;
    final player = _table.snapshot.turnPlayer!;
    final late = player.copyWith(missedTurns: player.missedTurns + 1);
    _table.setPlayer(late);
    final state = _table.engine.read(_table.snapshot);
    _show(
      _table.engine.play(state, _table.engine.standIn(state, _random)),
      late,
      isAuto: true,
    );
  }

  void _skip() {
    final player = _table.snapshot.turnPlayer!;
    final state = _table.engine.read(_table.snapshot);
    if (_table.engine.passOn(state) case final after?) {
      _table.happen('skip', seat: player.seat);
      _table.put(after);
      if (_table.room.status == RoomStatus.finished) _table.happen('finish');
    } else {
      _show(
        _table.engine.play(state, _table.engine.standIn(state, _random)),
        player,
        isAuto: true,
      );
    }
  }

  void _offerDraw(RoomPlayer player) {
    if (_table.room.state['draw'] != null) refuse('A draw is already offered');
    if ((_table.engine.read(_table.snapshot) as KatState).position.made <
        _movesToDraw) {
      refuse('You can offer a draw after 10 moves');
    }
    final offers = _offers[player.userId] ?? 0;
    if (offers >= _mostOffers) {
      refuse("You've offered a draw 3 times this game");
    }
    _offers[player.userId] = offers + 1;
    _table.happen('draw', player: player, data: {'act': 'offer'});
    _table.setRoom(
      _table.room.copyWith(state: {..._table.room.state, 'draw': player.seat}),
    );
  }

  void _answerDraw(RoomPlayer player, {required bool accept}) {
    final from = _table.room.state['draw'];
    if (from == null || from == player.seat) {
      refuse("There's no draw offer to answer");
    }
    _table.happen(
      'draw',
      player: player,
      data: {'act': accept ? 'accept' : 'decline'},
    );
    if (accept) return _conclude(player);
    _table.setRoom(
      _table.room.copyWith(state: {..._table.room.state}..remove('draw')),
    );
  }

  void _conclude(RoomPlayer player, {int? gaveUp}) {
    final engine = _table.engine;
    if (engine is! KatEngine) refuse('Room not found');
    _show(
      engine.conclude(engine.read(_table.snapshot), gaveUp: gaveUp),
      player,
    );
  }
}
