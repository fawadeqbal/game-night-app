import 'package:flutter/widgets.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/l10n/look_words.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// What something pays: coins, gems, items and a look.
class RewardView extends StatelessWidget {
  const RewardView(
    this.reward, {
    this.isOnDark = false,
    this.isCentered = false,
    super.key,
  });

  final Reward reward;
  final bool isOnDark;
  final bool isCentered;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final Reward(:money, :items, :look) = reward;
    return RewardChips(
      spokenLabel: words.spokenPrize(reward),
      coins: money.coins,
      gems: money.gems,
      items: [
        for (final MapEntry(key: id, value: count) in items.entries)
          (words.thing(id).$1, count),
      ],
      look: look == null ? null : words.nameOfLook(look),
      isOnDark: isOnDark,
      isCentered: isCentered,
    );
  }
}
