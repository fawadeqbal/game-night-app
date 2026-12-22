import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/player_avatar.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

extension InvitePlace on GameInvite {
  /// Where saying yes leads.
  String get place =>
      (isTournament ? AppScreen.tournament : AppScreen.join).location(code);
}

/// Invites that wait for an answer, to tournaments or to rooms.
class PendingInvites extends ConsumerWidget {
  const PendingInvites(this._invites, {super.key});

  final Provider<List<GameInvite>> _invites;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final invites = ref.watch(_invites);
    final friends = ref.watch(servicesProvider).friends;
    return GameCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x8,
        children: [
          SectionTitle(words.invitations, count: '${invites.length}'),
          for (final invite in invites)
            PlayerRow(
              key: ValueKey(invite.id),
              avatar: PlayerAvatar(
                userId: invite.fromId,
                name: invite.fromName,
              ),
              name: invite.title,
              detail: words.invitedYou(invite.fromName),
              actions: [
                RowButton(
                  label: invite.isTournament ? words.inviteSee : words.join,
                  spokenLabel: words.inviteJoinThe(invite.title),
                  isAccent: true,
                  onPressed: () => AppNavigation.of(context).open(invite.place),
                ),
                RowButton(
                  label: words.friendDecline,
                  spokenLabel: words.inviteDeclineThe(invite.title),
                  isQuiet: true,
                  onPressed: () => unawaited(friends.declineInvite(invite.id)),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
