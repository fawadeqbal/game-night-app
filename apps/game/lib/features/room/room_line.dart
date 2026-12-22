import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/nearby/nearby_visit.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_nearby/gn_nearby.dart';

/// Who a room is asked of: the server, or the phone of a friend nearby. The
/// screens of a room don't know which.
@immutable
final class RoomLine {
  const RoomLine({
    required this.rooms,
    required this.channels,
    required this.moves,
    this.nearby,
  });

  final RoomsRepository rooms;
  final RoomChannels channels;
  final GameMoves moves;

  /// Without coins, links, bots, strangers and history: those need the server.
  bool get isNearby => nearby != null;

  /// The place at a table nearby.
  final NearbySeat? nearby;
}

/// By the room's code.
final roomLineProvider = Provider.autoDispose.family<RoomLine, String>((
  ref,
  code,
) {
  final seat = ref.watch(
    nearbyVisitProvider.select(
      (visit) => visit?.code == code ? visit?.seat : null,
    ),
  );
  if (seat != null) {
    return RoomLine(
      rooms: NearbyRooms(seat),
      channels: NearbyChannels(seat),
      moves: NearbyMoves(seat),
      nearby: seat,
    );
  }
  final services = ref.watch(servicesProvider);
  return RoomLine(
    rooms: services.rooms,
    channels: services.roomChannels,
    moves: services.moves,
  );
});
