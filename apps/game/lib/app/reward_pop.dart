import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/feel.dart';
import 'package:game_night/app/reward_view.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

typedef RewardNews = ({String title, Reward reward});

/// What was just collected or bought, for a moment over the screen.
final rewardPopProvider = NotifierProvider<RewardPops, RewardNews?>(
  RewardPops.new,
);

final class RewardPops extends Notifier<RewardNews?> {
  static const _time = Duration(milliseconds: 2100);

  Timer? _hiding;

  @override
  RewardNews? build() {
    ref.onDispose(() => _hiding?.cancel());
    return null;
  }

  void show(String title, Reward reward) {
    ref.read(buzzProvider)(BuzzKind.heavy);
    state = (title: title, reward: reward);
    _hiding?.cancel();
    _hiding = Timer(_time, () => state = null);
  }
}

/// Shows it above [child]. Taps go through to what is under it.
class RewardPopHost extends ConsumerWidget {
  const RewardPopHost({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final news = ref.watch(rewardPopProvider);
    return Stack(
      children: [
        child,
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedSwitcher(
              duration: Motion.of(context).fade,
              child: news == null
                  ? const SizedBox.shrink()
                  : RewardPop(
                      key: ObjectKey(news),
                      title: news.title,
                      rewards: news.reward == const Reward()
                          ? null
                          : RewardView(news.reward, isCentered: true),
                    ),
            ),
          ),
        ),
      ],
    );
  }
}
