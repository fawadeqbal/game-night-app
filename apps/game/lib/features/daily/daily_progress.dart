import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/copies.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/daily/daily_notes.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

extension DailyLesson on DailyShot {
  /// It plays by the same rules as a challenge of the training.
  CarromLesson lesson([List<CarromShot> answer = const []]) => CarromLesson(
    stage: 0,
    place: number,
    pieces: pieces,
    par: par,
    answer: answer,
  );

  bool get hasQueen => pieces.any((piece) => piece.id == CarromBoard.queen);

  /// How many white pieces have to go in.
  int get whites => pieces
      .where((piece) => CarromColor.of(piece.id) == CarromColor.white)
      .length;
}

/// What the server said last.
final CopyProvider<DailyShots> dailyCopyProvider = copyProvider<DailyShots>(
  (services) => services.dailyShot.mine(),
);

/// Who solved the shot of a day.
final CopyProvider<DailyBoard> Function(String day) dailyBoardProvider =
    copyProviderFamily<DailyBoard, String>(
      (services, day) => services.dailyShot.board(day),
    );

/// Today's shot with all tries, also those the server hasn't heard of yet.
/// Null while it isn't known.
final dailyProvider = Provider.autoDispose<DailyShots?>((ref) {
  final counted = ref.watch(dailyCopyProvider).value;
  if (counted == null) return null;
  final DailyShots(:today, :ends, :tries, :best) = counted;
  if (today == null || ends == null) return counted;

  final left = ends.difference(ref.watch(servicesProvider).clock.now());
  // This is from a day that is over, and the next one is being asked for.
  if (left <= Duration.zero) return null;
  final midnight = Timer(left + const Duration(seconds: 1), () {
    unawaited(ref.read(dailyCopyProvider.notifier).refresh());
    ref.invalidateSelf();
  });
  ref.onDispose(midnight.cancel);

  final notes = ref.watch(dailyNotesProvider);
  if (notes.day != today.day) return counted;
  final all = [...tries];
  var top = best;
  for (final number in notes.finished.keys.toList()..sort()) {
    if (number <= tries.length) continue;
    final shots = notes.finished[number]!;
    final stars = today.lesson().starsOf(shots) ?? 0;
    all.add((shots: shots.length, stars: stars));
    if (stars > 0 && (top == null || shots.length < top.shots)) {
      top = DailyBest(shots: shots.length, attempt: all.length, stars: stars);
    }
  }
  return DailyShots(
    today: today,
    ends: ends,
    tries: all,
    best: top,
    streak: counted.streak + (best == null && top != null ? 1 : 0),
    coins: counted.coins,
    weekCoins: counted.weekCoins,
    hasReminder: counted.hasReminder,
    last: counted.last,
  );
});
