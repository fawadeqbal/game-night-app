import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/life.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/play/carrom/carrom_bar.dart';
import 'package:game_night/features/play/play_frame.dart';
import 'package:game_night/features/rules/how_to_play.dart';
import 'package:game_night/features/training/lesson_board.dart';
import 'package:game_night/features/training/lesson_session.dart';
import 'package:game_night/features/training/training_progress.dart';
import 'package:game_night/features/training/training_words.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/gn_game_render.dart';

/// One challenge, on the board of a real game.
class LessonScreen extends ConsumerWidget {
  const LessonScreen(this.id, {super.key});

  final String id;

  /// How far ahead the line of the shot is drawn, by stage: all the way for a
  /// beginner, then a part of it, and at last hardly any.
  static const _aimReach = <int, double>{2: 360, 3: 120};

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final play = ref.watch(lessonPlayProvider(id));
    final session = ref.read(lessonPlayProvider(id).notifier);
    final me = ref.watch(accountProvider);
    // A solved one is told once it is seen, so the prize comes after it.
    ref.listen(lessonPlayProvider(id).select((play) => play.isSolved), (
      _,
      isSolved,
    ) {
      if (isSolved) {
        unawaited(ref.read(trainingSenderProvider.notifier).send());
      }
    });
    if (me == null) return const SizedBox.shrink();
    final lesson = play.lesson;
    final table = play.tableFor(me, ref.watch(servicesProvider).clock.now());
    final (stage, _) = words.stageOf(lesson.stage);
    final many = CarromLessons.of(lesson.stage).length;
    final isOver = play.isSolved || play.isOut;
    return KeepAwake(
      child: Confetti(
        isOn: play.isSolved && play.stars == CarromLesson.mostStars,
        child: GameFrame(
          background: const CarromTable(),
          beside: carromBeside,
          bar: GameBar(
            title: words.nameOf(lesson),
            subtitle: '$stage · ${words.trnPlace(lesson.place, many)}',
            leading: GameBarButton(
              label: words.titleTraining,
              icon: const GameIcon(GameIcons.GBACK, flips: true),
              onPressed: AppNavigation.of(context).back,
            ),
            trailing: GameBarButton(
              label: words.titleRules,
              icon: const GameIcon(GameIcons.help),
              onPressed: () =>
                  unawaited(showHowToSheet(context, const CarromRules())),
            ),
          ),
          chips: _Chips(play),
          players: HintStrip(words.hintOf(lesson)),
          room: RoomStrip(
            start: const [SoundSwitch(showLabel: true)],
            end: [
              if (play.canBeShown && !isOver)
                RoomStripButton(
                  icon: GameIcons.eye,
                  label: words.trnShowMe,
                  showLabel: true,
                  tone: StripTone.live,
                  onPressed: session.showAnswer,
                ),
            ],
          ),
          board: LessonBoard(
            play,
            table: table,
            round: words.trnChallengeNumber('${lesson.place}'),
            outNote: words.trnOutNote,
            onShoot: session.shoot,
            onLand: session.land,
            aimReach: _aimReach[lesson.stage],
          ),
          hud: isOver
              ? GameHud.whole(_After(play))
              : GameHud(
                  // Large letters get no more room than the bar has.
                  left: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: BarFigure(
                      figure: '${play.shotsLeft}',
                      label: words.trnShotsLeft(play.shotsLeft),
                    ),
                  ),
                  center: CarromCenter(table),
                  right: GameBarButton(
                    label: words.trnAgain,
                    icon: const GameIcon(GameIcons.playRedo),
                    inHud: true,
                    onPressed: session.again,
                  ),
                ),
        ),
      ),
    );
  }
}

/// What three stars take, and the most the player got here, or that the queen
/// has to be covered.
class _Chips extends ConsumerWidget {
  const _Chips(this.play);

  final LessonPlay play;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final lesson = play.lesson;
    final best = ref.watch(
      trainingProvider.select((training) => training.stars[lesson.id] ?? 0),
    );
    return Row(
      spacing: Space.x6,
      children: [
        Flexible(
          child: GameChip(
            text: words.trnThreeStars(lesson.par),
            picture: const GameIcon(
              GameIcons.star,
              size: 16,
              color: GameColors.gold,
            ),
          ),
        ),
        if (play.isQueenOpen)
          Flexible(
            child: GameChip(
              text: words.crmQueenCover,
              picture: const CarromDisc(CarromColor.queen),
              isUrgent: true,
            ),
          )
        else if (best > 0)
          Flexible(child: GameChip(text: words.trnBest(best))),
      ],
    );
  }
}

/// The two things to do after a try.
class _After extends ConsumerWidget {
  const _After(this.play);

  final LessonPlay play;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final navigation = AppNavigation.of(context);
    final lesson = play.lesson;
    final session = ref.read(lessonPlayProvider(lesson.id).notifier);
    const all = CarromLessons.all;
    final after = all.elementAtOrNull(all.indexOf(lesson) + 1);
    final isOpen =
        after != null &&
        ref.watch(
          trainingProvider.select((training) => training.isOpen(after.stage)),
        );
    final next = isOpen ? after : null;
    GameButton button(
      String label,
      VoidCallback onPressed, {
      bool isMain = false,
    }) => GameButton(
      label: label,
      kind: isMain ? GameButtonKind.gold : GameButtonKind.soft,
      isTight: true,
      onPressed: onPressed,
    );
    return HudActions(
      play.isSolved
          ? [
              (button: button(words.trnAgain, session.again), isMain: false),
              (
                isMain: true,
                button: next == null
                    ? button(words.trnFinish, navigation.back, isMain: true)
                    : button(
                        words.trnNext,
                        () => navigation.replace(
                          AppScreen.training.location(next.id),
                          isSeamless: true,
                        ),
                        isMain: true,
                      ),
              ),
            ]
          : [
              if (play.canBeShown)
                (
                  button: button(words.trnShowMe, session.showAnswer),
                  isMain: false,
                ),
              (
                button: button(words.trnAgain, session.again, isMain: true),
                isMain: true,
              ),
            ],
    );
  }
}
