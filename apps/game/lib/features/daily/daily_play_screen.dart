import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/life.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/daily/daily_progress.dart';
import 'package:game_night/features/daily/daily_sender.dart';
import 'package:game_night/features/daily/daily_session.dart';
import 'package:game_night/features/play/carrom/carrom_bar.dart';
import 'package:game_night/features/play/play_frame.dart';
import 'package:game_night/features/rules/how_to_play.dart';
import 'package:game_night/features/training/lesson_board.dart';
import 'package:game_night/features/training/lesson_session.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/gn_game_render.dart';

/// A try at the day's shot, on the board of a real game.
class DailyPlayScreen extends ConsumerWidget {
  const DailyPlayScreen(this.day, {super.key});

  final String day;

  void _send(WidgetRef ref) =>
      unawaited(ref.read(dailySenderProvider.notifier).send());

  /// Asks first, because the try counts.
  Future<void> _startOver(BuildContext context, WidgetRef ref) async {
    final words = AppLocalizations.of(context);
    final session = ref.read(dailyPlayProvider(day).notifier);
    final isSure = await showConfirmSheet(
      context,
      title: words.dlyOverTitle,
      body: words.dlyOverBody,
      action: words.dlyOver,
      cancel: words.dlyKeep,
    );
    if (!isSure || !context.mounted) return;
    session.again();
    _send(ref);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final provider = dailyPlayProvider(day);
    final play = ref.watch(provider);
    final session = ref.read(provider.notifier);
    final me = ref.watch(accountProvider);
    // It is told once it is seen, so the coins come after it.
    ref.listen(provider.select((play) => play.isSolved || play.isOut), (
      _,
      isOver,
    ) {
      if (isOver) _send(ref);
    });
    if (me == null) return const SizedBox.shrink();
    final lesson = play.lesson;
    final table = play.tableFor(me, ref.watch(servicesProvider).clock.now());
    final isOver = play.isSolved || play.isOut;
    final left = DailyShots.mostTries - session.attempt;
    final name = words.dlyName('${lesson.place}');
    return KeepAwake(
      child: Confetti(
        isOn: play.isSolved && play.stars == CarromLesson.mostStars,
        child: GameFrame(
          background: const CarromTable(),
          beside: carromBeside,
          bar: GameBar(
            title: name,
            subtitle: words.dlyTryOf(
              '${session.attempt}',
              '${DailyShots.mostTries}',
            ),
            leading: GameBarButton(
              label: words.titleDaily,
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
          players: HintStrip(
            lesson.hasQueen ? words.dlyHintQueen : words.dlyHint,
          ),
          room: const RoomStrip(start: [SoundSwitch(showLabel: true)]),
          board: LessonBoard(
            play,
            table: table,
            round: name,
            outNote: left > 0 ? words.dlyTriesMore(left) : words.dlyLastOut,
            onShoot: session.shoot,
            onLand: session.land,
          ),
          hud: isOver
              ? GameHud.whole(_After(play, day: day))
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
                  right: left > 0 && play.shots.isNotEmpty
                      ? GameBarButton(
                          label: words.dlyOver,
                          icon: const GameIcon(GameIcons.playRedo),
                          inHud: true,
                          onPressed: play.canShoot
                              ? () => unawaited(_startOver(context, ref))
                              : null,
                        )
                      : const SizedBox.square(dimension: HitTarget.button),
                ),
        ),
      ),
    );
  }
}

/// What three stars take, and the best so far, or that the queen has to be
/// covered.
class _Chips extends ConsumerWidget {
  const _Chips(this.play);

  final LessonPlay play;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final best = ref.watch(dailyProvider.select((daily) => daily?.best));
    return Row(
      spacing: Space.x6,
      children: [
        Flexible(
          child: GameChip(
            text: words.trnThreeStars(play.lesson.par),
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
        else if (best != null)
          Flexible(child: GameChip(text: words.dlyBest(best.shots))),
      ],
    );
  }
}

/// What to do after a try.
class _After extends ConsumerWidget {
  const _After(this.play, {required this.day});

  final LessonPlay play;
  final String day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final session = ref.read(dailyPlayProvider(day).notifier);
    // Nothing is better than one shot.
    final canGoOn =
        session.attempt < DailyShots.mostTries &&
        !(play.isSolved && play.shots.length == 1);
    Widget button(
      String label,
      VoidCallback onPressed, {
      required bool isMain,
    }) => Expanded(
      flex: isMain ? 2 : 1,
      child: GameButton(
        label: label,
        kind: isMain ? GameButtonKind.gold : GameButtonKind.soft,
        isTight: true,
        onPressed: onPressed,
      ),
    );
    return Row(
      spacing: Space.x10,
      children: [
        if (canGoOn)
          button(words.trnAgain, session.again, isMain: !play.isSolved),
        button(
          words.dlyToBoard,
          () => AppNavigation.of(context).open(AppScreen.dailyShot.path),
          isMain: play.isSolved || !canGoOn,
        ),
      ],
    );
  }
}
