import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/features/training/training_progress.dart';
import 'package:game_night/features/training/training_words.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// The way to the training from a page that sets up a game of Carrom.
class TrainingCard extends ConsumerWidget {
  const TrainingCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final training = ref.watch(trainingProvider);
    final stage = training.next?.stage ?? 1;
    final (name, _) = words.stageOf(stage);
    final most = CarromLessons.of(stage).length * CarromLesson.mostStars;
    return NavCard(
      icon: GameIcons.star,
      title: words.titleTraining,
      detail: training.stars.isEmpty
          ? words.trnCardNew
          : '$name · ${words.trnStarsOf(training.starsIn(stage), most)}',
      onPressed: () => AppNavigation.of(context).open(AppScreen.training.path),
    );
  }
}

/// The same where there is little room.
class TrainingPill extends StatelessWidget {
  const TrainingPill({super.key});

  @override
  Widget build(BuildContext context) => FeltPill(
    label: AppLocalizations.of(context).titleTraining,
    icon: const GameIcon(GameIcons.star),
    onPressed: () => AppNavigation.of(context).open(AppScreen.training.path),
  );
}
