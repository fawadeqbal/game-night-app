import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/live.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/l10n/failure_words.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:material_ui/material_ui.dart';

/// What the player can step back into. What was there stays while it is asked
/// again, so nothing jumps.
final ongoingProvider = AsyncNotifierProvider<OngoingNotifier, List<Ongoing>>(
  OngoingNotifier.new,
);

final class OngoingNotifier extends AsyncNotifier<List<Ongoing>> {
  @override
  Future<List<Ongoing>> build() async {
    ref.watch(accountProvider.select((account) => account?.id));
    // Nothing online can be stepped into without a connection.
    if (!ref.watch(isOnlineProvider)) return const [];
    final result = await ref.watch(servicesProvider).ongoing.now();
    return result.fold((found) => found, (_) => state.value ?? const []);
  }

  /// Ends a search. It goes at once, and comes back if that failed.
  Future<Failure?> cancel(OngoingRoom search) async {
    final before = state.value ?? const [];
    state = AsyncData([
      for (final item in before)
        if (item != search) item,
    ]);
    final result = await ref.read(servicesProvider).rooms.leave(search.id);
    if (!ref.mounted) return null;
    return result.fold((_) => null, (failure) {
      state = AsyncData(before);
      return failure;
    });
  }
}

/// The game to go on with, and matches to watch.
class OngoingCards extends ConsumerStatefulWidget {
  const OngoingCards({super.key});

  @override
  ConsumerState<OngoingCards> createState() => _OngoingCardsState();
}

class _OngoingCardsState extends ConsumerState<OngoingCards> {
  bool _isShown = true;

  /// Coming back to home from another screen asks again.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final isShown = ModalRoute.isCurrentOf(context) ?? true;
    if (isShown && !_isShown) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => mounted ? ref.invalidate(ongoingProvider) : null,
      );
    }
    _isShown = isShown;
  }

  Future<void> _cancel(OngoingRoom search) async {
    final words = AppLocalizations.of(context);
    final toasts = ref.read(toastsProvider.notifier);
    final failure = await ref.read(ongoingProvider.notifier).cancel(search);
    failure == null
        ? toasts.show(words.searchCancelled)
        : toasts.show(words.problem(failure), ToastKind.error);
  }

  @override
  Widget build(BuildContext context) {
    final going = ref.watch(ongoingProvider).value ?? const [];
    return going.isEmpty
        ? const SizedBox.shrink()
        : Column(
            spacing: Space.x10,
            children: [for (final item in going) _card(item)],
          );
  }

  Widget _card(Ongoing item) {
    final words = AppLocalizations.of(context);
    void open(AppScreen screen, String what) =>
        AppNavigation.of(context).open(screen.location(what));
    switch (item) {
      case OngoingRoom(:final code, :final name, :final status, :final kind):
        final isSearch =
            status == RoomStatus.lobby &&
            (kind == RoomKind.quick || kind == RoomKind.ranked);
        return ContinueCard(
          kind: ContinueKind.room,
          caption: isSearch
              ? words.lookingForPlayer
              : status == RoomStatus.playing
              ? words.gameInProgress
              : words.waitingInLobby,
          title: name,
          action: isSearch ? words.open : words.continueLabel,
          onPressed: () => open(AppScreen.room, code),
          onCancel: isSearch ? () => _cancel(item) : null,
          cancelLabel: words.cancelSearch,
        );
      case OngoingMatch(:final tournamentCode, :final stage, :final isStarted):
        final name = words.stage(stage);
        return ContinueCard(
          kind: ContinueKind.cup,
          caption: isStarted ? words.matchOn(name) : words.matchReady(name),
          title: stage.tournament,
          action: words.play,
          onPressed: () => open(AppScreen.tournament, tournamentCode),
        );
      case OngoingWatch(
        :final matchId,
        :final stage,
        :final first,
        :final second,
      ):
        return ContinueCard(
          kind: ContinueKind.live,
          caption: words.liveNow(stage.tournament, words.stage(stage)),
          title: words.versus(first, second),
          action: words.watch,
          onPressed: () => open(AppScreen.watch, matchId),
        );
    }
  }
}

extension StageWords on AppLocalizations {
  /// Such as "semi-final" or "matchday 3".
  String stage(MatchStage stage) => switch (stage.roundsLeft) {
    null => stageMatchday(stage.round),
    0 => stageFinal,
    1 => stageSemi,
    2 => stageQuarter,
    _ => stageRound(stage.round),
  };
}
