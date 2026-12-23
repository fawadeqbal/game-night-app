import 'package:gn_domain/gn_domain.dart';

/// A room where [players] people are about to play.
RoomSnapshot ludoRoom(LudoRules rules, int players) => RoomSnapshot(
  room: Room(
    id: 'r',
    code: 'ABC234',
    game: GameKind.ludo,
    name: 'Ludo',
    hostId: 'p0',
    rules: rules,
    status: RoomStatus.playing,
    kind: RoomKind.casual,
    round: 1,
    maxPlayers: players,
    turnSeat: 0,
    updatedAt: DateTime(2026),
  ),
  players: [
    for (var seat = 0; seat < players; seat++)
      RoomPlayer(userId: 'p$seat', name: 'P$seat', seat: seat),
  ],
);
