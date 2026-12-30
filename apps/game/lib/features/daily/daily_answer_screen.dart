import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/life.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/daily/daily_progress.dart';
import 'package:game_night/features/daily/daily_session.dart';
import 'package:game_night/features/play/carrom/carrom_bar.dart';
import 'package:game_night/features/play/play_frame.dart';
import 'package:game_night/features/training/lesson_board.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_render/gn_game_render.dart';

/// How the shot of the day before goes in. The player can try it here as often
/// as they like, and nothing counts any more.
class DailyAnswerScreen extends ConsumerWidget {
  const DailyAnswerScreen(this.day, {super.key});

  final String day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final provider = dailyAnswerProvider(day);
    final play = ref.watch(provider);
    final session = ref.read(provider.notifier);
    final me = ref.watch(accountProvider);
    // It stays as long as this is open.
    final best = ref.watch(dailyProvider.select((daily) => daily?.last?.best));
    if (me == null) return const SizedBox.shrink();
    final lesson = play.lesson;
    final table = play.tableFor(me, ref.watch(servicesProvider).clock.now());
    final name = words.dlyName('${lesson.place}');
    final isOver = play.isSolved || play.isOut;
    GameButton button(
      String label,
      VoidCallback onPressed,
      GameButtonKind kind,
    ) => GameButton(
      label: label,
      kind: kind,
      isTight: true,
      onPressed: onPressed,
    );
    return KeepAwake(
      child: GameFrame(
        background: const CarromTable(),
        beside: carromBeside,
        bar: GameBar(
          title: words.dlyYesterday,
          subtitle: name,
          leading: GameBarButton(
            label: words.titleDaily,
            icon: const GameIcon(GameIcons.GBACK, flips: true),
            onPressed: AppNavigation.of(context).back,
          ),
          trailing: const SizedBox.square(dimension: HitTarget.button),
        ),
        chips: Row(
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
            if (best != null)
              Flexible(child: GameChip(text: words.dlyBest(best.shots))),
          ],
        ),
        players: HintStrip(words.dlyAnswerHint, icon: GameIcons.eye),
        room: RoomStrip(
          start: const [SoundSwitch(showLabel: true)],
          end: [
            if (!isOver && !play.isDemo)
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
          round: name,
          outNote: words.trnOutNote,
          onShoot: session.shoot,
          onLand: session.land,
        ),
        hud: isOver
            ? GameHud.whole(
                Row(
                  spacing: Space.x10,
                  children: [
                    Expanded(
                      child: button(
                        words.trnAgain,
                        session.again,
                        GameButtonKind.soft,
                      ),
                    ),
                    Expanded(
                      child: button(
                        words.trnShowMe,
                        session.showAnswer,
                        GameButtonKind.gold,
                      ),
                    ),
                  ],
                ),
              )
            : GameHud(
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
    );
  }
}
