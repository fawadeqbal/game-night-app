import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/features/daily/daily_notes.dart';
import 'package:game_night/features/daily/daily_progress.dart';
import 'package:game_night/features/training/lesson_session.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// The board of a day's shot, by its day.
final dailyPlayProvider = NotifierProvider.autoDispose
    .family<DailySession, LessonPlay, String>(DailySession.new);

/// Plays the tries of one day. Each shot is noted as it is made, so a try goes
/// on where it was when the app was closed.
final class DailySession extends Notifier<LessonPlay> with LessonShow {
  DailySession(this.day);

  final String day;
  late int _attempt;

  DailyNotebook get _notebook => ref.read(dailyNotesProvider.notifier);

  /// Which of the day's tries is on the board, from 1.
  int get attempt => _attempt;

  @override
  LessonPlay build() {
    final daily = ref.read(dailyProvider)!;
    _attempt = daily.tries.length + 1;
    final lesson = daily.today!.lesson();
    final notes = ref.read(dailyNotesProvider);
    var play = LessonPlay(lesson: lesson, board: lesson.pieces);
    if (notes.day != day) return play;
    for (final shot in notes.open) {
      final event = play.after(shot).event!;
      play = LessonPlay(
        lesson: lesson,
        board: event.stroke.board,
        isQueenOpen: CarromLesson.isQueenOpenAfter(event),
        shots: [...play.shots, shot],
        last: event,
      );
    }
    return play;
  }

  void shoot(CarromShot shot) {
    if (!state.canShoot) return;
    final next = state.after(shot);
    // Noted before it is shown, so closing the app takes nothing back.
    if (CarromLesson.isSolvedBy(next.event!) || next.shotsLeft <= 0) {
      _notebook.finish(day, _attempt, next.shots);
    } else {
      _notebook.play(day, next.shots);
    }
    state = next;
  }

  /// The next try. One that isn't over is given up, and counts.
  @override
  void again() {
    if (state.shots.isEmpty) return;
    if (!state.isSolved && !state.isOut) {
      _notebook.finish(day, _attempt, state.shots);
    }
    if (_attempt >= DailyShots.mostTries) return;
    _attempt++;
    super.again();
  }
}

/// The board of the day before, with its answer.
final dailyAnswerProvider = NotifierProvider.autoDispose
    .family<DailyAnswerSession, LessonPlay, String>(DailyAnswerSession.new);

/// Shows how it goes in. The player can try it too, and nothing counts.
final class DailyAnswerSession extends Notifier<LessonPlay> with LessonShow {
  DailyAnswerSession(this.day);

  final String day;

  @override
  LessonPlay build() {
    final PastShot(:shot, :answer) = ref.read(dailyProvider)!.last!;
    final lesson = shot.lesson([
      for (final shot in answer) CarromShot.fromMap(shot),
    ]);
    return LessonPlay(lesson: lesson, board: lesson.pieces);
  }

  void shoot(CarromShot shot) {
    if (state.canShoot) state = state.after(shot);
  }
}
