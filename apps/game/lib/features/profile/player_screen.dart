import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/copies.dart';
import 'package:game_night/app/player_avatar.dart';
import 'package:game_night/app/player_looks.dart';
import 'package:game_night/app/refresh.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/silenced.dart';
import 'package:game_night/app/waiting.dart';
import 'package:game_night/features/friends/friend_actions.dart';
import 'package:game_night/features/friends/friend_sheet.dart';
import 'package:game_night/features/friends/invite_friend_sheet.dart';
import 'package:game_night/features/friends/live_games.dart';
import 'package:game_night/features/profile/profile_copies.dart';
import 'package:game_night/features/profile/profile_parts.dart';
import 'package:game_night/features/profile/profile_screen.dart';
import 'package:game_night/features/results/result_words.dart';
import 'package:game_night/features/safety/safety_sheet.dart';
import 'package:game_night/features/shell/closed_screens.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/l10n/time_words.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// Someone else's profile. The player's own id shows their own.
class PlayerScreen extends ConsumerWidget {
  const PlayerScreen(this.id, {super.key});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final account = ref.watch(accountProvider);
    if (account?.id == id) return const ProfileScreen();
    final words = AppLocalizations.of(context);
    final navigation = AppNavigation.of(context);
    final profile = playerProvider(id);
    final view = ref.watch(profile);
    if (view.isKnown && view.value == null) {
      return ClosedScreen(
        bar: words.titlePlayer,
        title: words.playerNone,
        body: words.playerNoneBody,
        buttons: [GameButton(label: words.home, onPressed: navigation.home)],
      );
    }
    return GamePage(
      title: words.titlePlayer,
      onBack: navigation.back,
      maxWidth: GamePage.mid,
      onRefresh: () => Future.wait<void>([
        refreshAll(ref, also: [playerLookProvider(id), pastGamesProvider(id)]),
        ref.read(profile.notifier).refresh(),
        ref.read(playerStandingProvider(id).notifier).refresh(),
        ref.read(headToHeadProvider(id).notifier).refresh(),
      ]),
      child: CopyArea(
        profile,
        icon: GameIcons.menuUser,
        builder: (player) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Space.x14,
          children: [
            _Head(player!),
            ProfileStats(
              player,
              ranked: switch (ref.watch(playerStandingProvider(id)).value) {
                null => null,
                final standing => standing.rankedPoints ?? 0,
              },
            ),
            TrophyCabinet(player),
            BadgeShelf(player),
            ProfileRecords(player),
            Center(
              child: FeltPill(
                label: words.safety,
                icon: const GameIcon(GameIcons.scoreInfo),
                onPressed: () => unawaited(
                  showSafetySheet(
                    context,
                    userId: player.userId,
                    name: player.name,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Head extends ConsumerWidget {
  const _Head(this.player);

  final PlayerProfile player;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final PlayerProfile(:userId, :name, :lastPlayed) = player;
    final between = ref.watch(headToHeadProvider(userId)).value;
    final first = firstNameOf(name);
    return ProfileHead(
      avatar: PlayerAvatar(
        userId: userId,
        name: name,
        size: ProfileHead.avatarSize,
        ring: ProfileHead.ringFor(ref.watch(playerFrameProvider(userId))),
      ),
      name: name,
      tags: profileTags(context, ref, userId, level: between?.level),
      detail: lastPlayed == null
          ? null
          : words.lastPlayed(words.dateOf(lastPlayed)),
      wealth: profileWealth(context, ref, userId),
      children: [
        _Relation(player),
        if (between != null && between.games > 0)
          HeadToHeadBar(
            title: words.youVersus(first),
            detail: words.gamesTogether(between.games),
            mine: between.mine,
            theirs: between.theirs,
            spokenLabel: words.youVersusSpoken(
              '${between.mine}',
              name,
              '${between.theirs}',
            ),
          ),
      ],
    );
  }
}

/// What the two are to each other, and the next step.
class _Relation extends ConsumerWidget {
  const _Relation(this.player);

  final PlayerProfile player;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    if (ref.watch(accountProvider)?.isGuest ?? true) {
      return const SizedBox.shrink();
    }
    if (ref.watch(isBlockedProvider(player.userId))) {
      return StandingPill(words.youBlocked);
    }
    final relation =
        ref.watch(relationProvider(player.userId)) ?? player.relation;
    final person = Person(
      userId: player.userId,
      name: player.name,
      relation: relation,
      gamesTogether: player.gamesTogether,
    );
    final game = relation == Relation.friend
        ? ref.watch(friendGameProvider(player.userId))
        : null;
    Widget add({required bool hasAsked}) => GameButton(
      label: hasAsked ? words.friendAcceptRequest : words.friendAddOne,
      kind: GameButtonKind.gold,
      icon: const GameIcon(GameIcons.friends),
      onPressed: () => unawaited(
        FriendActions(context, ref).add(person, hasAsked: hasAsked),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.x12,
      children: switch (relation) {
        Relation.me => const [],
        Relation.friend => [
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
            onPressed: () => unawaited(showInviteFriend(context, person)),
          ),
          Row(
            children: [
              Expanded(
                child: StandingPill(
                  words.friend,
                  icon: GameIcons.resultCheck,
                  isGood: true,
                ),
              ),
              MoreButton(
                label: words.friendMore(player.name),
                onPressed: () => unawaited(
                  showFriendSheet(context, person, isOnProfile: true),
                ),
              ),
            ],
          ),
        ],
        Relation.sent => [StandingPill(words.friendRequestSent)],
        Relation.received => [add(hasAsked: true)],
        Relation.none => [add(hasAsked: false)],
      },
    );
  }
}
