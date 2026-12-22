import 'package:gn_domain/gn_domain.dart';
import 'package:test/test.dart';

Progress _progress({
  int streak = 4,
  bool claimed = true,
  int freezesNeeded = 0,
  int freezes = 0,
}) => Progress(
  balance: const Money(),
  xp: 0,
  level: 1,
  intoLevel: 0,
  streak: streak,
  bestStreak: streak,
  claimedToday: claimed,
  nextRewardDay: claimed ? null : streak % 7 + 1,
  freezesNeeded: freezesNeeded,
  challenges: const [
    DailyChallenge(
      id: 'play3',
      goal: 3,
      progress: 1,
      xp: 40,
      coins: 0,
      done: false,
    ),
  ],
  swapsUsed: 0,
  swapCost: SwapCost.free,
  canTopUp: false,
  boostGames: 0,
  owned: const {},
  items: {'freeze': freezes},
  equipped: const {},
  today: DateTime(2026, 12, 31),
);

(int, int, int?) _told(Progress progress) =>
    (progress.streak, progress.freezesNeeded, progress.nextRewardDay);

void main() {
  test('tomorrow the next day can be claimed and the challenges are new', () {
    final next = _progress().inDays(1);
    expect(next.claimedToday, isFalse);
    expect(_told(next), (4, 0, 5));
    expect(next.today, DateTime(2027));
    expect(next.challenges, isEmpty);
    expect(next.rewardDaysDone, 4);
  });

  test('after the seventh day comes the first', () {
    expect(_told(_progress(streak: 7).inDays(1)), (7, 0, 1));
  });

  test('a missed day ends the streak, unless a freeze covers it', () {
    expect(_told(_progress().inDays(2)), (0, 0, 1));
    expect(_told(_progress(freezes: 1).inDays(2)), (4, 1, 5));
    expect(_told(_progress(freezes: 1).inDays(3)), (0, 0, 1));
    expect(_told(_progress(freezes: 9).inDays(4)), (4, 3, 5));
    expect(_told(_progress(freezes: 9).inDays(5)), (0, 0, 1));
  });

  test('days missed before today count too', () {
    final late = _progress(claimed: false, freezesNeeded: 1, freezes: 2);
    expect(_told(late.inDays(1)), (4, 2, 5));
    expect(_told(late.inDays(2)), (0, 0, 1));
  });

  test('a day ends at midnight in Pakistan', () {
    final progress = _progress();
    expect(progress.dayEnds, DateTime.utc(2026, 12, 31, 19));
    expect(progress.at(DateTime.utc(2026, 12, 31, 18, 59)), progress);
    expect(progress.at(DateTime.utc(2026, 12, 31, 19)), progress.inDays(1));
    expect(progress.at(DateTime.utc(2027, 1, 1, 19)), progress.inDays(2));
  });
}
