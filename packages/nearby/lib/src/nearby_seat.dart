import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_nearby/src/nearby_protocol.dart';

/// This phone's place at a table nearby, whether it is the referee's own or a
/// guest's.
abstract interface class NearbySeat {
  String get userId;

  /// The room as this phone knows it. Null until it does and after it closed.
  RoomSnapshot? get snapshot;

  /// The chat so far, oldest first.
  List<RoomMessage> get messages;

  /// Everything as it happens, like `RoomChannel.updates`.
  Stream<RoomUpdate> get updates;

  Future<Result<Object?>> ask(NearbyAsk what, [NearbyNote more = const {}]);

  void send(RoomSignal signal);

  /// Gets up from the table. As the host this ends it for everyone.
  Future<void> close();
}
