import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/tournaments/tournament_copies.dart';
import 'package:game_night/features/weekly/make_weekly_sheet.dart';
import 'package:game_night/features/weekly/weekly_sheet.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/l10n/time_words.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// Whether a tournament comes back every week, for its organiser to choose
/// once it has a start time.
class WeeklyChoice extends ConsumerWidget {
  const WeeklyChoice(this.cup, {super.key});

  final Tournament cup;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final all = ref.watch(weeklyCupsProvider).value;
    if (all == null) return const SizedBox.shrink();
    final weekly = all.where((w) => w.tournamentId == cup.id).firstOrNull;
    if (weekly != null) {
      return ChosenRow.setting(
        picture: const GameIcon(GameIcons.resultAgain),
        title: words.weekEvery,
        detail: words.everyWeekAt(weekly.nextAt),
        actionLabel: words.weekSee,
        onAction: () => unawaited(showWeeklySheet(context, weekly.id)),
      );
    }
    final startsAt = cup.startsAt;
    if (startsAt == null ||
        cup.format == TournamentFormat.clubs ||
        cup.hostId != ref.watch(accountProvider)?.id) {
      return const SizedBox.shrink();
    }
    if (cup.fee > 0) return SmallNote(words.weekFree);
    return ChosenRow.setting(
      picture: const GameIcon(GameIcons.resultAgain),
      title: words.weekEvery,
      detail: words.weekOnce,
      actionLabel: words.weekMake,
      onAction: () => unawaited(showMakeWeekly(context, cup.id, startsAt)),
    );
  }
}
