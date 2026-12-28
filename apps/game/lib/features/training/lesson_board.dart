import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/cues.dart';
import 'package:game_night/features/play/board_size.dart';
import 'package:game_night/features/play/carrom/carrom_aim.dart';
import 'package:game_night/features/play/carrom/carrom_bench.dart';
import 'package:game_night/features/play/carrom/carrom_game.dart';
import 'package:game_night/features/play/carrom/carrom_sounds.dart';
import 'package:game_night/features/play/carrom/carrom_words.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/features/training/lesson_session.dart';
import 'package:game_night/features/training/training_words.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/gn_game_render.dart';

/// The board of a challenge: the same as in a game, with the same aim. Under
/// it is a line that says what came of the last shot.
class LessonBoard extends ConsumerStatefulWidget {
  const LessonBoard(
    this.play, {
    required this.table,
    required this.round,
    required this.outNote,
    required this.onShoot,
    required this.onLand,
    this.aimReach,
    super.key,
  });

  final LessonPlay play;
  final PlayTable table;

  /// What it is, on the card after a try, and what that card says when the
  /// shots are over.
  final String round;
  final String outNote;

  final ValueChanged<CarromShot> onShoot;

  /// The shot was seen to its end.
  final VoidCallback onLand;

  /// How far ahead the line of the shot is drawn. Null draws all of it.
  final double? aimReach;

  @override
  ConsumerState<LessonBoard> createState() => _LessonBoardState();
}

class _LessonBoardState extends ConsumerState<LessonBoard>
    with SingleTickerProviderStateMixin {
  static const double _largest = 720;

  /// A shot is the lesson itself, so it runs with reduced motion too.
  late final _time =
      AnimationController(
          vsync: this,
          animationBehavior: AnimationBehavior.preserve,
        )
        ..addListener(_onTime)
        ..addStatusListener(_onStatus);
  final _sounds = CarromSounds();

  CarromFilm? _film;
  bool _hasLanded = false;

  /// What to do about a shot that couldn't be made.
  String? _nudge;

  LessonPlay get _play => widget.play;

  @override
  void didUpdateWidget(LessonBoard old) {
    super.didUpdateWidget(old);
    if (_play.round != old.play.round) _nudge = null;
    final event = _play.event;
    if (identical(event, old.play.event)) return;
    _time.stop();
    _film = event == null ? null : CarromFilm(event, hasLead: _play.isDemo);
    if (_film case final film?) _run(film);
  }

  void _run(CarromFilm film) {
    _sounds.reset();
    _hasLanded = false;
    _nudge = null;
    _time.duration = Motion.of(context).paced(film.total);
    unawaited(_time.forward(from: 0));
  }

  void _onTime() {
    final film = _film;
    if (film == null) return;
    final now = film.total * _time.value;
    _sounds.hear(film, now, ref.read(cueProvider));
    if (_hasLanded || now < film.landing) return;
    setState(() => _hasLanded = true);
    if (_play.isDemo || !CarromLesson.isSolvedBy(film.event)) return;
    ref.read(cueProvider)(
      _play.stars == CarromLesson.mostStars ? Cue.win : Cue.great,
    );
  }

  void _onStatus(AnimationStatus status) {
    if (status.isCompleted && _film != null) widget.onLand();
  }

  void _shoot(CarromPose? pose) {
    final words = AppLocalizations.of(context);
    if (pose == null) return setState(() => _nudge = words.crmPullMore);
    if (CarromBoard.isTaken(_play.board, pose.x, pose.y)) {
      return setState(() => _nudge = words.crmBlockedWarn);
    }
    final shot = CarromShot.toward(
      from: (pose.x, pose.y),
      dx: pose.dx,
      dy: pose.dy,
      power: pose.power,
    );
    if (!shot.isForwardFrom(0)) return;
    ref.read(cueProvider)(Cue.shot);
    widget.onShoot(shot);
  }

  @override
  void dispose() {
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final state = CarromGameScreen.stateOf(widget.table);
    final size = BoardSize.of(context, largest: _largest);
    final film = _film;
    return Column(
      children: [
        const Spacer(),
        SizedBox(
          height: size,
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: CarromBench(
                  table: widget.table,
                  state: state,
                  size: size,
                  showing: film == null ? null : (film: film, time: _time),
                  onShoot: _shoot,
                  // When it is shown how, all of it is.
                  aimReach: _play.isDemo ? null : widget.aimReach,
                ),
              ),
              Positioned.fill(
                child: BoardPop(
                  id: (_play.round, _play.shots.length, _hasLanded),
                  pop: film?.event.verdict.foul != null && _hasLanded
                      ? PopText(words.crmFoulPop, PopKind.stamp)
                      : null,
                ),
              ),
              if (_play.isSolved || _play.isOut)
                SizedBox.square(dimension: size, child: _card(words)),
            ],
          ),
        ),
        const SizedBox(height: BoardSize.gap),
        _line(words, state),
        const Spacer(),
      ],
    );
  }

  Widget _card(AppLocalizations words) {
    final goal = words.trnGoal(_play.lesson.par);
    return ClipRRect(
      borderRadius: BorderRadius.circular(Radii.card),
      child: _play.isSolved
          ? RoundCard(
              round: widget.round,
              title: _play.stars == CarromLesson.mostStars
                  ? words.trnPerfect
                  : words.trnSolved,
              picture: Semantics(
                label: words.trnStars(_play.stars),
                child: StarRow(
                  stars: _play.stars,
                  size: 48,
                  isNew: true,
                  isOnFelt: true,
                ),
              ),
              why: _play.stars == CarromLesson.mostStars
                  ? words.trnInShots(_play.shots.length)
                  : goal,
              isMine: true,
            )
          : RoundCard(
              round: widget.round,
              title: words.trnOut,
              why: widget.outNote,
            ),
    );
  }

  Widget _line(AppLocalizations words, CarromState state) => Consumer(
    builder: (context, ref, _) {
      ref.watch(carromAimProvider);
      final (:text, :tone) = _story(words, state);
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: FrameMetrics.of(context).pad),
        child: StatusPill(text, tone: tone),
      );
    },
  );

  CarromStory _story(AppLocalizations words, CarromState state) {
    if (_play.isDemo) return (text: words.trnWatch, tone: StatusTone.mine);
    if (_film case final film?) {
      return _hasLanded
          ? words.lessonStoryOf(film.event)
          : (text: null, tone: StatusTone.plain);
    }
    if (!_play.canShoot) return (text: null, tone: StatusTone.plain);
    if (ref.read(carromAimProvider.notifier).isBackHit(widget.table, state)) {
      return (text: words.crmBackWarn, tone: StatusTone.bad);
    }
    if (_nudge case final nudge?) {
      return (text: nudge, tone: StatusTone.warning);
    }
    if (_play.isQueenOpen) {
      return (text: words.crmCoverLine, tone: StatusTone.mine);
    }
    if (_play.last case final last? when !_play.canBeShown) {
      return words.lessonStoryOf(last);
    }
    return _play.canBeShown
        ? (text: words.trnStuck, tone: StatusTone.mine)
        : (text: words.trnGoal(_play.lesson.par), tone: StatusTone.mine);
  }
}
