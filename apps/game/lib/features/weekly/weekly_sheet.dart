import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/player_avatar.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/submitting.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/features/tournaments/tournament_copies.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/l10n/time_words.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// A weekly cup: when, by whom, who won, and its organiser's switches.
Future<void> showWeeklySheet(BuildContext context, String id) =>
    showGameSheet(context, builder: (_) => _WeeklySheet(id, context));

class _WeeklySheet extends ConsumerStatefulWidget {
  const _WeeklySheet(this.id, this.page);

  final String id;
  final BuildContext page;

  @override
  ConsumerState<_WeeklySheet> createState() => _WeeklySheetState();
}

class _WeeklySheetState extends ConsumerState<_WeeklySheet>
    with Submitting<_WeeklySheet> {
  WeeklyCupsRepository get _cups => ref.read(servicesProvider).weeklyCups;

  Future<void> _stop() async {
    final words = AppLocalizations.of(context);
    final toasts = ref.read(toastsProvider.notifier);
    if (!await submit(() => _cups.stop(widget.id)) || !mounted) return;
    Navigator.of(context).pop();
    toasts.show(words.weekStopped);
  }

  void _change(Future<Result<void>> Function() ask) => unawaited(submit(ask));

  void _open(String address) {
    Navigator.of(context).pop();
    if (widget.page.mounted) AppNavigation.of(widget.page).open(address);
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final weekly = ref
        .watch(weeklyCupsProvider)
        .value
        ?.where((cup) => cup.id == widget.id)
        .firstOrNull;
    // Gone on another phone, or on its way out here.
    if (weekly == null) return const SizedBox.shrink();
    final WeeklyCup(:nextAt, :isOn, :code, :clubName, :champions) = weekly;
    final isHost = weekly.hostId == ref.watch(accountProvider)?.id;
    return GameSheet(
      title: weekly.name,
      onClose: Navigator.of(context).pop,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x12,
        children: [
          IconNote(
            icon: const GameIcon(GameIcons.clock),
            text: [
              words.everyWeekAt(nextAt),
              if (isOn) words.weekNext(words.weekdayAndTime(nextAt)),
              if (!isHost) words.weekBy(weekly.hostName),
              if (clubName != null) words.weekForClub(clubName),
            ].join('\n'),
          ),
          if (!isOn) Notice(isHost ? words.weekPausedBody : words.weekPaused),
          if (code != null)
            GameButton(
              label: words.weekOpen,
              kind: GameButtonKind.gold,
              onPressed: () => _open(AppScreen.tournament.location(code)),
            ),
          SectionTitle(words.weekChampions),
          if (champions.isEmpty) SmallNote(words.weekNoChampions),
          for (final champion in champions)
            PlayerRow(
              key: ValueKey(champion.tournamentId),
              avatar: PlayerAvatar(
                userId: champion.userId ?? '',
                name: champion.name,
              ),
              name: champion.name,
              detail: words.dateOf(champion.at),
              trailing: const GameIcon(
                GameIcons.trophy,
                color: GameColors.gold,
              ),
            ),
          if (problem case final problem?) Notice(problem),
          if (isHost) ...[
            GameButton(
              label: isOn ? words.weekPause : words.weekResume,
              kind: isOn ? GameButtonKind.soft : GameButtonKind.gold,
              onPressed: isBusy
                  ? null
                  : () => _change(() => _cups.setOn(weekly.id, isOn: !isOn)),
            ),
            ConfirmButton(
              label: words.weekStop,
              confirmLabel: words.weekStopSure,
              isEnabled: !isBusy,
              onConfirmed: () => unawaited(_stop()),
            ),
          ] else
            ChoiceField(
              label: words.weekInvites,
              value: weekly.isInvited,
              options: {true: words.on, false: words.off},
              onChanged: (isInvited) => _change(
                () => _cups.setInvited(weekly.id, isInvited: isInvited),
              ),
            ),
        ],
      ),
    );
  }
}
