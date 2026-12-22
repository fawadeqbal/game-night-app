import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/live.dart';
import 'package:game_night/app/player_avatar.dart';
import 'package:game_night/app/player_looks.dart';
import 'package:game_night/app/silenced.dart';
import 'package:game_night/app/waiting.dart';
import 'package:game_night/features/friends/friend_actions.dart';
import 'package:game_night/features/friends/friend_sheet.dart';
import 'package:game_night/features/friends/invite_friend_sheet.dart';
import 'package:game_night/features/friends/live_games.dart';
import 'package:game_night/features/profile/open_player.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/l10n/look_words.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// Another player in a list, with what can be done where the two stand.
class PersonRow extends ConsumerWidget {
  const PersonRow(this.person, {this.detail, super.key});

  final Person person;

  /// Instead of their games together.
  final String? detail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    // A search's answer grows old as soon as something is done about it.
    final relation =
        ref.watch(relationProvider(person.userId)) ?? person.relation;
    final isOnline =
        relation == Relation.friend &&
        ref.watch(
          onlineProvider.select(
            (online) =>
                online.value?.players.containsKey(person.userId) ?? false,
          ),
        );
    final isPlaying =
        relation == Relation.friend &&
        ref.watch(friendGameProvider(person.userId)) != null;
    final isBlocked = ref.watch(isBlockedProvider(person.userId));
    final (button, below) = isBlocked
        ? (null, const <Widget>[])
        : _buttons(context, ref, relation);
    // Large text leaves no room for it next to the name.
    final isBelow = isLargeText(context);
    return PlayerRow(
      avatar: PlayerAvatar(
        userId: person.userId,
        name: person.name,
        isOnline: isOnline || isPlaying,
      ),
      name: relation == Relation.me ? words.nameYou(person.name) : person.name,
      title: words.wornTitle(ref.watch(playerTitleProvider(person.userId))),
      isGood: isOnline || isPlaying,
      detail: isBlocked
          ? words.blocked
          : isPlaying
          ? words.playingNow
          : isOnline
          ? words.onlineNow
          : detail ?? _together(words, relation),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!isBelow) ?button,
          if (relation == Relation.friend)
            MoreButton(
              label: words.friendMore(person.name),
              onPressed: () => unawaited(showFriendSheet(context, person)),
            ),
        ],
      ),
      actions: [if (isBelow) ?button, ...below],
      onOpen: () => openPlayer(context, person.userId),
    );
  }

  String _together(AppLocalizations words, Relation relation) =>
      switch (person.gamesTogether) {
        > 0 => words.gamesTogether(person.gamesTogether),
        _ when relation == Relation.friend => words.friend,
        _ => words.noGamesTogether,
      };

  /// Next to the name, and under it.
  (Widget?, List<Widget>) _buttons(
    BuildContext context,
    WidgetRef ref,
    Relation relation,
  ) {
    final words = AppLocalizations.of(context);
    final friendshipId = person.friendshipId;
    RowButton add({required bool hasAsked}) => RowButton(
      label: hasAsked ? words.friendAccept : words.friendAdd,
      spokenLabel: hasAsked
          ? words.friendAcceptThem(person.name)
          : words.friendAddThem(person.name),
      isAccent: true,
      onPressed: () => unawaited(
        FriendActions(context, ref).add(person, hasAsked: hasAsked),
      ),
    );
    return switch (relation) {
      Relation.me => const (null, []),
      Relation.friend => (
        RowButton(
          label: words.inviteVerb,
          spokenLabel: words.inviteThem(person.name),
          onPressed: () => unawaited(showInviteFriend(context, person)),
        ),
        const [],
      ),
      Relation.sent => (
        RowButton(
          label: words.friendRequested,
          spokenLabel: words.friendTakeBackFrom(person.name),
          isQuiet: true,
          onPressed: () => unawaited(_takeBack(context, ref)),
        ),
        const [],
      ),
      Relation.received when friendshipId != null => (
        null,
        [
          add(hasAsked: true),
          RowButton(
            label: words.friendDecline,
            spokenLabel: words.friendDeclineThem(person.name),
            isQuiet: true,
            onPressed: () =>
                unawaited(FriendActions(context, ref).decline(friendshipId)),
          ),
        ],
      ),
      Relation.received => (add(hasAsked: true), const []),
      Relation.none => (add(hasAsked: false), const []),
    };
  }

  Future<void> _takeBack(BuildContext context, WidgetRef ref) async {
    final words = AppLocalizations.of(context);
    final actions = FriendActions(context, ref);
    final isSure = await showConfirmSheet(
      context,
      title: words.friendTakeBackTitle,
      body: words.friendTakeBackBody(person.name),
      action: words.friendTakeBack,
      cancel: words.friendKeepRequest,
    );
    if (isSure) await actions.takeBack(person);
  }
}
