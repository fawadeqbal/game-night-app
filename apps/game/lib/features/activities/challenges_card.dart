import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/submitting.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/features/locker/locker_copies.dart';
import 'package:game_night/l10n/activity_words.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// Today's three challenges. One can be swapped for another a few times.
class ChallengesCard extends ConsumerStatefulWidget {
  const ChallengesCard(this.progress, {super.key});

  final Progress progress;

  @override
  ConsumerState<ChallengesCard> createState() => _ChallengesCardState();
}

class _ChallengesCardState extends ConsumerState<ChallengesCard>
    with Submitting<ChallengesCard> {
  Future<void> _swap(DailyChallenge challenge) async {
    final toasts = ref.read(toastsProvider.notifier);
    final words = AppLocalizations.of(context);
    final isDone = await submit(
      () => ref.read(servicesProvider).progress.swapChallenge(challenge.id),
    );
    if (isDone) {
      toasts.show(words.chalSwapped);
    } else if (problem case final problem?) {
      toasts.show(problem, ToastKind.error);
    }
  }

  Widget _swapButton(AppLocalizations words, DailyChallenge challenge) {
    void swap() => _swap(challenge);
    const gems = '${Progress.swapGems}';
    return switch (widget.progress.swapCost) {
      SwapCost.gems => ConfirmButton(
        key: ValueKey(challenge.id),
        label: words.chalGems(gems),
        confirmLabel: words.chalSure(gems),
        kind: GameButtonKind.secondary,
        isEnabled: !isBusy,
        onConfirmed: swap,
      ),
      final cost => GameButton(
        label: cost == SwapCost.free ? words.chalFree : words.chalItem,
        kind: GameButtonKind.secondary,
        onPressed: isBusy ? null : swap,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final progress = widget.progress;
    final gems = ref.watch(pricesProvider).value?.allChallengesGems ?? 0;
    return GameCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x12,
        children: [
          SectionTitle(
            words.chalTitle,
            count: words.chalSwapsLeft(progress.swapsLeft),
          ),
          for (final challenge in progress.challenges) _line(words, challenge),
          if (gems > 0) SmallNote(words.chalFinish(gems)),
        ],
      ),
    );
  }

  Widget _line(AppLocalizations words, DailyChallenge challenge) {
    final (emoji, title) = words.challenge(challenge.id);
    final DailyChallenge(:done, :goal) = challenge;
    return ChallengeLine(
      emoji: emoji,
      title: title,
      share: done ? 1 : challenge.progress / goal,
      status: done ? words.chalDone : '${challenge.progress}/$goal',
      reward: words.chalXp('${challenge.xp}'),
      action: done || widget.progress.swapsLeft == 0
          ? null
          : _swapButton(words, challenge),
    );
  }
}
