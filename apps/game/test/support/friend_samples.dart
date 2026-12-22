import 'package:gn_domain/gn_domain.dart';

const aliProfile = Profile(userId: 'ali', name: 'Ali', friendCode: '9ABR5V');

const zara = Person(
  userId: 'zara',
  name: 'Zara',
  relation: Relation.received,
  friendshipId: 'f-zara',
);

const sara = Person(
  userId: 'sara',
  name: 'Sara',
  relation: Relation.friend,
  friendshipId: 'f-sara',
  gamesTogether: 1,
);

const bilal = Person(
  userId: 'bilal',
  name: 'Bilal',
  relation: Relation.friend,
  friendshipId: 'f-bilal',
);

const omar = Person(userId: 'omar', name: 'Omar', relation: Relation.none);

/// Sara playing with someone this player doesn't know.
const saraPlays = LiveGame(
  roomId: 'room-SARA23',
  code: 'SARA23',
  roomName: 'Late night',
  game: GameKind.carrom,
  kind: RoomKind.casual,
  players: [
    RoomPlayer(userId: 'zed', name: 'Zed', seat: 0),
    RoomPlayer(userId: 'sara', name: 'Sara', seat: 1),
  ],
  friendIds: {'sara'},
);
