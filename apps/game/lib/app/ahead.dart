import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/live.dart';
import 'package:game_night/app/services.dart';

/// Gets what the pages behind home show, one after another once home is there,
/// so that each opens with its content the first time too. What this phone has
/// a copy of already is left to the page, which asks when it opens.
final aheadProvider = Provider<void>((ref) {
  final player = ref.watch(accountProvider.select((account) => account?.id));
  final isReady =
      ref.watch(isOnlineProvider) &&
      ref.watch(progressProvider.select((progress) => progress.value != null));
  if (player == null || !isReady) return;
  final services = ref.watch(servicesProvider);
  var isOver = false;
  ref.onDispose(() => isOver = true);
  unawaited(() async {
    for (final kept in [
      services.store.store(),
      services.rewards.activities(),
      services.store.prices(),
      services.profile.player(player),
      services.profile.standing(player),
      services.rewards.stash(),
    ]) {
      if (isOver) return;
      if (kept.atHand == null) await kept.load();
    }
  }());
});
