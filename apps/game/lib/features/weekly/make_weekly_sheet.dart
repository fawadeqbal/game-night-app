import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/submitting.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/features/clubs/club_copies.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/l10n/time_words.dart';
import 'package:gn_design_system/gn_design_system.dart';

/// What playing every week means, before it does.
Future<void> showMakeWeekly(
  BuildContext context,
  String tournamentId,
  DateTime startsAt,
) =>
    showGameSheet(context, builder: (_) => _MakeWeekly(tournamentId, startsAt));

class _MakeWeekly extends ConsumerStatefulWidget {
  const _MakeWeekly(this.tournamentId, this.startsAt);

  final String tournamentId;
  final DateTime startsAt;

  @override
  ConsumerState<_MakeWeekly> createState() => _MakeWeeklyState();
}

class _MakeWeeklyState extends ConsumerState<_MakeWeekly>
    with Submitting<_MakeWeekly> {
  bool _isForClub = false;

  Future<void> _make() async {
    final words = AppLocalizations.of(context);
    final toasts = ref.read(toastsProvider.notifier);
    final Services(:weeklyCups, :timeZone) = ref.read(servicesProvider);
    final isMade = await submit(
      () async => weeklyCups.make(
        widget.tournamentId,
        zone: await timeZone(),
        wholeClub: _isForClub,
      ),
    );
    if (!isMade || !mounted) return;
    Navigator.of(context).pop();
    toasts.show(words.weekMade, ToastKind.ok);
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final startsAt = widget.startsAt;
    final club = ref.watch(clubProvider(null)).value;
    return GameSheet(
      title: words.weekAsk,
      onClose: Navigator.of(context).pop,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x12,
        children: [
          Lead(
            words.weekAskBody(
              words.weekdayOf(startsAt),
              words.timeOfDay(startsAt),
            ),
          ),
          if (club != null && club.ownerId == ref.watch(accountProvider)?.id)
            ChoiceField(
              label: words.weekClub,
              value: _isForClub,
              options: {true: words.on, false: words.off},
              onChanged: (isOn) => setState(() => _isForClub = isOn),
            ),
          if (problem case final problem?) Notice(problem),
          GameButton(
            label: words.weekStart,
            kind: GameButtonKind.gold,
            busyLabel: isBusy ? words.pleaseWait : null,
            onPressed: () => unawaited(_make()),
          ),
        ],
      ),
    );
  }
}
