import 'package:gn_core/gn_core.dart';
import 'package:gn_data/gn_data.dart';
import 'package:test/test.dart';

import '../helpers.dart';
import '../sync/fake_app.dart';

const _shot = {'x': 272.0, 'y': 860.0, 'vx': -360.51, 'vy': -1249.01};

Map<String, Object?> _answer({
  List<Object?> tries = const [],
  Map<String, Object?>? best,
  bool reminder = true,
  int? won,
}) => {
  'today': {
    'day': '2026-12-28',
    'number': 8,
    'pieces': [
      [1, 57, 128],
      [4, 300.5, 420],
    ],
    'par': 1,
    'ends': '2026-12-28T19:00:00+00:00',
  },
  'tries': tries,
  'best': best,
  'streak': best == null ? 6 : 7,
  'coins': 20,
  'weekCoins': 50,
  'reminder': reminder,
  'last': {
    'day': '2026-12-27',
    'number': 7,
    'pieces': [
      [9, 500, 500],
    ],
    'par': 4,
    'answer': [_shot],
    'best': {'shots': 4, 'try': 2, 'stars': 3},
  },
  'won': ?won,
  if (won != null) 'bonus': 50,
};

void main() {
  late FakeApp app;
  late SupabaseDailyShotRepository daily;

  setUp(() async {
    app = FakeApp();
    daily = SupabaseDailyShotRepository(app.backend);
    await app.signIn('me');
  });
  tearDown(() => app.dispose());

  test("today's shot and yesterday's answer are read", () async {
    app.answers['daily_shot'] = (_) => _answer(
      tries: [
        {'shots': 3, 'stars': 0},
      ],
    );
    final mine = (await daily.mine().load()).value;
    final today = mine.today!;
    expect((today.day, today.number, today.par), ('2026-12-28', 8, 1));
    expect(today.weekday, DateTime.monday);
    expect(today.pieces, [
      (id: 1, x: 57.0, y: 128.0),
      (id: 4, x: 300.5, y: 420.0),
    ]);
    expect(mine.ends!.toUtc(), DateTime.utc(2026, 12, 28, 19));
    expect(mine.tries, [(shots: 3, stars: 0)]);
    expect((mine.triesLeft, mine.canPlay, mine.daysOfWeek), (2, true, 6));
    expect(mine.last!.answer, [_shot]);
    expect(mine.last!.best!.attempt, 2);
  });

  test('a day without a shot has none', () async {
    app.answers['daily_shot'] = (_) => {
      ..._answer(),
      'today': null,
      'last': null,
    };
    final mine = (await daily.mine().load()).value;
    expect((mine.today, mine.last, mine.canPlay), (null, null, false));
  });

  test('a try sends its shots, and its answer is kept', () async {
    app.answers['daily_shot_save'] = (sent) {
      expect(sent, {
        'p_day': '2026-12-28',
        'p_shots': [_shot],
      });
      return _answer(
        tries: [
          {'shots': 1, 'stars': 3},
        ],
        best: {'shots': 1, 'try': 1, 'stars': 3},
        won: 20,
      );
    };
    expect((await daily.save('2026-12-28', [_shot])).value, (
      coins: 20,
      bonus: 50,
    ));
    final copy = (await daily.mine().watch().first)!.value;
    expect((copy.best!.shots, copy.daysOfWeek), (1, 7));
    expect(copy.canPlay, isFalse, reason: "one shot can't be done better");
  });

  test('a try of a day that is over is refused', () async {
    app.answers['daily_shot_save'] = (_) =>
        const Refusal('That day is over', code: '22023');
    expect(
      (await daily.save('2026-12-01', [_shot])).failure,
      isA<RuleFailure>(),
    );
  });

  test('the board', () async {
    app.answers['daily_shot_board'] = (sent) {
      expect(sent, {'p_day': '2026-12-28'});
      const row = {
        'id': 'me',
        'name': 'Ali',
        'shots': 2,
        'try': 3,
        'stars': 2,
        'place': 1,
      };
      return {
        'day': '2026-12-28',
        'players': 4,
        'friends': [row],
        'everyone': [
          row,
          {...row, 'id': 'sara'},
        ],
      };
    };
    final board = (await daily.board('2026-12-28').load()).value;
    expect(board.players, 4);
    expect(board.friends.single.attempt, 3);
    expect(board.everyone, hasLength(2));
  });

  test('the reminder switch is kept', () async {
    app.answers['daily_shot_remind'] = (sent) {
      expect(sent, {'p_on': false});
      return _answer(reminder: false);
    };
    expect((await daily.remind(isOn: false)).isOk, isTrue);
    expect((await daily.mine().watch().first)!.value.hasReminder, isFalse);
  });
}
