import 'dart:math';

import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// Refuses in the server's own words, so the app shows them the same way.
Never refuse(String why) => throw RuleFailure.fromMessage(why);

/// The room, its events and its chat, as the referee keeps them.
final class RefereeTable {
  RefereeTable(
    this.snapshot, {
    required this.engines,
    required this.clock,
    required this.onUpdate,
    List<RoomMessage> messages = const [],
  }) : _messages = [...messages],
       _lastId = [
         0,
         ...snapshot.newestEvents,
         for (final message in messages) message.id,
       ].reduce(max);

  /// Like the server, a moment more than the player sees.
  static const _grace = Duration(seconds: 2);

  /// Every phone says "Get ready" before the first turn.
  static const _opening = Duration(seconds: 2);
  static const _mostMessages = 60;
  static const _mostEvents = 12;

  final GameEngines engines;
  final Clock clock;

  /// Everything that happens, for everyone at the table.
  final void Function(RoomUpdate update) onUpdate;
  final List<RoomMessage> _messages;
  RoomSnapshot snapshot;
  int _lastId;

  Room get room => snapshot.room;
  List<RoomPlayer> get players => snapshot.players;
  List<RoomMessage> get messages => List.unmodifiable(_messages);
  GameEngine<GameState, Object?> get engine => engines[room.game]!;

  void setPlayers(List<RoomPlayer> players) => snapshot = snapshot.copyWith(
    players: [...players]..sort((a, b) => a.seat - b.seat),
  );

  void setPlayer(RoomPlayer player) => setPlayers([
    for (final one in players)
      if (one.userId == player.userId) player else one,
  ]);

  /// With the time for the turn starting now, or once the phones have opened
  /// the game.
  void setRoom(Room room, {bool isOpening = false}) {
    final now = clock.now();
    final timer = room.rules.timer;
    final hasClock = room.status == RoomStatus.playing && timer > 0;
    snapshot = snapshot.copyWith(
      room: room.copyWith(
        updatedAt: now,
        turnDeadline: hasClock
            ? now.add(
                Duration(seconds: timer) +
                    _grace +
                    (isOpening ? _opening : Duration.zero),
              )
            : null,
      ),
    );
  }

  RoomEvent happen(
    String kind, {
    RoomPlayer? player,
    int? seat,
    Map<String, Object?> data = const {},
  }) {
    final event = RoomEvent(
      id: ++_lastId,
      kind: kind,
      round: room.round,
      at: clock.now(),
      userId: player?.userId,
      seat: player?.seat ?? seat,
      data: {if (player != null) 'name': player.name, ...data},
    );
    snapshot = snapshot.copyWith(
      newestEvents: [event.id, ...snapshot.newestEvents.take(_mostEvents - 1)],
    );
    onUpdate(RoomUpdate.happened(event));
    return event;
  }

  void tellRoom() => onUpdate(RoomUpdate.changed(snapshot));

  /// The game goes on from [state].
  void put(GameState state, {bool isOpening = false}) {
    snapshot = engine.write(state, snapshot);
    setRoom(room, isOpening: isOpening);
  }

  void say(RoomPlayer player, NearbyNote more) {
    final body = (more['body']! as String).trim();
    if (body.isEmpty || body.length > ChatRules.longest) {
      refuse('That message is too long');
    }
    final message = RoomMessage(
      id: ++_lastId,
      userId: player.userId,
      name: player.name,
      kind: RoomMessageKind.values.byName(more['kind']! as String),
      body: body,
      at: clock.now(),
    );
    _messages.add(message);
    if (_messages.length > _mostMessages) _messages.removeAt(0);
    onUpdate(RoomUpdate.said(message, old: false));
  }
}
