import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/results/results_session.dart';
import 'package:game_night/features/tournaments/match_cup.dart';
import 'package:game_night/features/tournaments/match_start.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// Under the results of a match: back to its tournament, or the same two once
/// more when it has to be decided. [of] is null until the tournament is known.
class MatchDock extends ConsumerWidget {
  const MatchDock(this.result, this.of, {super.key});

  final GameResult result;
  final CupOfMatch? of;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final me = ref.watch(accountProvider)?.id;
    final end = of?.endFor(me, isTied: result.outcome.isTie);
    if (end == MatchEnd.replay) {
      return MatchStartDock(result.snapshot, label: words.matchReplayButton);
    }
    return ActionDock(
      child: DockButton(
        label: words.matchBackToCup,
        onPressed: () => goToCup(context, of?.tournament.code),
      ),
    );
  }
}

/// To the tournament's page from one of its matches.
class BackToCup extends StatelessWidget {
  const BackToCup(this.of, {super.key});

  final CupOfMatch of;

  @override
  Widget build(BuildContext context) => FeltPill(
    label: AppLocalizations.of(context).matchBackToCup,
    icon: const GameIcon(GameIcons.trophy),
    onPressed: () => goToCup(context, of.tournament.code),
  );
}

/// The page is usually under the match. Opened from a link it isn't.
void goToCup(BuildContext context, String? code) => AppNavigation.of(context)
    .replace(
      code == null
          ? AppScreen.tournaments.path
          : AppScreen.tournament.location(code),
    );
