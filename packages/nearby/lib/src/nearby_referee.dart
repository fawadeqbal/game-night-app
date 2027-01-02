import 'dart:math';

import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_nearby/src/nearby_protocol.dart';
import 'package:gn_nearby/src/referee_play.dart';
import 'package:gn_nearby/src/referee_table.dart';

/// What the server is for a room online, on the phone of the host: it keeps
/// the room, checks everything the players ask and plays by the same engines.
/// It never changes coins or ranks.
final class NearbyReferee {
  NearbyReferee(
    RoomSnapshot snapshot, {
    required GameEngines engines,
    required Clock clock,
    required void Function(RoomUpdate update) onUpdate,
    Random? random,
    List<RoomMessage> messages = const [],
  }) : this._(
         RefereeTable(
           snapshot,
           engines: engines,
           clock: clock,
           onUpdate: onUpdate,
           messages: messages,
         ),
         random ?? Random.secure(),
       );

  NearbyReferee._(this._table, this._random)
    : _play = RefereePlay(_table, _random);

  /// A new room with only its host in it.
  static RoomSnapshot open({
    required String id,
    required String code,
    required String name,
    required GameRules rules,
    required RoomPlayer host,
    required DateTime at,
  }) => RoomSnapshot(
    room: Room(
      id: id,
      code: code,
      game: rules.game,
      name: name,
      hostId: host.userId,
      rules: rules,
      status: RoomStatus.lobby,
      kind: RoomKind.casual,
      round: 0,
      maxPlayers: placesOf(rules),
      updatedAt: at,
    ),
    players: [host.copyWith(seat: 0)],
  );

  static int placesOf(GameRules rules) => switch (rules) {
    DoubleSixRules() || SnakesRules() => 8,
    ArcheryRules() => 4,
    KatRules() || TicTacToeRules() => 2,
    CarromRules(:final players) => players,
    LudoRules() || RungRules() || CallBreakRules() => 4,
    BluffRules() => 6,
  };

  final RefereeTable _table;
  final RefereePlay _play;
  final Random _random;
  bool _isOpen = true;

  RoomSnapshot get snapshot => _table.snapshot;
  List<RoomMessage> get messages => _table.messages;
  bool get isOpen => _isOpen;

  /// Does what [userId] asks, or throws a [RuleFailure].
  Object? ask(String userId, NearbyAsk what, NearbyNote more) {
    final before = _table.snapshot;
    final player = _table.snapshot.player(userId);
    if (!_isOpen || player == null) refuse('You are not in this room');
    final answer = _do(player, what, more);
    if (!identical(before, _table.snapshot) && _isOpen) _table.tellRoom();
    return answer;
  }

  Object? _do(RoomPlayer player, NearbyAsk what, NearbyNote more) {
    final isHost = player.userId == _table.room.hostId;
    void hostOnly() {
      if (!isHost) refuse('Only the host can do that');
    }

    switch (what) {
      case NearbyAsk.rename:
        hostOnly();
        final name = (more['name']! as String).trim();
        if (name.isNotEmpty) _table.setRoom(_table.room.copyWith(name: name));
      case NearbyAsk.rules:
        hostOnly();
        _setRules(more['rules']! as Map);
      case NearbyAsk.kick:
        hostOnly();
        _kick(more['user']! as String);
      case NearbyAsk.seat:
        final who = more['user'] as String? ?? player.userId;
        if (who != player.userId) hostOnly();
        _takeSeat(who, (more['seat']! as num).toInt(), isHost: isHost);
      case NearbyAsk.shuffle:
        hostOnly();
        _lobbyOnly();
        final seats = [for (var at = 0; at < _table.players.length; at++) at]
          ..shuffle(_random);
        _table.setPlayers([
          for (final (at, one) in _table.players.indexed)
            one.copyWith(seat: seats[at]),
        ]);
      case NearbyAsk.start:
        hostOnly();
        if (_table.room.status == RoomStatus.playing) {
          refuse('The game is already running');
        }
        _start();
      case NearbyAsk.rematch:
        return _rematch(player);
      case NearbyAsk.reopen:
        hostOnly();
        _clearLeavers();
        _table.setPlayers([
          for (final one in _table.players) RefereePlay.fresh(one),
        ]);
        _table.setRoom(
          _table.room.copyWith(
            status: RoomStatus.lobby,
            turnSeat: null,
            state: {},
          ),
        );
      case NearbyAsk.leave || NearbyAsk.forfeit when isHost:
        close();
      case NearbyAsk.leave || NearbyAsk.forfeit:
        _leave(player, 'left');
      case NearbyAsk.close:
        hostOnly();
        close();
      case NearbyAsk.say:
        _table.say(player, more);
      case NearbyAsk.back:
        returned(player.userId);
      default:
        return _play.play(player, what, more, isHost: isHost);
    }
    return null;
  }

  // Around a game.

  void _start() {
    _clearLeavers();
    final state = Lobby(_table.snapshot, userId: _table.room.hostId).start;
    if (_table.players.length < 2 || !state.isReady) {
      refuse(
        state == LobbyStart.needsFour
            ? 'Doubles needs four players'
            : 'You need one more player',
      );
    }
    _play.begin();
  }

  bool _rematch(RoomPlayer player) {
    if (_table.room.status != RoomStatus.finished) {
      refuse("The game isn't finished yet");
    }
    final ready = {..._table.room.ready};
    if (ready.add(player.userId)) {
      _table.happen('rematch', player: player);
    }
    final staying = _table.players.where((one) => !one.forfeited);
    final hasAll = staying.every((one) => ready.contains(one.userId));
    if (hasAll && staying.length > 1) {
      _start();
      return true;
    }
    _table.setRoom(
      _table.room.copyWith(
        state: {..._table.room.state, 'rematch': ready.toList()},
      ),
    );
    return false;
  }

