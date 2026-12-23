import 'package:gn_domain/gn_domain.dart';
import 'package:test/test.dart';

void main() {
  const bots = RoomBots(
    ids: {'bot1', 'bot2', 'bot3'},
    games: {GameKind.doubleSix},
    mostPerRoom: 2,
  );

  Lobby lobby(
    List<String> players, {
    GameRules rules = const GameRules.doubleSix(),
    List<int>? seats,
    String me = 'p0',
    int stake = 0,
    int most = 8,
  }) => Lobby(
    RoomSnapshot(
      room: Room(
        id: 'r',
        code: 'ABC234',
        game: rules.game,
        name: 'Room',
        hostId: 'p0',
        rules: rules,
        status: RoomStatus.lobby,
        kind: RoomKind.casual,
        round: 0,
        maxPlayers: most,
        stake: stake,
        updatedAt: DateTime(2026),
      ),
      players: [
        for (final (i, id) in players.indexed)
          RoomPlayer(userId: id, name: id, seat: seats?[i] ?? i),
      ],
    ),
    userId: me,
    bots: bots,
  );

  List<String> people(int n) => [for (var i = 0; i < n; i++) 'p$i'];

  test('how each game starts, by players', () {
    const doubles = GameRules.carrom(players: 4);
    expect(
      [for (var n = 1; n <= 4; n++) lobby(people(n), rules: doubles).start],
      [
        LobbyStart.needsTwo,
        LobbyStart.singlesNotDoubles,
        LobbyStart.needsFour,
        LobbyStart.doubles,
      ],
    );
    expect(
      lobby(people(2), rules: const GameRules.carrom()).start,
      LobbyStart.singles,
    );
    const kat = GameRules.kat();
    expect(lobby(people(1), rules: kat).start, LobbyStart.needsTwo);
    expect(lobby(people(2), rules: kat).start, LobbyStart.together);
    const ludo = GameRules.ludo();
    expect(
      [for (var n = 1; n <= 3; n++) lobby(people(n), rules: ludo).start],
      [LobbyStart.needsTwo, LobbyStart.together, LobbyStart.together],
    );
    const teams = GameRules.ludo(teams: true);
    expect(
      [for (var n = 1; n <= 4; n++) lobby(people(n), rules: teams).start],
      [
        LobbyStart.needsTwo,
        LobbyStart.teamsNeedFour,
        LobbyStart.teamsNeedFour,
        LobbyStart.teams,
      ],
    );
    expect(lobby(people(1)).start, LobbyStart.solo);
    expect(lobby(people(5)).start, LobbyStart.together);
  });

  test('bots come only to a free room of the host that has space', () {
    expect(lobby(people(1)).canAddBot, isTrue);
    expect(lobby(people(2), me: 'p1').canAddBot, isFalse);
    expect(lobby(people(1), stake: 100).canAddBot, isFalse);
    expect(lobby(people(2), most: 2).canAddBot, isFalse);
    expect(lobby(['p0', 'bot1', 'bot2']).canAddBot, isFalse);
    expect(lobby(people(1), rules: const GameRules.kat()).canAddBot, isFalse);
  });

  test('the pot counts a second player while the host is alone', () {
    expect(lobby(people(1)).potOf(500), 1000);
    expect(lobby(people(3)).potOf(500), 1500);
  });

  test('moving to a free place, and swapping', () {
    final three = lobby(people(3), rules: const GameRules.carrom(players: 4));
    expect(three.seatsWith('p1', 3), {'p0': 0, 'p2': 2, 'p1': 3});
    expect(three.seatsWith('p1', 2), {'p0': 0, 'p2': 1, 'p1': 2});
  });

  test('old rooms with gaps in their seats go by order', () {
    final old = lobby(
      people(3),
      seats: [0, 3, 6],
      rules: const GameRules.carrom(players: 4),
    );
    expect([for (final p in old.seats) p?.userId], ['p0', 'p1', 'p2', null]);
  });
}
