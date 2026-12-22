import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/copies.dart';
import 'package:game_night/app/player_avatar.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/waiting.dart';
import 'package:game_night/features/friends/friend_actions.dart';
import 'package:game_night/features/friends/invite_friend_sheet.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

final _ownerProvider = NotifierProvider.autoDispose
    .family<_Owner, CopyView<Person?>, String>(_Owner.new);

final class _Owner extends LiveNotifier<Person?> {
  _Owner(this.code);

  final String code;

  @override
  Future<Result<Person?>> ask() =>
      ref.read(servicesProvider).friends.byCode(code);
}

/// Who a friend link belongs to.
class AddFriendScreen extends StatelessWidget {
  const AddFriendScreen(this.code, {super.key});

  final String code;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final navigation = AppNavigation.of(context);
    return GamePage(
      title: words.titleAddFriend,
      onBack: navigation.back,
      maxWidth: GamePage.mid,
      child: CopyArea(
        _ownerProvider(code),
        icon: GameIcons.friends,
        builder: (person) => GameCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: Space.x8,
            children: person == null
                ? [
                    CardTitle(words.playerNotFound),
                    Lead(words.friendNoCode(code)),
                    GameButton(
                      label: words.friendSearchFor,
                      kind: GameButtonKind.gold,
                      onPressed: () =>
                          navigation.replace(AppScreen.friends.path),
                    ),
                  ]
                : [
                    Center(
                      child: PlayerAvatar(
                        userId: person.userId,
                        name: person.name,
                        size: 84,
                      ),
                    ),
                    CardTitle(person.name, textAlign: TextAlign.center),
                    Lead(
                      person.gamesTogether > 0
                          ? words.gamesTogether(person.gamesTogether)
                          : words.aPlayer,
                      textAlign: TextAlign.center,
                    ),
                    _Answer(person),
                  ],
          ),
        ),
      ),
    );
  }
}

/// What can be done, for where the two stand.
class _Answer extends ConsumerWidget {
  const _Answer(this.person);

  final Person person;

  Future<void> _add(
    BuildContext context,
    WidgetRef ref, {
    required bool hasAsked,
  }) async {
    final navigation = AppNavigation.of(context);
    await FriendActions(context, ref).add(person, hasAsked: hasAsked);
    navigation.replace(AppScreen.friends.path);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final relation =
        ref.watch(relationProvider(person.userId)) ?? person.relation;
    final (note, label, onPressed) = switch (relation) {
      Relation.me => (
        words.friendCodeIsYours,
        words.friendsGoTo,
        () => AppNavigation.of(context).replace(AppScreen.friends.path),
      ),
      Relation.friend => (
        words.friendsAlready,
        words.friendInvite,
        () => unawaited(showInviteFriend(context, person)),
      ),
      Relation.sent => (words.friendSentTo(person.name), null, null),
      Relation.received || Relation.none => (
        null,
        relation == Relation.none
            ? words.friendAddOne
            : words.friendAcceptRequest,
        () => unawaited(
          _add(context, ref, hasAsked: relation == Relation.received),
        ),
      ),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.x10,
      children: [
        if (note != null) WaitingStrip(note),
        if (label != null)
          GameButton(
            label: label,
            kind: GameButtonKind.gold,
            onPressed: onPressed,
          ),
      ],
    );
  }
}
