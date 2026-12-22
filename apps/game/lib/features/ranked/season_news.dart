import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/ranked/ranked_copies.dart';
import 'package:game_night/features/ranked/season_words.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// Celebrates a season that ended since the player last looked, over [child].
/// The server tells each one once.
class SeasonNews extends ConsumerStatefulWidget {
  const SeasonNews({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<SeasonNews> createState() => _SeasonNewsState();
}

class _SeasonNewsState extends ConsumerState<SeasonNews> {
  @override
  void initState() {
    super.initState();
    unawaited(_ask());
  }

  Future<void> _ask() async {
    final services = ref.read(servicesProvider);
    final result = await services.seasons.news();
    if (!mounted) return;
    final ended = switch (result) {
      Ok(:final value) => value.firstOrNull,
      Err() => null,
    };
    if (ended == null) return;
    if (_isPaid(ended)) unawaited(services.progress.mine().load());
    final navigation = AppNavigation.of(context);
    final showsTable = await showCelebration<bool>(
      context,
      builder: (_) => _SeasonOver(ended),
    );
    if (mounted && (showsTable ?? false)) {
      navigation.open(AppScreen.season.location('past'));
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

bool _isPaid(SeasonResult result) =>
    result.reward.coins > 0 || result.reward.gems > 0;

class _SeasonOver extends ConsumerWidget {
  const _SeasonOver(this.ended);

  final SeasonResult ended;

  static const double _emblem = 132;
  static const double _icon = 26;

  /// Until the server's own number is there.
  static const _usualGames = 5;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final SeasonResult(:reward, :tier, :place) = ended;
    final points = '${ended.points}';
    final least = ref.watch(seasonRulesProvider).value?.minGames ?? _usualGames;
    return CelebrationMoment(
      headline: words.seasonOver(
        words.seasonMonthName(SeasonMonth.parse(ended.season)),
      ),
      art: MomentGlow(child: TierEmblem(tier.look, size: _emblem)),
      title: place == null
          ? words.tierName(tier)
          : words.seasonOverTitle('$place', words.tierName(tier)),
      subline: _isPaid(ended)
          ? words.seasonOverPaid(points)
          : ended.games < least
          ? words.seasonOverNeeds('$least', points)
          : words.seasonOverNote(points),
      rewards: [
        if (reward.coins > 0)
          RewardTile.count(
            kind: RewardKind.coins,
            icon: const CoinIcon(size: _icon),
            amount: reward.coins,
            label: words.rewardCoins,
          ),
        if (reward.gems > 0)
          RewardTile.count(
            kind: RewardKind.gems,
            icon: const GemIcon(size: _icon),
            amount: reward.gems,
            label: words.rewardGems,
          ),
      ],
      hasConfetti: _isPaid(ended),
      action: words.great,
      onAction: () => Navigator.of(context).pop(false),
      shareLabel: words.seeStandings,
      onShare: () => Navigator.of(context).pop(true),
    );
  }
}
