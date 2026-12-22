import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/reward_pop.dart';
import 'package:game_night/app/submitting.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// Takes something that waits, and shows what it was. The one way to collect
/// a reward outside of a game.
class CollectButton extends ConsumerStatefulWidget {
  const CollectButton({
    required this.title,
    required this.onCollect,
    this.label,
    this.done,
    super.key,
  });

  /// What is collected, read out with the button and shown with the reward.
  final String title;
  final Future<Result<Reward>> Function() onCollect;

  /// Instead of "Claim".
  final String? label;

  /// Shown with the reward instead of [title].
  final String? done;

  @override
  ConsumerState<CollectButton> createState() => _CollectButtonState();
}

class _CollectButtonState extends ConsumerState<CollectButton>
    with Submitting<CollectButton> {
  Future<void> _collect() async {
    final pops = ref.read(rewardPopProvider.notifier);
    final toasts = ref.read(toastsProvider.notifier);
    final title = widget.done ?? widget.title;
    var reward = const Reward();
    final isDone = await submit(() async {
      final result = await widget.onCollect();
      reward = result.valueOrNull ?? reward;
      return result;
    });
    if (isDone) {
      pops.show(title, reward);
    } else if (problem case final problem?) {
      toasts.show(problem, ToastKind.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    return GameButton(
      label: widget.label ?? words.storeClaim,
      spokenLabel: widget.label ?? words.claimThing(widget.title),
      kind: GameButtonKind.gold,
      fullWidth: true,
      isTight: true,
      onPressed: isBusy ? null : _collect,
    );
  }
}
