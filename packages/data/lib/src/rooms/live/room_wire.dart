import 'package:gn_data/src/remote/json.dart';

/// The connection under a live room, kept apart from the rules for catching
/// up so those can be tested without a server.
abstract interface class RoomWire {
  /// Listening connects; cancelling disconnects. Call again for a fresh
  /// connection.
  Stream<WireNews> connect(String roomId);

  void broadcast(String event, Json payload);

  /// Shows this phone to the others as [presence].
  void track(Json presence);
}

sealed class WireNews {
  const WireNews();
}

/// Connected: news arrives from now on.
final class WireUp extends WireNews {
  const WireUp();
}

/// The connection dropped or was refused.
final class WireDown extends WireNews {
  const WireDown();
}

/// The room or one of its players changed.
final class WireRoomChanged extends WireNews {
  const WireRoomChanged();
}

/// A new row in the room's events.
final class WireEvent extends WireNews {
  const WireEvent(this.row);

  final Json row;
}

/// A new row in the room's chat.
final class WireMessage extends WireNews {
  const WireMessage(this.row);

  final Json row;
}

/// Something another phone sent. Any phone can send anything, so read it with
/// care.
final class WireBroadcast extends WireNews {
  const WireBroadcast(this.event, this.payload);

  final String event;
  final Json payload;
}

/// Everyone connected, by user id.
final class WirePresence extends WireNews {
  const WirePresence(this.people);

  final Map<String, Json> people;
}
