import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/reward_pop.dart';
import 'package:game_night/features/training/training_progress.dart';
import 'package:game_night/features/training/training_words.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_domain/gn_domain.dart';

/// Tells the server what was solved without a connection, and shows the prize
/// of a stage wherever the player is by then.
class TrainingHost extends ConsumerWidget {
  const TrainingHost({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(trainingSenderProvider, (before, prize) {
      if (prize == null || prize.number == before?.number) return;
      final words = AppLocalizations.of(context);
      final (stage, _) = words.stageOf(prize.stage);
      ref
          .read(rewardPopProvider.notifier)
          .show(
            words.trnStageDone(stage),
            Reward(money: Money(coins: prize.coins)),
          );
    });
    return child;
  }
}