  void _setRules(Map<Object?, Object?> json) {
    if (_table.room.status == RoomStatus.playing) {
      refuse('Rules can only change between games');
    }
    final rules = GameRules.fromMap(_table.room.game, json.cast()).withoutCoins;
    final places = placesOf(rules);
    if (_table.players.length > places) {
      refuse('There are ${_table.players.length} players in the room');
    }
    _table.setRoom(_table.room.copyWith(rules: rules, maxPlayers: places));
  }

  void _lobbyOnly() {
    if (_table.room.status != RoomStatus.lobby) {
      refuse('Teams can only change in the lobby');
    }
  }

  void _takeSeat(String userId, int seat, {required bool isHost}) {
    _lobbyOnly();
    final lobby = Lobby(_table.snapshot, userId: userId);
    if (seat < 0 || seat >= Lobby.teamPlaces || lobby.placeOf(userId) < 0) {
      refuse('Choose a place in one of the teams');
    }
    final other = lobby.seats[seat];
    if (other != null && other.userId != userId && !isHost) {
      refuse('That place is taken. Ask the host to swap you.');
    }
    final seats = lobby.seatsWith(userId, seat);
    _table.setPlayers([
      for (final one in _table.players) one.copyWith(seat: seats[one.userId]!),
    ]);
  }

  // Coming and going.

  /// Who left a game stays in its result, but not at the table.
  void _clearLeavers() => _table.setPlayers([
    for (final one in _table.players)
      if (!one.forfeited) one,
  ]);

  /// Goes on with a table from before the app was closed. Nobody is back yet,
  /// and the time that ran meanwhile isn't anyone's.
  void resume() {
    _table.setPlayers([
      for (final one in _table.players)
        one.userId == _table.room.hostId
            ? one
            : one.copyWith(missedTurns: RoomPlayer.awayFrom),
    ]);
    _table.setRoom(_table.room);
  }

  /// Sits [player] down in a free place. Throws a [NearbyRefusal].
  void join(RoomPlayer player) {
    if (_table.room.status == RoomStatus.playing) throw NearbyRefusal.started;
    if (_table.players.length >= _table.room.maxPlayers) _clearLeavers();
    if (_table.players.length >= _table.room.maxPlayers) {
      throw NearbyRefusal.full;
    }
    _table.setPlayers([
      for (final one in _table.players)
        if (one.userId != player.userId) one,
    ]);
    final taken = {for (final one in _table.players) one.seat};
    var seat = 0;
    while (taken.contains(seat)) {
      seat++;
    }
    final guest = player.copyWith(seat: seat);
    _table.setPlayers([..._table.players, guest]);
    _table.happen('join', player: guest);
    _table.tellRoom();
  }

  void _kick(String userId) {
    final player = _table.snapshot.player(userId);
    if (player == null) return;
    if (userId == _table.room.hostId) {
      refuse("You can't remove yourself. Leave the room instead.");
    }
    final isPlaying =
        _table.room.status == RoomStatus.playing && !player.forfeited;
    if (isPlaying && !player.isAway) {
      refuse("During a game you can remove a player only while they're away");
    }
    _table.happen('kick', player: player);
    if (isPlaying) return _leave(player, 'removed');
    _table.setPlayers([
      for (final one in _table.players)
        if (one.userId != userId) one,
    ]);
  }

  void _leave(RoomPlayer player, String why) {
    final others = [
      for (final one in _table.players)
        if (one.userId != player.userId) one,
    ];
    final isPlaying = _table.room.status == RoomStatus.playing;
    // Who came home in Snakes keeps their place whatever they do now.
    if (!isPlaying || player.state['place'] != null) {
      _table.happen('leave', player: player);
      if (!isPlaying) _table.setPlayers(others);
      return;
    }
    _table.happen('forfeit', player: player, data: {'why': why});
    if (_table.players.length > 2) {
      _table.setPlayers(others);
      final state = _table.engine.read(_table.snapshot);
      final isOver =
          state is SnakesState &&
          state.seats.any((one) => one.place != null) &&
          state.racing.length < 2;
      if (_table.room.turnSeat == player.seat || isOver) {
        _table.put(_table.engine.passOn(state)!);
      } else {
        _table.setRoom(_table.room);
      }
    } else {
      _table.setPlayer(player.copyWith(forfeited: true));
      _table.setRoom(
        _table.room.copyWith(status: RoomStatus.finished, turnSeat: null),
      );
    }
    if (_table.room.status == RoomStatus.finished) _table.happen('finish');
  }

  /// The line to [userId] broke. They are away until they come back.
  void dropped(String userId) => _setAway(userId, isAway: true);

  void returned(String userId) => _setAway(userId, isAway: false);

  void _setAway(String userId, {required bool isAway}) {
    final player = _table.snapshot.player(userId);
    if (!_isOpen || player == null || player.isAway == isAway) return;
    _table.setPlayer(
      player.copyWith(missedTurns: isAway ? RoomPlayer.awayFrom : 0),
    );
    // The time that ran meanwhile isn't theirs.
    if (!isAway && _table.room.turnSeat == player.seat) {
      _table.setRoom(_table.room);
    }
    _table.tellRoom();
  }

  void close() {
    if (!_isOpen) return;
    _isOpen = false;
    _table.onUpdate(const RoomUpdate.gone());
  }
}
