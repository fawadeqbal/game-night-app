import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/features/shell/closed_screens.dart';
import 'package:game_night/features/tournaments/match_dock.dart';
import 'package:game_night/l10n/failure_words.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';

/// Finds the room of a tournament match, to watch it there.
class WatchScreen extends ConsumerStatefulWidget {
  const WatchScreen(this.matchId, {super.key});

  final String matchId;

  @override
  ConsumerState<WatchScreen> createState() => _WatchScreenState();
}

class _WatchScreenState extends ConsumerState<WatchScreen> {
  Failure? _failure;

  @override
  void initState() {
    super.initState();
    unawaited(Future.microtask(_find));
  }

  Future<void> _find() async {
    if (_failure != null) setState(() => _failure = null);
    final cups = ref.read(servicesProvider).tournaments;
    final room = await cups.openRoom(widget.matchId);
    if (room case Ok(value: final code?)) {
      if (mounted) {
        AppNavigation.of(context)
            .replace(AppScreen.room.location(code), isSeamless: true);
      }
      return;
    }
    // Not there yet, or over: its tournament says which.
    final cup = await cups.ofMatch(widget.matchId);
    if (!mounted) return;
    final failure = room.failureOrNull ?? cup.failureOrNull;
    if (failure != null) return setState(() => _failure = failure);
    final words = AppLocalizations.of(context);
    final code = cup.valueOrNull?.tournament.code;
    ref
        .read(toastsProvider.notifier)
        .show(code == null ? words.matchNotFound : words.matchNotStarted);
    goToCup(context, code);
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    if (_failure case final failure?) {
      return ClosedScreen(
        bar: words.titleTournament,
        title: words.somethingWrong,
        body: words.problem(failure),
        buttons: [
          GameButton(
            label: words.tryAgain,
            kind: GameButtonKind.gold,
            onPressed: () => unawaited(_find()),
          ),
        ],
      );
    }
    return GamePage(
      title: words.titleTournament,
      onBack: AppNavigation.of(context).back,
      centered: true,
      child: LoadingDie(words.matchFinding),
    );
  }
}
