import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/instant.dart';
import 'package:game_night/app/live.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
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
  Future<bool> cancel(OngoingRoom search) => ref
      .read(instantProvider.notifier)
      .change(_ending(search), true, () async {
        final result = await ref.read(servicesProvider).rooms.leave(search.id);
        if (result.isOk && ref.mounted) {
          state = AsyncData([
            for (final item in state.value ?? const <Ongoing>[])
              if (item != search) item,
          ]);
        }
        return result;
      });
}

Object _ending(OngoingRoom search) => ('end search', search.id);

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
    if (await ref.read(ongoingProvider.notifier).cancel(search)) {
      toasts.show(words.searchCancelled);
    }
  }

  @override
  Widget build(BuildContext context) {
    final going = [
      for (final item in ref.watch(ongoingProvider).value ?? <Ongoing>[])
        if (item is! OngoingRoom ||
            !ref.watch(instantProvider.of(_ending(item), false)))
          item,
    ];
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
