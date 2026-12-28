import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/src/kept.dart';

/// Where a piece lies on the carrom board.
typedef ShotPiece = ({int id, double x, double y});

/// The carrom challenge of one day, the same for everyone.
final class DailyShot {
  const DailyShot({
    required this.day,
    required this.number,
    required this.pieces,
    required this.par,
  });

  /// The date in Pakistan, such as "2026-12-28". The server knows it by this.
  final String day;

  /// The first one ever is 1.
  final int number;
  final List<ShotPiece> pieces;

  /// This many shots or fewer give three stars.
  final int par;

  /// Of the week, from Monday as 1.
  int get weekday => DateTime.parse(day).weekday;
}

/// A player's best try of a day.
final class DailyBest {
  const DailyBest({
    required this.shots,
    required this.attempt,
    required this.stars,
  });

  final int shots;

  /// Which of the tries it was, from 1.
  final int attempt;
  final int stars;
}

/// One try: how many [shots] it had, and its [stars], or none when it didn't
/// solve the shot.
typedef DailyTry = ({int shots, int stars});

/// A day that is over, with the [answer] nobody could see before: the shots
/// that solve it, each with `x`, `y`, `vx` and `vy`.
final class PastShot {
  const PastShot({required this.shot, required this.answer, this.best});

  final DailyShot shot;
  final List<Map<String, Object?>> answer;
  final DailyBest? best;
}

/// The Daily Shot as one player finds it.
final class DailyShots {
  const DailyShots({
    this.today,
    this.ends,
    this.tries = const [],
    this.best,
    this.streak = 0,
    this.coins = 0,
    this.weekCoins = 0,
    this.hasReminder = true,
    this.last,
  });

  static const mostTries = 3;

  /// Days in a row that pay the bonus.
  static const week = 7;

  /// Null on a day without one.
  final DailyShot? today;

  /// When [today] is over.
  final DateTime? ends;
  final List<DailyTry> tries;

  /// Null until one of the [tries] solved it.
  final DailyBest? best;

  /// Days in a row that were solved, today or until yesterday.
  final int streak;

  /// What solving a day pays, and what each [week] in a row adds.
  final int coins;
  final int weekCoins;
  final bool hasReminder;

  /// The day before, once it is over.
  final PastShot? last;

  int get triesLeft =>
      tries.length >= mostTries ? 0 : mostTries - tries.length;

  /// A single shot can't be done better.
  bool get canPlay => today != null && triesLeft > 0 && best?.shots != 1;

  /// How many days of the present week in a row are done, up to all of them.
  int get daysOfWeek => switch (streak % week) {
    0 when streak > 0 && best != null => week,
    final days => days,
  };
}

/// What a try paid: for the day, and the bonus for a week in a row.
typedef DailyPay = ({int coins, int bonus});

/// Someone who solved the day's shot.
final class DailyRow {
  const DailyRow({
    required this.userId,
    required this.name,
    required this.shots,
    required this.attempt,
    required this.stars,
    required this.place,
  });

  final String userId;
  final String name;
  final int shots;
  final int attempt;
  final int stars;

  /// Those with the same shots and tries share one.
  final int place;
}

/// Who solved the shot of a day, best first.
final class DailyBoard {
  const DailyBoard({
    this.players = 0,
    this.friends = const [],
    this.everyone = const [],
  });

  /// How many have tried.
  final int players;

  /// The player and their friends, with places among themselves.
  final List<DailyRow> friends;
  final List<DailyRow> everyone;
}

abstract interface class DailyShotRepository {
  Kept<DailyShots> mine();

  /// Counts a try of [day], solved or not. The server plays the [shots] again
  /// and decides, so sending them twice does nothing.
  Future<Result<DailyPay>> save(String day, List<Map<String, Object?>> shots);

  Kept<DailyBoard> board(String day);

  Future<Result<void>> remind({required bool isOn});
}
