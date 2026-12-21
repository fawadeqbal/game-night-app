import 'package:gn_data/src/remote/json.dart';
import 'package:gn_domain/gn_domain.dart';

/// Signals as the web app sends them, so both apps can share a room.
(String, Json) signalToWire(RoomSignal signal) => switch (signal) {
  RollingSignal(:final seat, :final userId) => (
    'rolling',
    {'seat': seat, 'u': userId},
  ),
  AimSignal(:final aim) => ('aim', aim),
  EmoteSignal(:final emoteId, :final userId, :final name) => (
    'emote',
    {'id': emoteId, 'u': userId, 'n': name},
  ),
  CheerSignal(:final emoji, :final name) => ('cheer', {'e': emoji, 'n': name}),
  VoiceSignal(:final data) => ('rtc', data),
  ClosedSignal() => ('closed', const {}),
};

/// The names to listen for.
const signalNames = ['rolling', 'aim', 'emote', 'cheer', 'rtc', 'closed'];

/// Null for anything that isn't a well-formed signal.
RoomSignal? signalFromWire(String event, Json payload) =>
    switch ((event, payload)) {
      ('rolling', {'seat': final int seat, 'u': final String userId}) =>
        RoomSignal.rolling(seat: seat, userId: userId),
      ('aim', _) => RoomSignal.aim(payload),
      ('emote', {'id': final String id, 'u': final String userId}) =>
        RoomSignal.emote(
          emoteId: id,
          userId: userId,
          name: shortName(payload['n']),
        ),
      ('cheer', {'e': final String emoji}) when emoji.length <= 8 =>
        RoomSignal.cheer(emoji: emoji, name: shortName(payload['n'])),
      ('rtc', _) => RoomSignal.voice(payload),
      ('closed', _) => const RoomSignal.closed(),
      _ => null,
    };

/// A name another phone sent, cut to what fits on screen.
String shortName(Object? name) {
  final text = name is String ? name.trim() : '';
  return String.fromCharCodes(text.runes.take(24));
}
