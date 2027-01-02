import 'package:gn_domain/src/rooms/game_rules.dart';
import 'package:gn_domain/src/rooms/room.dart';
import 'package:gn_domain/src/rooms/room_bots.dart';

/// Whether the host can start, and as what.
enum LobbyStart {
  /// Alone, against the target or the board.
  solo,
  together,
  singles,

  /// Two players at a table set up for doubles.
  singlesNotDoubles,
  doubles,

  teams,

  /// The game needs a second player.
  needsTwo,

  /// Doubles with three players.
  needsFour,

  /// Teams with two or three players.
  teamsNeedFour,

  /// The cards are for four players, or for three at least.
  cardsNeedFour,
  cardsNeedThree;

  bool get isReady => switch (this) {
    needsTwo ||
    needsFour ||
    teamsNeedFour ||
    cardsNeedFour ||
    cardsNeedThree => false,
    _ => true,
  };
}

/// A room before its game, as one player sees it.
final class Lobby {
  const Lobby(
    this.snapshot, {
    required this.userId,
    this.bots = const RoomBots(),
  });

  static const teamPlaces = 4;

  final RoomSnapshot snapshot;
  final String userId;
  final RoomBots bots;

  Room get room => snapshot.room;
  List<RoomPlayer> get players => snapshot.players;

  bool get isHost => room.hostId == userId;
  RoomPlayer? get host => snapshot.player(room.hostId);

  int get places => room.hasTeams ? teamPlaces : room.maxPlayers;
  bool get isFull => players.length >= places;

  bool get hasBots => players.any((p) => bots.isBot(p.userId));

  /// Bots play only in friendly rooms without coins.
  bool get canAddBot =>
      isHost &&
      room.status == RoomStatus.lobby &&
      room.kind == RoomKind.casual &&
      room.matchId == null &&
      room.stake == 0 &&
      bots.games.contains(room.game) &&
      players.length < room.maxPlayers &&
      players.where((p) => bots.isBot(p.userId)).length < bots.mostPerRoom;

  /// The pot if the game started now, or with a second player when alone.
  int potOf(int stake) => stake * (players.length < 2 ? 2 : players.length);

  LobbyStart get start => switch (room.rules) {
    CarromRules(players: final wanted) => switch (players.length) {
      4 => LobbyStart.doubles,
      2 when wanted == 4 => LobbyStart.singlesNotDoubles,
      2 => LobbyStart.singles,
      < 2 => LobbyStart.needsTwo,
      _ => LobbyStart.needsFour,
    },
    LudoRules(teams: true) => switch (players.length) {
      teamPlaces => LobbyStart.teams,
      < 2 => LobbyStart.needsTwo,
      _ => LobbyStart.teamsNeedFour,
    },
    RungRules() || CallBreakRules() => switch (players.length) {
      teamPlaces => room.hasTeams ? LobbyStart.teams : LobbyStart.together,
      _ => LobbyStart.cardsNeedFour,
    },
    BluffRules() when players.length < 3 => LobbyStart.cardsNeedThree,
    KatRules() ||
    LudoRules() ||
    TicTacToeRules() ||
    ArcheryRules() when players.length < 2 => LobbyStart.needsTwo,
    _ => players.length < 2 ? LobbyStart.solo : LobbyStart.together,
  };

  /// Who sits at places 0 to 3 of a team game; partners are two apart. Rooms
  /// from before teams could be chosen have gaps, so there the order counts.
  List<RoomPlayer?> get seats {
    final seats = List<RoomPlayer?>.filled(teamPlaces, null);
    final hasGaps = players.any((p) => p.seat >= teamPlaces);
    for (final (index, player) in players.take(teamPlaces).indexed) {
      seats[hasGaps ? index : player.seat] = player;
    }
    return seats;
  }

  int placeOf(String userId) => seats.indexWhere((p) => p?.userId == userId);

  /// Everyone's place once [userId] sits at [place]. Whoever was there takes
  /// theirs.
  Map<String, int> seatsWith(String userId, int place) {
    final seats = [...this.seats];
    final from = placeOf(userId);
    final other = seats[place];
    seats[place] = seats[from];
    seats[from] = other;
    return {
      for (final (index, player) in seats.indexed)
        if (player != null) player.userId: index,
    };
  }
}
