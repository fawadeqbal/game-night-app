import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// How a match looks on the steps before and after it: the table's own
/// colours, or those of its kind when no coins are in it.
@immutable
final class MatchLook {
  const MatchLook._({
    required this.colors,
    required this.name,
    required this.tagline,
    required this.icon,
    this.tier = 0,
  });

  factory MatchLook.of(
    WidgetRef ref,
    AppLocalizations words, {
    required RoomKind kind,
    required int stake,
  }) {
    if (kind == RoomKind.ranked) {
      return MatchLook._(
        colors: LitCard.ranked,
        name: words.titleRanked,
        tagline: words.rankedWin,
        icon: '🏅',
      );
    }
    if (stake == 0) {
      return MatchLook._(
        colors: LitCard.friendly,
        name: words.freeTable,
        tagline: words.freeTableWin,
        icon: '🤝',
      );
    }
    final config = ref.watch(configProvider);
    final look = config.lookOf(stake);
    return MatchLook._(
      colors: (light: Color(look.light), dark: Color(look.dark)),
      name: look.name,
      tagline: look.tagline,
      icon: look.icon,
      tier: config.tierOf(stake),
    );
  }

  final StepColors colors;
  final String name;
  final String tagline;
  final String icon;
  final int tier;

  bool get isGrand => tier >= CoinTableArt.grandTier;
}
