import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/copies.dart';
import 'package:game_night/app/game_looks.dart';
import 'package:game_night/app/live.dart';
import 'package:game_night/app/refresh.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/features/rooms/open_rooms.dart';
import 'package:game_night/l10n/game_names.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/l10n/rules_words.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:intl/intl.dart';

/// Every room anyone can join, and how many players are here now.
class OpenRoomsScreen extends ConsumerStatefulWidget {
  const OpenRoomsScreen(this.gameId, {super.key});

  /// The game to show, or null for all of them.
  final String? gameId;

  @override
  ConsumerState<OpenRoomsScreen> createState() => _OpenRoomsScreenState();
}

class _OpenRoomsScreenState extends ConsumerState<OpenRoomsScreen> {
  late GameKind? _game = GameKind.fromId(widget.gameId ?? '');

  /// The room that is being joined.
  String? _joining;

  Future<void> _join(OpenRoom room) async {
    if (_joining != null) return;
    final words = AppLocalizations.of(context);
    final navigation = AppNavigation.of(context);
    final toasts = ref.read(toastsProvider.notifier);
    final coins = ref.read(progressProvider).value?.value.balance.coins;
    if (coins != null && coins < room.stake) {
      return toasts.show(
        words.needCoinsHelp(NumberFormat.decimalPattern().format(room.stake)),
        ToastKind.error,
      );
    }
    setState(() => _joining = room.code);
    final result = await ref.read(servicesProvider).rooms.join(room.code);
    if (!mounted) return;
    setState(() => _joining = null);
    switch (result) {
      case Ok(value: final code):
        navigation.open(AppScreen.room.location(code));
      case Err(:final failure):
        toasts.showFailure(failure);
        // It filled up or closed, so look again.
        unawaited(ref.read(openRoomsProvider(_game).notifier).refresh());
    }
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final navigation = AppNavigation.of(context);
    final games = ref.watch(configProvider).gamesFor(PlayMode.room);
    final now = ref.watch(liveNowProvider(null));
    String number(int? n) => n == null ? '–' : formatShort(n);
    return GamePage(
      title: words.titleOpenRooms,
      onBack: navigation.back,
      maxWidth: GamePage.mid,
      onRefresh: () => Future.wait<void>([
        refreshAll(ref),
        ref.read(openRoomsProvider(_game).notifier).refresh(),
      ]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x12,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: Space.x10,
            runSpacing: Space.x8,
            children: [
              LiveCounts([
                words.nOnline(number(now?.online)),
                words.nInGames(number(now?.playing)),
              ], isLive: now != null),
              FeltButton.gold(
                label: words.newRoomShort,
                icon: const GameIcon(GameIcons.play),
                onPressed: () => navigation.open(
                  _game == null
                      ? AppScreen.play.path
                      : AppScreen.newRoom.location(_game!.id),
                ),
              ),
            ],
          ),
          ScrollPills<GameKind?>(
            options: {
              null: words.allFilter,
              for (final game in games) game: words.gameShort(game),
            },
            counts: {
              for (final game in [null, ...games])
                game: ref.watch(liveNowProvider(game))?.openRooms ?? 0,
            },
            value: _game,
            onChanged: (game) => setState(() => _game = game),
          ),
          CopyArea(
            openRoomsProvider(_game),
            icon: GameIcons.doors,
            builder: (rooms) => rooms.isEmpty
                ? _NoRooms(_game)
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: Space.x10,
                    children: [for (final room in rooms) _card(words, room)],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _card(AppLocalizations words, OpenRoom room) {
    final navigation = AppNavigation.of(context);
    void open(AppScreen screen) => navigation.open(screen.location(room.code));
    final isFree = room.stake == 0;
    return OpenRoomCard(
      key: ValueKey(room.code),
      picture: GameArt(room.game.look),
      name: room.name,
      detail: '${words.gameName(room.game)} · ${room.hostName}',
      rules: words.rulesLine(room.rules),
      seats: '${room.players}/${room.maxPlayers}',
      seatsLabel: words.seatsOf('${room.maxPlayers}', '${room.players}'),
      isFree: isFree,
      stake: isFree ? Text(words.free) : CoinText(CoinText.amount(room.stake)),
      onPressed: () => open(room.joined ? AppScreen.room : AppScreen.join),
      action: RowButton(
        label: room.joined ? words.open : words.join,
        spokenLabel: room.joined ? null : words.joinThisRoom(room.name),
        isAccent: true,
        isBusy: _joining == room.code,
        onPressed: room.joined
            ? () => open(AppScreen.room)
            : () => unawaited(_join(room)),
      ),
    );
  }
}

class _NoRooms extends ConsumerWidget {
  const _NoRooms(this.game);

  final GameKind? game;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final navigation = AppNavigation.of(context);
    final config = ref.watch(configProvider);
    final quick = config.gamesFor(PlayMode.quick);
    final hasQuick =
        config.has(AppScreen.quick.feature!) &&
        (game == null ? quick.isNotEmpty : quick.contains(game));
    return GameCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(child: Radar()),
          const SizedBox(height: Space.x6),
          Semantics(
            header: true,
            child: Text(
              game == null
                  ? words.noOpenRooms
                  : words.noOpenRoomsOf(words.gameShort(game!)),
              textAlign: TextAlign.center,
              style: GameType.display(FontSizes.h2),
            ),
          ),
          const SizedBox(height: Space.x8),
          Lead(words.noOpenRoomsNote, textAlign: TextAlign.center),
          const SizedBox(height: Space.x4),
          GameButton(
            label: words.makePublicRoom,
            kind: GameButtonKind.gold,
            onPressed: () => navigation.open(
              game == null
                  ? AppScreen.play.path
                  : AppScreen.newRoom.location(game!.id),
            ),
          ),
          if (hasQuick) ...[
            const SizedBox(height: Space.x8),
            GameButton(
              label: words.titleQuick,
              kind: GameButtonKind.soft,
              icon: const GameIcon(GameIcons.bolt),
              onPressed: () => navigation.open(AppScreen.quick.path),
            ),
          ],
        ],
      ),
    );
  }
}
