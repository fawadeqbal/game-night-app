import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/instant.dart';
import 'package:game_night/app/player_avatar.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/features/clubs/challenge_sheet.dart';
import 'package:game_night/features/clubs/club_copies.dart';
import 'package:game_night/features/clubs/club_words.dart';
import 'package:game_night/features/clubs/member_sheet.dart';
import 'package:game_night/features/friends/invite_links.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// Everything about one club. Its members also see how to invite others and
/// its matches against other clubs.
class ClubPage extends ConsumerWidget {
  const ClubPage(this.club, {super.key});

  final Club club;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final me = ref.watch(accountProvider)?.id;
    final badge = club.badge;
    final code = club.code;
    // Only the owner of another club can challenge this one.
    final canChallenge =
        !club.isMember &&
        club.myClubId != null &&
        ref.watch(clubProvider(null)).value?.ownerId == me;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.x14,
      children: [
        ClubHero(
          emblem: badge.emblem.art,
          name: badge.name,
          tag: badge.tag,
          note: words.clubNote(club),
        ),
        if (canChallenge)
          GameButton(
            label: words.clubChallenge(badge.name),
            kind: GameButtonKind.gold,
            onPressed: () => unawaited(showChallengeSheet(context, badge)),
          ),
        if (club.isMember && code != null)
          GameCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Space.x8,
              children: [
                SectionTitle(words.clubInvite),
                SmallNote(words.clubCode),
                BigCode(
                  code,
                  label: words.clubCodeSpoken(code.split('').join(' ')),
                  onTap: () => unawaited(copyText(ref, code, words.codeCopied)),
                ),
                InviteLinks(
                  code: code,
                  link: InviteLink.club(code),
                  title: badge.name,
                  text: words.clubInviteText(
                    InviteLink.club(code),
                    badge.name,
                    badge.tag,
                  ),
                ),
              ],
            ),
          ),
        _Members(club),
        if (club.isMember) ...[
          _Matches(club),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: GameCard(child: _LeaveClub(club)),
            ),
          ),
        ],
      ],
    );
  }
}

class _Members extends ConsumerWidget {
  const _Members(this.club);

  final Club club;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final me = ref.watch(accountProvider)?.id;
    final changes = ref.watch(instantProvider);
    final owner = changes[ownerKey(club.badge.id)] as String? ?? club.ownerId;
    final removed = changes[removedKey(club.badge.id)] as Set<String>? ?? {};
    return GameCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x8,
        children: [
          SectionTitle(words.clubMembersTitle, count: words.clubPointsMonth),
          for (final member in club.members)
            if (!removed.contains(member.userId))
              _Member(
                club,
                member,
                key: ValueKey(member.userId),
                isMe: member.userId == me,
                isOwner: member.userId == owner,
                canManage: owner == me && member.userId != me,
              ),
        ],
      ),
    );
  }
}

class _Member extends StatelessWidget {
  const _Member(
    this.club,
    this.member, {
    required this.isMe,
    required this.isOwner,
    required this.canManage,
    super.key,
  });

  final Club club;
  final ClubMember member;
  final bool isMe;
  final bool isOwner;
  final bool canManage;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final manage = canManage
        ? RowButton(
            label: words.clubManageOne,
            spokenLabel: words.clubManage(member.name),
            onPressed: () => unawaited(showMemberSheet(context, club, member)),
          )
        : null;
    // Large text leaves no room for it next to the name.
    final isBelow = isLargeText(context);
    final row = PlayerRow(
      avatar: PlayerAvatar(userId: member.userId, name: member.name, size: 36),
      name: isMe ? words.nameYou(member.name) : member.name,
      tag: isOwner ? words.clubOwner : null,
      detail: words.winsInGames('${member.games}', member.wins),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: Space.x10,
        children: [
          Text(
            '${member.points}',
            semanticsLabel: words.pointsCount(member.points),
            style: GameType.display(FontSizes.h3)
                .copyWith(color: GameColors.of(context).ink),
          ),
          if (!isBelow) ?manage,
        ],
      ),
    );
    if (!isBelow || manage == null) return row;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.x4,
      children: [row, manage],
    );
  }
}

class _Matches extends ConsumerWidget {
  const _Matches(this.club);

  final Club club;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final isOwner = club.ownerId == ref.watch(accountProvider)?.id;
    return GameCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x8,
        children: [
          SectionTitle(words.clubMatches),
          if (club.events.isEmpty)
            SmallNote(isOwner ? words.clubNoMatchesOwner : words.clubNoMatches),
          for (final event in club.events)
            ChosenRow(
              key: ValueKey(event.code),
              picture: ClubArt(switch (event.status) {
                TournamentStatus.finished
                    when event.winnerClubId == club.badge.id =>
                  '🏆',
                TournamentStatus.finished when event.winnerClubId != null =>
                  '🎲',
                TournamentStatus.finished => '🤝',
                _ => '⚔️',
              }),
              title: words.cupVersus(event.clubA, event.clubB),
              detail: words.clubEventState(event, club.badge.id),
              actionLabel: words.open,
              onAction: () =>
                  AppNavigation.of(context)
                      .open(AppScreen.tournament.location(event.code)),
            ),
        ],
      ),
    );
  }
}

/// With a second tap to be sure. The last one closes it.
class _LeaveClub extends ConsumerStatefulWidget {
  const _LeaveClub(this.club);

  final Club club;

  @override
  ConsumerState<_LeaveClub> createState() => _LeaveClubState();
}

class _LeaveClubState extends ConsumerState<_LeaveClub> {
  bool _isLeaving = false;

  Future<void> _leave({required bool isLast}) async {
    final words = AppLocalizations.of(context);
    final toasts = ref.read(toastsProvider.notifier);
    final navigation = AppNavigation.of(context);
    setState(() => _isLeaving = true);
    final clubs = ref.read(servicesProvider).clubs;
    final result = await changeClub(clubs, clubs.leave);
    if (mounted) setState(() => _isLeaving = false);
    if (result case Err(:final failure)) return toasts.showFailure(failure);
    toasts.show(isLast ? words.clubClosed : words.clubLeft);
    navigation.open(AppScreen.clubs.path);
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final isLast = widget.club.members.length == 1;
    return ConfirmButton(
      label: words.clubLeave,
      confirmLabel: isLast ? words.clubTapClose : words.clubTapLeave,
      busyLabel: _isLeaving ? words.cupLeaving : null,
      onConfirmed: () => unawaited(_leave(isLast: isLast)),
    );
  }
}
