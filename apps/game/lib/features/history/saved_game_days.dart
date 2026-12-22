import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/history/saved_game_row.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/l10n/time_words.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// Finished games by the day they were played, each day on a card of its own.
class SavedGameDays extends ConsumerWidget {
  const SavedGameDays(this.shown, {this.isOnCard = false, super.key});

  final GameHistory shown;

  /// In a sheet, which is a card already.
  final bool isOnCard;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final now = ref.watch(servicesProvider).clock.now();
    final days = <String, List<(GameRecord, GameOutcome)>>{};
    for (final game in shown.games) {
      (days[words.dayName(game.$1.finishedAt, now)] ??= []).add(game);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.x14,
      children: [
        for (final MapEntry(key: day, value: games) in days.entries)
          if (Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: Space.x8,
                children: [
                  if (isOnCard) ListHeading(day) else SectionTitle(day),
                  for (final (record, outcome) in games)
                    SavedGameRow(record, outcome, key: ValueKey(record.id)),
                ],
              )
              case final games)
            KeyedSubtree(
              key: ValueKey(day),
              child: isOnCard ? games : GameCard(child: games),
            ),
      ],
    );
  }
}
