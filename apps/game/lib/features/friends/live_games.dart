import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/copies.dart';
import 'package:game_night/app/player_avatar.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/results/result_words.dart';
import 'package:game_night/l10n/game_names.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// Friends' games that are on now and may be watched, asked again now and
/// then while a screen shows them.
final liveGamesProvider =
    NotifierProvider.autoDispose<LiveGames, CopyView<List<LiveGame>>>(
      LiveGames.new,
    );

final class LiveGames extends LiveNotifier<List<LiveGame>> {
  @override
  Duration get every => const Duration(seconds: 20);

  @override
  Future<Result<List<LiveGame>>> ask() async =>
      ref.read(accountProvider)?.isGuest ?? true
      ? const Ok([])
      : await ref.read(servicesProvider).friends.gamesToWatch().load();
}

/// The game a friend is in now, or null.
final friendGameProvider = Provider.autoDispose.family<LiveGame?, String>(
  (ref, userId) => ref
      .watch(liveGamesProvider)
      .value
      ?.where((game) => game.friendIds.contains(userId))
      .firstOrNull,
);

void watchGame(BuildContext context, LiveGame game) =>
    AppNavigation.of(context).open(AppScreen.room.location(game.code));

/// The [games] friends are playing, to watch.
class FriendsLive extends StatelessWidget {
  const FriendsLive(this.games, {super.key});

  final List<LiveGame> games;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    return GameCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x8,
        children: [
          LiveTitle(words.friendsLive),
          for (final game in games) _Row(game, key: ValueKey(game.roomId)),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.game, {super.key});

  final LiveGame game;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final friends = [
      for (final player in game.players)
        if (game.friendIds.contains(player.userId)) player,
    ];
    final first = friends.firstOrNull ?? game.players.firstOrNull;
    final names = words.listed([for (final friend in friends) friend.name]);
    final others = game.players.length - friends.length;
    final watch = RowButton(
      label: words.watch,
      spokenLabel: words.watchThem(names),
      onPressed: () => watchGame(context, game),
    );
    // Large text leaves no room for it next to the names.
    final isBelow = isLargeText(context);
    return PlayerRow(
      avatar: PlayerAvatar(
        userId: first?.userId ?? game.roomId,
        name: first?.name ?? game.roomName,
        isOnline: true,
      ),
      name: names,
      tag: others > 0 ? '+$others' : null,
      detail: [
        words.gameName(game.game),
        if (game.kind == RoomKind.quick) words.titleQuick else game.roomName,
      ].join(' · '),
      trailing: isBelow ? null : watch,
      actions: [if (isBelow) watch],
    );
  }
}
