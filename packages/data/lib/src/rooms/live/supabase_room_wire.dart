import 'dart:async';

import 'package:gn_data/src/remote/json.dart';
import 'package:gn_data/src/remote/table_changes.dart';
import 'package:gn_data/src/rooms/live/room_signals.dart';
import 'package:gn_data/src/rooms/live/room_wire.dart';
import 'package:supabase/supabase.dart';

/// A [RoomWire] on Supabase Realtime. The channel's name and messages are the
/// web app's, so both apps meet in the same room.
final class SupabaseRoomWire implements RoomWire {
  SupabaseRoomWire(this._client, {required this._userId});

  final SupabaseClient _client;
  final String _userId;
  RealtimeChannel? _channel;

  @override
  Stream<WireNews> connect(String roomId) {
    late final StreamController<WireNews> news;
    late final RealtimeChannel channel;
    void tell(WireNews item) {
      if (!news.isClosed) news.add(item);
    }

    news = StreamController(
      onListen: () => _channel = channel = _open(roomId, tell),
      onCancel: () async {
        if (identical(_channel, channel)) _channel = null;
        await _client.removeChannel(channel);
        unawaited(news.close());
      },
    );
    return news.stream;
  }

  RealtimeChannel _open(String roomId, void Function(WireNews) tell) {
    final channel = _client.channel(
      'room:$roomId',
      opts: RealtimeChannelConfig(key: _userId),
    );
    void onRows(
      String table,
      PostgresChangeEvent event,
      WireNews Function(Json row) read, {
      String column = 'room_id',
    }) => channel.onPostgresChanges(
      event: event,
      schema: 'public',
      table: table,
      filter: PostgresChangeFilter(
        type: PostgresChangeFilterType.eq,
        column: column,
        value: roomId,
      ),
      callback: (change) => tell(read(change.newRecord)),
    );

    onRows(
      'game_rooms',
      PostgresChangeEvent.all,
      (_) => const WireRoomChanged(),
      column: 'id',
    );
    onRows(
      'room_players',
      PostgresChangeEvent.all,
      (_) => const WireRoomChanged(),
    );
    onRows('room_events', PostgresChangeEvent.insert, WireEvent.new);
    onRows('room_messages', PostgresChangeEvent.insert, WireMessage.new);
    for (final event in signalNames) {
      channel.onBroadcast(
        event: event,
        callback: (message) => tell(
          WireBroadcast(event, switch (message['payload']) {
            final Map<Object?, Object?> payload => payload.cast(),
            _ => const {},
          }),
        ),
      );
    }
    return channel
        .onRowsFlowing(() => tell(const WireUp()))
        .onPresenceSync(
          (_) => tell(
            WirePresence({
              for (final person in channel.presenceState())
                person.key: person.presences.firstOrNull?.payload ?? const {},
            }),
          ),
        )
        .subscribe(
          (status, _) => tell(
            status == RealtimeSubscribeStatus.subscribed
                ? const WireUp()
                : const WireDown(),
          ),
        );
  }

  @override
  void broadcast(String event, Json payload) => unawaited(
    _channel?.sendBroadcastMessage(event: event, payload: {'payload': payload}),
  );

  @override
  void track(Json presence) => unawaited(_channel?.track({...presence}));
}
