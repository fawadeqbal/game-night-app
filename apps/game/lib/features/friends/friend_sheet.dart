import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/features/friends/friend_actions.dart';
import 'package:game_night/features/friends/invite_friend_sheet.dart';
import 'package:game_night/features/friends/live_games.dart';
import 'package:game_night/features/profile/open_player.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// The rest of what can be done about a friend.
///
/// On their profile, [isOnProfile] leaves out the way there.
Future<void> showFriendSheet(
  BuildContext context,
  Person friend, {
  bool isOnProfile = false,
}) => showGameSheet(
  context,
  builder: (_) => _FriendSheet(friend, context, isOnProfile: isOnProfile),
);

class _FriendSheet extends ConsumerWidget {
  const _FriendSheet(this.friend, this.page, {required this.isOnProfile});

  final Person friend;

  /// Where the next sheet opens from.
  final BuildContext page;
  final bool isOnProfile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final game = ref.watch(friendGameProvider(friend.userId));
    return GameSheet(
      title: friend.name,
      onClose: Navigator.of(context).pop,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x10,
        children: [
          if (friend.gamesTogether > 0)
            Lead(words.gamesTogether(friend.gamesTogether)),
          if (game != null)
            GameButton(
              label: words.watchLive,
              kind: GameButtonKind.gold,
              icon: const GameIcon(GameIcons.eye),
              onPressed: () => watchGame(context, game),
            ),
          GameButton(
            label: words.friendInvite,
            kind: game == null ? GameButtonKind.gold : GameButtonKind.soft,
            onPressed: () {
              Navigator.of(context).pop();
              if (page.mounted) unawaited(showInviteFriend(page, friend));
            },
          ),
          if (!isOnProfile)
            GameButton(
              label: words.friendViewProfile,
              kind: GameButtonKind.soft,
              onPressed: () {
                Navigator.of(context).pop();
                if (page.mounted) openPlayer(page, friend.userId);
              },
            ),
          ConfirmButton(
            label: words.friendRemove,
            confirmLabel: words.friendTapRemove(friend.name),
            onConfirmed: () {
              final actions = FriendActions(context, ref);
              Navigator.of(context).pop();
              unawaited(actions.remove(friend));
            },
          ),
        ],
      ),
    );
  }
}
