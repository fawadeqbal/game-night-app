import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/daily/daily_progress.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_render/gn_game_render.dart';

/// The way to the Daily Shot at the top of Home, on days that have one.
class HomeDailyShot extends ConsumerWidget {
  const HomeDailyShot({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(configProvider).has(AppScreen.dailyShot.feature!)) {
      return const SizedBox.shrink();
    }
    final daily = ref.watch(dailyProvider);
    if (daily == null || daily.today == null) return const SizedBox.shrink();
    final words = AppLocalizations.of(context);
    final best = daily.best;
    return ShotCard(
      picture: const CarromStrikerPicture(),
      title: words.titleDaily,
      detail: switch (best) {
        final best? => words.trnInShots(best.shots),
        null when daily.tries.isEmpty => words.dlyCardNew,
        null => words.dlyTriesLeft(daily.triesLeft),
      },
      stars: best?.stars,
      starsLabel: best == null ? null : words.trnStars(best.stars),
      action: best == null && daily.canPlay ? words.play : words.dlyBoard,
      isWaiting: best == null && daily.canPlay,
      onPressed: () =>
          AppNavigation.of(context).open(AppScreen.dailyShot.path),
    );
  }
}
