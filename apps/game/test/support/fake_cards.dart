import 'dart:math';

import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// The table of a game with cards as only the server knows it, and what it
/// tells the phone of the player in seat [mine].
final class FakeCards {
  FakeCards(this._engine, RoomSnapshot room, {this.mine = 0, int seed = 7})
    : _chance = Random(seed) {
    final start = _engine.start(
      room.room.rules,
      room.players.length,
      round: max(1, room.room.round),
    );
    _all = _engine.write(_engine.deal(start, _chance), room);
  }

  final CardEngine<GameState, Object?> _engine;
  final Random _chance;
  final int? mine;
  late RoomSnapshot _all;
  int _id = 500;

  RoomSnapshot get all => _all;
  int? get turn => _all.room.turnSeat;
  HeldCards get held => HeldCards.read(_all.room.state);

  /// Puts these hands on the table, by seat, and changes what everyone sees.
  void give(Map<int, String> hands, [Map<String, Object?> state = const {}]) {
    final cards = {
      for (final MapEntry(:key, :value) in hands.entries)
        key: [for (final code in value.split(' ')) PlayingCard.of(code)],
    };
    _all = _all.copyWith(
      room: _all.room.copyWith(
        state: {
          ..._all.room.state,
          ...state,
          HeldCards.key: held.copyWith(hands: cards, rest: const []).toMap(),
        },
      ),
    );
  }

  /// What a phone gets to read: everything on the table, and its own hand.
  RoomSnapshot get shown {
    final own = {
      if (held.hands[mine] case final hand? when turn != null) mine!: hand,
    };
    return _all.copyWith(
      room: _all.room.copyWith(
        state: {
          for (final MapEntry(:key, :value) in _all.room.state.entries)
            if (key != HeldCards.key) key: value,
          if (own.isNotEmpty) HeldCards.key: HeldCards(hands: own).toMap(),
        },
      ),
    );
  }

  /// A move as a phone sends it, of who is on turn or else of [seat].
  RoomEvent act(Map<String, Object?> move, {int? seat, bool isAuto = false}) =>
      _play(
        switch ((_engine.readMove({'n': 0, ...move}), move['cards'])) {
          (BluffPlay(:final rank), final List<Object?> cards) => BluffPlay(
            PlayingCard.listOf(cards),
            rank,
          ),
          (final what, _) => what,
        },
        seat: seat,
        isAuto: isAuto,
      );

  /// What a computer player would do there.
  RoomEvent actForThem({bool isAuto = false}) {
    final now = _engine.read(_all);
    return _play(
      isAuto ? _engine.standIn(now, _chance) : _engine.choose(now, _chance),
      isAuto: isAuto,
    );
  }

  RoomEvent _play(Object? move, {int? seat, bool isAuto = false}) {
    final before = _all.copyWith(
      room: _all.room.copyWith(turnSeat: seat ?? _all.room.turnSeat),
    );
    final now = _engine.read(before);
    if (!_engine.allows(now, move)) {
      throw const IllegalMove('the server says no');
    }
    final played = _engine.play(now, move);
    final player = before.turnPlayer!;
    final event = RoomEvent(
      id: ++_id,
      kind: 'roll',
      round: before.room.round,
      at: before.room.updatedAt,
      userId: player.userId,
      seat: player.seat,
      data: {...played.event, 'name': player.name, if (isAuto) 'auto': true},
    );
    _all = _engine.write(played.state, before).copyWith(lastMove: event);
    return event;
  }
}
