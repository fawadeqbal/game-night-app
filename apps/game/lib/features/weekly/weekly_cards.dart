import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:game_night/features/weekly/weekly_sheet.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/l10n/time_words.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// The cups that come back every week.
class WeeklyCards extends StatelessWidget {
  const WeeklyCards(this.cups, {super.key});

  final List<WeeklyCup> cups;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.x12,
      children: [
        FeltHeading(words.weekEvery, count: cups.length),
        for (final cup in cups)
          PlayCard(
            key: ValueKey(cup.id),
            kind: PlayCardKind.calendar,
            emoji: '🏆',
            title: cup.name,
            detail: cup.isOn ? words.everyWeekAt(cup.nextAt) : words.weekPaused,
            action: words.weekSee,
            isReady: false,
            onPressed: () => unawaited(showWeeklySheet(context, cup.id)),
          ),
      ],
    );
  }
}
