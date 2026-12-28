import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/features/local/local_table.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/features/play/play_view.dart';
import 'package:game_night/features/training/training_progress.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// A challenge as the player finds it now.
@immutable
final class LessonPlay {
  const LessonPlay({
    required this.lesson,
    required this.board,
    this.isQueenOpen = false,
    this.round = 1,
    this.shots = const [],
    this.misses = 0,
    this.event,
    this.last,
    this.demo,
  });

  /// The board set up anew.
  LessonPlay.fresh(this.lesson, {required this.round, required this.misses})
    : board = lesson.pieces,
      isQueenOpen = false,
      shots = const [],
      event = null,
      last = null,
      demo = null;

  /// After so many shots without a piece the right one can be shown.
  static const missesToShow = 3;

  final CarromLesson lesson;

  /// Goes up each time the board is set up.
  final int round;
  final List<CarromPiece> board;

  /// The queen went in, and this shot has to cover her.
  final bool isQueenOpen;

  /// The shots of this try.
  final List<CarromShot> shots;

  /// Shots that brought nothing, over all tries.
  final int misses;

  /// The shot that runs over the board now.
  final CarromEvent? event;

  /// What came of the one before.
  final CarromEvent? last;

  /// Which shot of the answer is shown. Null when the player plays.
  final int? demo;

  bool get isDemo => demo != null;
  bool get _isStill => event == null && !isDemo;

  int get shotsLeft => lesson.mostShots - shots.length;
  int get stars => lesson.starsFor(shots.length);

  bool get isSolved =>
      _isStill && CarromLesson.isSolved(board, isQueenOpen: isQueenOpen);

  /// The try is over without all of them in.
  bool get isOut => _isStill && !isSolved && shotsLeft <= 0;
  bool get canShoot => _isStill && !isSolved && !isOut;
  bool get canBeShown =>
      misses >= missesToShow && !isDemo && lesson.answer.isNotEmpty;

  /// With [shot] running over the board.
  LessonPlay after(CarromShot shot) {
    final event = CarromLesson.play(board, shot, isQueenOpen: isQueenOpen);
    return LessonPlay(
      lesson: lesson,
      board: board,
      isQueenOpen: isQueenOpen,
      round: round,
      shots: [...shots, shot],
      misses: event.verdict.shootsAgain ? misses : misses + 1,
      event: event,
    );
  }

  /// The same for the board of a real game, with [me] as the only player.
  PlayTable tableFor(Account me, DateTime at) {
    // No two boards have the same number, so no aim is left from another.
    final number = lesson.stage * 10000 + lesson.place * 1000 + round;
    final seats = LocalTable(
      mode: LocalMode.computer,
      rules: const CarromRules(),
      players: [RoomPlayer(userId: me.id, name: me.name, seat: 0)],
    ).room(round: number, at: at);
    return PlayTable(
      view: PlayView(
        snapshot: const CarromEngine().write(
          CarromLesson.stateOf(
            board,
            from: isDemo ? 0 : shots.length,
            isQueenOpen: isQueenOpen,
          ),
          seats,
        ),
        isLocked: !canShoot,
      ),
      userId: me.id,
      clock: PlayTable.noClock,
      onPlay: ([_]) {},
    );
  }
}

final lessonPlayProvider = NotifierProvider.autoDispose
    .family<LessonSession, LessonPlay, String>(LessonSession.new);

/// What any board with a challenge does: it shows shots to their end, and how
/// it is done.
mixin LessonShow on Notifier<LessonPlay> {
  /// The shot on the board was seen to its end.
  void land() {
    final LessonPlay(:lesson, :event, :round, :misses, :demo) = state;
    if (event == null) return;
    final board = event.stroke.board;
    final isQueenOpen = CarromLesson.isQueenOpenAfter(event);
    if (demo != null) {
      return demo + 1 < lesson.answer.length
          ? _show(demo + 1, board, round, isQueenOpen: isQueenOpen)
          : again();
    }
    state = LessonPlay(
      lesson: lesson,
      board: board,
      isQueenOpen: isQueenOpen,
      round: round,
      shots: state.shots,
      misses: misses,
      last: event,
    );
  }

  void again() => state = LessonPlay.fresh(
    state.lesson,
    round: state.round + 1,
    misses: state.misses,
  );

  /// Plays the answer from the start, and then the board is as it was.
  void showAnswer() => _show(0, state.lesson.pieces, state.round + 1);

  void _show(
    int at,
    List<CarromPiece> board,
    int round, {
    bool isQueenOpen = false,
  }) => state = LessonPlay(
    lesson: state.lesson,
    board: board,
    isQueenOpen: isQueenOpen,
    round: round,
    misses: state.misses,
    demo: at,
    event: CarromLesson.play(
      board,
      state.lesson.answer[at],
      isQueenOpen: isQueenOpen,
    ),
  );
}

/// Plays one challenge. This phone is the referee, and the server plays the
/// shots again before it counts them.
final class LessonSession extends Notifier<LessonPlay> with LessonShow {
  LessonSession(this.id);

  final String id;

  @override
  LessonPlay build() {
    final lesson = CarromLessons.byId(id)!;
    return LessonPlay(lesson: lesson, board: lesson.pieces);
  }

  void shoot(CarromShot shot) {
    if (!state.canShoot) return;
    final next = state.after(shot);
    // Kept before it is shown, so closing the app doesn't lose it.
    if (CarromLesson.isSolvedBy(next.event!)) {
      ref
          .read(trainingSolutionsProvider.notifier)
          .add(next.lesson, next.shots);
    }
    state = next;
  }
}
