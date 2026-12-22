import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/live.dart';
import 'package:game_night/app/player_avatar.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/app/waiting.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// Friends to invite to the room or tournament with [code], those online
/// first. [here] are in it already.
Future<void> showInviteFriends(
  BuildContext context, {
  required String code,
  required String title,
  required Set<String> here,
}) => showGameSheet(
  context,
  builder: (_) => _InviteFriends(code: code, title: title, here: here),
);

class _InviteFriends extends ConsumerStatefulWidget {
  const _InviteFriends({
    required this.code,
    required this.title,
    required this.here,
  });

  final String code;
  final String title;
  final Set<String> here;

  @override
  ConsumerState<_InviteFriends> createState() => _InviteFriendsState();
}

class _InviteFriendsState extends ConsumerState<_InviteFriends> {
  final _invited = <String>{};

  @override
  void initState() {
    super.initState();
    unawaited(ref.read(servicesProvider).friends.all().load());
  }

  /// Shows at once; a failure takes it back.
  Future<void> _invite(Person friend) async {
    setState(() => _invited.add(friend.userId));
    final result = await ref
        .read(servicesProvider)
        .friends
        .invite(friend.userId, code: widget.code);
    if (result case Err(:final failure) when mounted) {
      setState(() => _invited.remove(friend.userId));
      ref.read(toastsProvider.notifier).showFailure(failure);
    }
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final people = ref.watch(peopleProvider).value;
    final online = ref.watch(onlineProvider).value?.players ?? const {};
    bool isOnline(Person person) => online.containsKey(person.userId);
    final friends =
        [...?people?.where((person) => person.relation == Relation.friend)]
          ..sort((a, b) {
            final byOnline = (isOnline(b) ? 1 : 0) - (isOnline(a) ? 1 : 0);
            return byOnline != 0
                ? byOnline
                : a.name.toLowerCase().compareTo(b.name.toLowerCase());
          });
    return GameSheet(
      title: words.inviteFriends,
      onClose: () => Navigator.of(context).pop(),
      dock: GameButton(
        label: words.findMoreFriends,
        kind: GameButtonKind.soft,
        onPressed: () => AppNavigation.of(context).open(AppScreen.friends.path),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x8,
        children: [
          Lead(words.inviteFriendsTo(widget.title)),
          if (people == null)
            for (var i = 0; i < 3; i++) const Skeleton(height: 56)
          else if (friends.isEmpty)
            SmallNote(words.noFriendsYet),
          for (final friend in friends)
            PlayerRow(
              key: ValueKey(friend.userId),
              avatar: PlayerAvatar(userId: friend.userId, name: friend.name),
              name: friend.name,
              isGood: isOnline(friend),
              detail: isOnline(friend)
                  ? words.onlineNow
                  : friend.gamesTogether > 0
                  ? words.gamesTogether(friend.gamesTogether)
                  : words.friend,
              trailing: _action(words, friend),
            ),
        ],
      ),
    );
  }

  Widget _action(AppLocalizations words, Person friend) {
    final isHere = widget.here.contains(friend.userId);
    final isInvited = _invited.contains(friend.userId);
    return RowButton(
      label: isHere
          ? words.joinedAlready
          : isInvited
          ? words.invited
          : words.inviteVerb,
      spokenLabel: isHere || isInvited ? null : words.inviteThem(friend.name),
      onPressed: isHere || isInvited ? null : () => unawaited(_invite(friend)),
    );
  }
}
