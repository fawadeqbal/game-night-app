import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/instant.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/features/clubs/club_copies.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// What the owner's choices are kept under until the server has them.
Object ownerKey(String clubId) => (clubId, 'club owner');
Object removedKey(String clubId) => (clubId, 'club removed');

/// What the owner of [club] can do about [member].
Future<void> showMemberSheet(
  BuildContext context,
  Club club,
  ClubMember member,
) => showGameSheet(context, builder: (_) => _MemberSheet(club, member));

class _MemberSheet extends ConsumerWidget {
  const _MemberSheet(this.club, this.member);

  final Club club;
  final ClubMember member;

  /// Everyone sees it at once, so the sheet goes first.
  Future<void> _makeOwner(BuildContext context, WidgetRef ref) async {
    final words = AppLocalizations.of(context);
    final toasts = ref.read(toastsProvider.notifier);
    final instant = ref.read(instantProvider.notifier);
    final clubs = ref.read(servicesProvider).clubs;
    Navigator.of(context).pop();
    final isDone = await instant.change(
      ownerKey(club.badge.id),
      member.userId,
      () => changeClub(clubs, () => clubs.makeOwner(member.userId)),
    );
    if (isDone) toasts.show(words.clubHandedOver(member.name), ToastKind.ok);
  }

  Future<void> _remove(BuildContext context, WidgetRef ref) async {
    final words = AppLocalizations.of(context);
    final toasts = ref.read(toastsProvider.notifier);
    final instant = ref.read(instantProvider.notifier);
    final clubs = ref.read(servicesProvider).clubs;
    final key = removedKey(club.badge.id);
    final removed = ref.read(instantProvider)[key] as Set<String>? ?? {};
    Navigator.of(context).pop();
    final isDone = await instant.change(key, {
      ...removed,
      member.userId,
    }, () => changeClub(clubs, () => clubs.remove(member.userId)));
    if (isDone) toasts.show(words.playerRemoved(member.name));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    return GameSheet(
      title: member.name,
      onClose: Navigator.of(context).pop,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x10,
        children: [
          Lead(words.winsInGames('${member.games}', member.wins)),
          ConfirmButton(
            label: words.clubMakeOwner,
            confirmLabel: words.clubTapOwner,
            kind: GameButtonKind.secondary,
            onConfirmed: () => unawaited(_makeOwner(context, ref)),
          ),
          SmallNote(words.clubMakeOwnerNote),
          ConfirmButton(
            label: words.clubRemove,
            confirmLabel: words.clubTapRemove,
            onConfirmed: () => unawaited(_remove(context, ref)),
          ),
        ],
      ),
    );
  }
}
