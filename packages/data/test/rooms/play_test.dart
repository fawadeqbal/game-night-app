import 'package:gn_data/gn_data.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:http/http.dart' as http;
import 'package:test/test.dart';

import '../helpers.dart';

void main() {
  late http.Request sent;

  Backend answering(Object? answer) => fakeBackend((request) async {
    sent = request;
    return json(request, answer);
  });

  test('finds a match at a coin table', () async {
    final found = await SupabaseMatchmakingRepository(answering('XYZ789'))
        .find(GameKind.snakes, stake: 500, level: SnakesLevel.easy);
    expect(found.value, 'XYZ789');
    expect(bodyOf(sent), {
      'p_game': 'snakes',
      'p_ranked': false,
      'p_stake': 500,
      'p_level': 'easy',
    });
  });

  test('reads how busy tables and games are', () async {
    final tables = await SupabaseMatchmakingRepository(
      answering([
        {'stake': 100, 'waiting': 1, 'playing': 4},
      ]),
    ).tables(GameKind.kat);
    expect(tables.value, const [
      TableTraffic(stake: 100, waiting: 1, playing: 4),
    ]);

    final games = await SupabaseMatchmakingRepository(
      answering([
        {'game': 'kat', 'open_rooms': 2, 'searching': 3},
      ]),
    ).traffic();
    expect(games.value, const [
      GameTraffic(game: GameKind.kat, openRooms: 2, searching: 3),
    ]);
  });

  test('a roll says which move the phone has seen', () async {
    final roll = await SupabaseGameMoves(answering({'n': 6}))
        .rollSnakes('r1', seen: 41);
    expect(roll.value, {'n': 6});
    expect(sent.url.pathSegments.last, 'snakes_roll');
    expect(bodyOf(sent), {'p_room': 'r1', 'p_seen': 41});
  });

  test('Ludo sends the die and the piece as two moves', () async {
    final moves = SupabaseGameMoves(
      answering({
        'dice': [4],
      }),
    );
    expect((await moves.rollLudo('r1', seen: 41)).value, {
      'dice': [4],
    });
    expect(sent.url.pathSegments.last, 'ludo_roll');
    expect(bodyOf(sent), {'p_room': 'r1', 'p_seen': 41});
    await moves.moveLudo('r1', 2, seen: 42);
    expect(sent.url.pathSegments.last, 'ludo_pick');
    expect(bodyOf(sent), {'p_room': 'r1', 'p_piece': 2, 'p_seen': 42});
  });

  test('Tic tac toe sends the square', () async {
    await SupabaseGameMoves(answering({'mv': 4}))
        .markTicTacToe('r1', 4, seen: 41);
    expect(sent.url.pathSegments.last, 'tic_tac_toe_mark');
    expect(bodyOf(sent), {'p_room': 'r1', 'p_cell': 4, 'p_seen': 41});
  });

  test('Archery sends what the archer did, and nothing it came to', () async {
    const shot = {'x': 120, 'y': -40, 't': 1800, 'pull': 1000};
    await SupabaseGameMoves(answering({'mv': shot, 'p': 9}))
        .shootArrow('r1', shot, seen: 41);
    expect(sent.url.pathSegments.last, 'archery_shoot');
    expect(bodyOf(sent), {'p_room': 'r1', 'p_shot': shot, 'p_seen': 41});
  });

  test('a game with cards sends what the player does', () async {
    const call = {'t': 'rung', 'r': 'H'};
    await SupabaseGameMoves(answering({'t': 'rung'}))
        .playCards('r1', call, seen: 7);
    expect(sent.url.pathSegments.last, 'card_act');
    expect(bodyOf(sent), {'p_room': 'r1', 'p_act': call, 'p_seen': 7});
  });

  test('answers a draw offer', () async {
    await SupabaseGameMoves(answering(null)).answerKatDraw('r1', accept: false);
    expect(bodyOf(sent), {'p_room': 'r1', 'p_act': 'decline'});
  });
}
