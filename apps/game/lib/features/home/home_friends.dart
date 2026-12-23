import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/live.dart';
import 'package:game_night/app/player_avatar.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/waiting.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// The way to friends, with those online.
class HomeFriends extends ConsumerWidget {
  const HomeFriends({super.key});

  static const _mostFaces = 3;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final isGuest = ref.watch(accountProvider.select((a) => a?.isGuest));
    final requests = ref.watch(
      waitingProvider.select((waiting) => waiting.on(AppScreen.friends)),
    );
    final players = ref.watch(isOnlineProvider)
        ? ref.watch(onlineProvider).value?.players ?? const {}
        : const <String, Doing>{};
    final people = ref.watch(peopleProvider).value;
    final friends = friendsInOrder(
      people ?? const [],
      online: players.keys.toSet(),
    );
    final online = [
      for (final friend in friends)
        if (players.containsKey(friend.userId)) friend,
    ];
    return FriendsCard(
      title: words.titleFriends,
      detail: switch (online.length) {
        > 0 => words.friendsOnline(online.length),
        _ when friends.isNotEmpty => words.friendsCount(friends.length),
        _ when people == null => words.friendsSee,
        _ => words.friendsAdd,
      },
      isLive: online.isNotEmpty,
      isLocked: isGuest ?? false,
      badge: requests == 0 ? null : CountBadge(count: requests, size: 20),
      faces: [
        for (final friend in online.take(_mostFaces))
          PlayerAvatar(
            userId: friend.userId,
            name: friend.name,
            size: FriendsCard.faceSize,
          ),
      ],
      onPressed: () => AppNavigation.of(context).open(AppScreen.friends.path),
    );
  }
}
