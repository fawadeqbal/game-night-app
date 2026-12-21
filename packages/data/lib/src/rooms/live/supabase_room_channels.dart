import 'package:gn_data/src/remote/backend.dart';
import 'package:gn_data/src/rooms/live/live_room.dart';
import 'package:gn_data/src/rooms/live/supabase_room_wire.dart';
import 'package:gn_domain/gn_domain.dart';

final class SupabaseRoomChannels implements RoomChannels {
  const SupabaseRoomChannels(this._backend, this._rooms);

  final Backend _backend;
  final RoomsRepository _rooms;

  @override
  RoomChannel open(
    String code, {
    required String userId,
    required String name,
    bool watching = false,
  }) => LiveRoom(
    _rooms,
    SupabaseRoomWire(_backend.client, userId: userId),
    code: code,
    userId: userId,
    name: name,
    watching: watching,
  );
}
