import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

List<PlayingCard> cardsOf(String codes) => [
  for (final code in codes.split(' '))
    if (code.isNotEmpty) PlayingCard.of(code),
];

/// A card table before anyone sat down at it.
RoomSnapshot cardRoom(GameRules rules, int players) => RoomSnapshot(
  room: Room(
    id: 'r',
    code: 'ABC234',
    game: rules.game,
    name: 'Cards',
    hostId: '0',
    rules: rules,
    status: RoomStatus.playing,
    kind: RoomKind.casual,
    round: 1,
    maxPlayers: players,
    updatedAt: DateTime.utc(2027),
  ),
  players: [
    for (var seat = 0; seat < players; seat++)
      RoomPlayer(userId: '$seat', name: 'P$seat', seat: seat),
  ],
);

/// What the phone of [seat] gets to read of [room], or someone who watches.
RoomSnapshot shownTo(int? seat, RoomSnapshot room) {
  final hand = HeldCards.read(room.room.state).hands[seat];
  return room.copyWith(
    room: room.room.copyWith(
      state: {
        for (final MapEntry(:key, :value) in room.room.state.entries)
          if (key != HeldCards.key) key: value,
        if (hand != null)
          HeldCards.key: HeldCards(hands: {seat!: hand}).toMap(),
      },
    ),
  );
}

/// [room] without the cards that only some can see.
Map<String, Object?> publicOf(RoomSnapshot room) => {
  'turn': room.room.turnSeat,
  'state': {...room.room.state}..remove(HeldCards.key),
  'players': [
    for (final player in room.players)
      {'seat': player.seat, 'score': player.score, 'state': player.state},
  ],
};
