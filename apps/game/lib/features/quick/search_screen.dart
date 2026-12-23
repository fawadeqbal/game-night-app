import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/life.dart';
import 'package:game_night/app/live.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/local/local_setup.dart';
import 'package:game_night/features/local/local_start.dart';
import 'package:game_night/features/local/local_table.dart';
import 'package:game_night/features/quick/meeting_card.dart';
import 'package:game_night/features/quick/quick_search.dart';
import 'package:game_night/features/quick/quick_table.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// Looking for someone to play. Leaving it in any way ends the search.
class SearchScreen extends ConsumerWidget {
  const SearchScreen(this.search, {super.key});

  final Search search;

  void _playComputer(BuildContext context, WidgetRef ref) {
    final QuickTable(:game, :level) = search.table;
    ref.read(localSetupProvider.notifier)
      ..choose(game)
      ..setComputers(1);
    final rules = ref
        .read(configProvider)
        .quickRulesOf(game, level: level)
        .offline;
    // The search ends with its screen.
    startLocalGame(context, ref, LocalMode.computer, rules, isInstead: true);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    void cancel() => unawaited(ref.read(quickSearchProvider.notifier).cancel());
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) => didPop ? null : cancel(),
      child: KeepAwake(
        child: _Elapsed(
          search.since,
          builder: (context, elapsed) {
            final isLong = elapsed >= _patience;
            return GamePage(
              title: words.titleQuick,
              onBack: cancel,
              maxWidth: LitCard.maxWidth,
              centered: true,
              // Always in reach, however small the phone or large the text.
              dock: ActionDock(
                // The card's own line may be behind the taller dock.
                note: !isLong
                    ? null
                    : ref.watch(isOnlineProvider)
                    ? words.nobodyFree
                    : words.waitingForInternet,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: Space.x10,
                  children: [
                    if (isLong)
                      GameButton(
                        label: words.playComputer,
                        kind: GameButtonKind.gold,
                        fullWidth: true,
                        icon: const GameIcon(GameIcons.bot),
                        onPressed: () => _playComputer(context, ref),
                      ),
                    GameButton(
                      label: words.cancel,
                      kind: GameButtonKind.soft,
                      busyLabel: search.isEnding ? words.cancelling : null,
                      fullWidth: true,
                      onPressed: cancel,
                    ),
                  ],
                ),
              ),
              child: MeetingCard(
                search.table,
                status: const _Status(),
                waited: elapsed,
              ),
            );
          },
        ),
      ),
    );
  }

  /// How long to look before the computer offers to play.
  static const _patience = Duration(seconds: 30);
}

/// "Looking for a player", or that the internet is gone.
class _Status extends ConsumerWidget {
  const _Status();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    return Text(
      ref.watch(isOnlineProvider)
          ? words.lookingForPlayer
          : words.waitingForInternet,
    );
  }
}

/// Builds again every second with the time since [since].
class _Elapsed extends ConsumerStatefulWidget {
  const _Elapsed(this.since, {required this.builder});

  final DateTime since;
  final Widget Function(BuildContext context, Duration elapsed) builder;

  @override
  ConsumerState<_Elapsed> createState() => _ElapsedState();
}

class _ElapsedState extends ConsumerState<_Elapsed> {
  late final Timer _tick;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _tick.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = ref.read(servicesProvider).clock.now();
    final elapsed = now.difference(widget.since);
    return widget.builder(
      context,
      elapsed.isNegative ? Duration.zero : elapsed,
    );
  }
}

/// The search of a room that waits already, such as one opened from home.
class RoomSearch extends ConsumerStatefulWidget {
  const RoomSearch(this.room, {super.key});

  final Room room;

  @override
  ConsumerState<RoomSearch> createState() => _RoomSearchState();
}

class _RoomSearchState extends ConsumerState<RoomSearch> {
  @override
  void initState() {
    super.initState();
    unawaited(
      Future.microtask(() {
        if (mounted) ref.read(quickSearchProvider.notifier).adopt(widget.room);
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final room = widget.room;
    ref.listen(quickSearchProvider, (before, now) {
      final navigation = AppNavigation.of(context);
      if (before != null && now == null) {
        return navigation.replace(AppScreen.quick.location(room.game.id));
      }
      if (now?.code case final code? when code != room.code) {
        navigation.replace(AppScreen.room.location(code), isSeamless: true);
      }
    });
    return SearchScreen(
      ref.watch(quickSearchProvider) ??
          Search(QuickTable.of(room), since: room.updatedAt),
    );
  }
}
