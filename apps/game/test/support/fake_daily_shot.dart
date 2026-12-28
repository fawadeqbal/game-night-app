import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

import 'fake_kept.dart';

/// A server that plays every try again, counts it and pays, as the real one.
/// There is no shot until a test puts one in [kept].
final class FakeDailyShot implements DailyShotRepository {
  final kept = FakeKept<DailyShots>();
  final keptBoard = FakeKept<DailyBoard>(const DailyBoard());

  /// The tries that were sent, with how many shots.
  final saved = <(String, int)>[];
  final reminders = <bool>[];
  Failure? failure;

  @override
  Kept<DailyShots> mine() => kept;

  @override
  Kept<DailyBoard> board(String day) => keptBoard;

  @override
  Future<Result<DailyPay>> save(
    String day,
    List<Map<String, Object?>> shots,
  ) async {
    if (failure case final failure?) return Err(failure);
    saved.add((day, shots.length));
    final before = kept.value!;
    final shot = before.today!;
    final stars =
        CarromLesson(
          stage: 0,
          place: shot.number,
          pieces: shot.pieces,
          par: shot.par,
          answer: const [],
        ).starsOf([for (final shot in shots) CarromShot.fromMap(shot)]) ??
        0;
    final best = before.best;
    final isBetter =
        stars > 0 && (best == null || shots.length < best.shots);
    final isFirst = stars > 0 && best == null;
    final streak = before.streak + (isFirst ? 1 : 0);
    kept.value = DailyShots(
      today: shot,
      ends: before.ends,
      tries: [...before.tries, (shots: shots.length, stars: stars)],
      best: isBetter
          ? DailyBest(
              shots: shots.length,
              attempt: before.tries.length + 1,
              stars: stars,
            )
          : best,
      streak: streak,
      coins: before.coins,
      weekCoins: before.weekCoins,
      hasReminder: before.hasReminder,
      last: before.last,
    );
    return Ok((
      coins: isFirst ? before.coins : 0,
      bonus: isFirst && streak % DailyShots.week == 0 ? before.weekCoins : 0,
    ));
  }

  @override
  Future<Result<void>> remind({required bool isOn}) async {
    if (failure case final failure?) return Err(failure);
    reminders.add(isOn);
    return const Ok(null);
  }
}

/// One white piece at the pocket, which goes in with [_easy].
const _sample = DailyShot(
  day: '2026-12-22',
  number: 12,
  pieces: [
    (id: 1, x: 57, y: 128),
    (id: 2, x: 690, y: 620),
    (id: 4, x: 300, y: 420),
  ],
  par: 1,
);

const _easy = CarromShot(x: 272, y: 860, vx: -360.51, vy: -1249.01);

/// The Daily Shot of the day the tests are on, a Tuesday, and what solves it.
/// It comes from the training, so it is no secret.
DailyShots sampleDaily({
  List<DailyTry> tries = const [],
  DailyBest? best,
  int streak = 2,
  DailyBest? bestBefore,
}) => DailyShots(
  today: _sample,
  ends: DateTime(2026, 12, 23),
  tries: tries,
  best: best,
  streak: streak,
  coins: 20,
  weekCoins: 50,
  last: PastShot(
    shot: DailyShot(
      day: '2026-12-21',
      number: 11,
      pieces: CarromLessons.byId('carrom-1-09')!.pieces,
      par: 2,
    ),
    answer: [
      for (final shot in CarromLessons.byId('carrom-1-09')!.answer)
        shot.toMap(),
    ],
    best: bestBefore,
  ),
);

const sampleDailyAnswer = _easy;

/// Six players, three of them with Ali.
const sampleDailyBoard = DailyBoard(
  players: 9,
  friends: [
    DailyRow(
      userId: 'sara',
      name: 'Sara',
      shots: 1,
      attempt: 1,
      stars: 3,
      place: 1,
    ),
    DailyRow(
      userId: 'ali',
      name: 'Ali',
      shots: 2,
      attempt: 1,
      stars: 2,
      place: 2,
    ),
    DailyRow(
      userId: 'bilal',
      name: 'Bilal',
      shots: 2,
      attempt: 3,
      stars: 2,
      place: 3,
    ),
  ],
  everyone: [
    DailyRow(
      userId: 'sara',
      name: 'Sara',
      shots: 1,
      attempt: 1,
      stars: 3,
      place: 1,
    ),
    DailyRow(
      userId: 'hamza',
      name: 'Hamza',
      shots: 1,
      attempt: 1,
      stars: 3,
      place: 1,
    ),
    DailyRow(
      userId: 'zoya',
      name: 'Zoya',
      shots: 1,
      attempt: 2,
      stars: 3,
      place: 3,
    ),
    DailyRow(
      userId: 'ali',
      name: 'Ali',
      shots: 2,
      attempt: 1,
      stars: 2,
      place: 4,
    ),
    DailyRow(
      userId: 'bilal',
      name: 'Bilal',
      shots: 2,
      attempt: 3,
      stars: 2,
      place: 5,
    ),
  ],
);
