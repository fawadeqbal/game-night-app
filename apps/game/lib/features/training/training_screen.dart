import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/live.dart';
import 'package:game_night/features/training/training_progress.dart';
import 'package:game_night/features/training/training_words.dart';
import 'package:game_night/features/wallet/wallet_action.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// The training: every stage with its challenges, their stars and the prize.
class TrainingScreen extends ConsumerWidget {
  const TrainingScreen({super.key});

  static const _stages = 3;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final navigation = AppNavigation.of(context);
    final training = ref.watch(trainingProvider);
    final next = training.next;
    void play(CarromLesson lesson) =>
        navigation.open(AppScreen.training.location(lesson.id));
    final detail = next == null
        ? null
        : '${words.trnChallengeNumber('${next.place}')} · '
              '${words.nameOf(next)}';
    return GamePage(
      title: words.titleTraining,
      onBack: navigation.back,
      actions: const [WalletAction()],
      maxWidth: GamePage.mid,
      dock: next == null
          ? null
          : ActionDock(
              child: DockButton(
                label: training.stars.isEmpty
                    ? words.trnStart
                    : words.trnContinue,
                detail: Text(detail!),
                detailLabel: detail,
                onPressed: () => play(next),
              ),
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x14,
        children: [
          FeltNote(words.trnAbout),
          for (var stage = 1; stage <= _stages; stage++)
            training.isOpen(stage)
                ? _Stage(stage, training, next: next, onPlay: play)
                : _Locked(stage, training),
        ],
      ),
    );
  }
}

class _Stage extends ConsumerWidget {
  const _Stage(
    this.stage,
    this.training, {
    required this.next,
    required this.onPlay,
  });

  final int stage;
  final Training training;
  final CarromLesson? next;
  final ValueChanged<CarromLesson> onPlay;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final lessons = CarromLessons.of(stage);
    final (name, about) = words.stageOf(stage);
    final stars = training.starsIn(stage);
    final most = lessons.length * CarromLesson.mostStars;
    final coins = training.prizeOf(stage) ?? 0;
    final amount = CoinText.amount(coins);
    final String? prize;
    if (training.paid.containsKey(stage)) {
      prize = words.trnPrizeGiven(amount);
    } else if (coins == 0) {
      prize = null;
    } else if (training.isOwed(stage) && !ref.watch(isOnlineProvider)) {
      prize = words.trnPrizeWaits(amount);
    } else {
      prize = words.trnPrize(lessons.length, amount);
    }
    return StageCard(
      title: name,
      about: about,
      figure: '$stars/$most',
      figureLabel: words.trnStarsOf(stars, most),
      progress: stars / most,
      prize: prize == null ? null : CoinText(prize),
      tiles: [
        for (final lesson in lessons)
          LessonTile(
            number: lesson.place,
            stars: training.stars[lesson.id] ?? 0,
            label: [
              words.trnChallengeNumber('${lesson.place}'),
              words.nameOf(lesson),
              words.trnStars(training.stars[lesson.id] ?? 0),
            ].join(', '),
            isNext: lesson.id == next?.id,
            onPressed: () => onPlay(lesson),
          ),
      ],
    );
  }
}

/// A stage that opens with stars from the one before.
class _Locked extends StatelessWidget {
  const _Locked(this.stage, this.training);

  final int stage;
  final Training training;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final (name, about) = words.stageOf(stage);
    final (before, _) = words.stageOf(stage - 1);
    return StageCard(
      title: name,
      about: about,
      isLocked: true,
      prize: Text(words.trnOpens(training.starsToOpen(stage), before)),
    );
  }
}
