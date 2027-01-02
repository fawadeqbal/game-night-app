import 'package:gn_domain/gn_domain.dart';

/// A room where [seats] players shoot by [rules].
RoomSnapshot archeryRoom({
  ArcheryRules rules = const ArcheryRules(timer: 0),
  int seats = 2,
  int? turn = 0,
  int round = 1,
  Map<String, Object?> state = const {},
}) => RoomSnapshot(
  room: Room(
    id: 'r',
    code: 'ABC234',
    game: GameKind.archery,
    name: 'Range',
    hostId: '0',
    rules: rules,
    status: turn == null ? RoomStatus.finished : RoomStatus.playing,
    kind: RoomKind.casual,
    round: round,
    maxPlayers: 4,
    turnSeat: turn,
    state: state,
    updatedAt: DateTime.utc(2027),
  ),
  players: [
    for (var seat = 0; seat < seats; seat++)
      RoomPlayer(userId: '$seat', name: 'P$seat', seat: seat),
  ],
);
