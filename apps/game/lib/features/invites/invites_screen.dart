import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/copies.dart';
import 'package:game_night/app/player_avatar.dart';
import 'package:game_night/app/refresh.dart';
import 'package:game_night/app/reward_view.dart';
import 'package:game_night/features/activities/activity_line.dart';
import 'package:game_night/features/friends/invite_links.dart';
import 'package:game_night/features/invites/use_code.dart';
import 'package:game_night/features/locker/balance.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

final CopyProvider<Invites> invitesMadeProvider = copyProvider(
  (services) => services.rewards.invites(),
);

/// Inviting friends to the game, for rewards to both.
class InvitesScreen extends ConsumerWidget {
  const InvitesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    return GamePage(
      title: words.titleInvite,
      onBack: AppNavigation.of(context).back,
      maxWidth: GamePage.mid,
      actions: const [BalanceButton()],
      onRefresh: () => Future.wait<void>([
        refreshAll(ref),
        ref.read(invitesMadeProvider.notifier).refresh(),
        ref.read(activitiesProvider.notifier).refresh(),
      ]),
      child: CopyArea<Invites>(
        invitesMadeProvider,
        icon: GameIcons.gift,
        builder: (invites) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Space.x12,
          children: [
            ReferralHero(
              title: words.refTitle,
              forYou: words.refYouGet,
              yours: _all([for (final s in invites.steps) s.forInviter]),
              forThem: words.refTheyGet,
              theirs: _all([for (final s in invites.steps) s.forFriend]),
            ),
            _MyCode(invites),
            if (invites.invitedBy case final name?) _InvitedBy(name),
            if (invites.canRedeem) UseCode(invites),
            FeltHeading(words.refHow),
            FeltNote(words.refToStash),
            for (final (at, step) in invites.steps.indexed) _Step(at + 1, step),
            FeltHeading(
              words.refFriends,
              detail: words.refCounts(
                '${invites.joined}',
                '${invites.qualified}',
              ),
            ),
            _Friends(invites.friends),
            const _Milestones(),
            FeltNote(words.refMost('${invites.most}')),
          ],
        ),
      ),
    );
  }

  static Widget _all(List<Reward> rewards) =>
      RewardView(rewards.total, isOnDark: true, isCentered: true);
}

class _MyCode extends ConsumerWidget {
  const _MyCode(this.invites);

  final Invites invites;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    if (invites.isGuest) {
      return GameButton(
        label: words.refSave,
        kind: GameButtonKind.gold,
        fullWidth: true,
        onPressed: () => AppNavigation.of(context).open(AppScreen.save.path),
      );
    }
    final code = invites.code;
    final link = InviteLink.referral(code);
    return GameCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x8,
        children: [
          SectionTitle(words.refCode),
          BigCode(
            code,
            label: words.refCodeSpoken(code.split('').join(' ')),
            onTap: () => unawaited(copyText(ref, code, words.codeCopied)),
          ),
          InviteLinks(
            code: code,
            link: link,
            title: words.refLinkTitle,
            text: words.refText(code, link),
          ),
        ],
      ),
    );
  }
}

class _InvitedBy extends StatelessWidget {
  const _InvitedBy(this.name);

  final String name;

  @override
  Widget build(BuildContext context) => GameCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SmallNote(AppLocalizations.of(context).refBy),
        Text(
          name,
          style: GameType.body(
            FontSizes.title,
            weight: GameFonts.black,
          ).copyWith(color: GameColors.of(context).ink),
        ),
      ],
    ),
  );
}

class _Step extends StatelessWidget {
  const _Step(this.number, this.step);

  final int number;
  final InviteStep step;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    return ReferralStep(
      number: number,
      title: switch (step.id) {
        'join' => words.refStepJoin,
        'play' => words.refStepPlay,
        'level' => words.refStepLevel,
        // In the server's words, for a step this version doesn't know.
        _ => step.title,
      },
      yourLabel: words.refYou,
      yours: RewardView(step.forInviter),
      theirLabel: words.refThey,
      theirs: RewardView(step.forFriend),
    );
  }
}

class _Friends extends StatelessWidget {
  const _Friends(this.friends);

  final List<InvitedFriend> friends;

  static const _lastLevel = 5;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    if (friends.isEmpty) return GameCard(child: SmallNote(words.refNobody));
    return GameCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x14,
        children: [
          for (final friend in friends)
            Row(
              key: ValueKey(friend.userId),
              spacing: Space.x12,
              children: [
                PlayerAvatar(userId: friend.userId, name: friend.name),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: Space.x4,
                    children: [
                      Text(
                        friend.name,
                        style: GameType.body(
                          FontSizes.base,
                          weight: GameFonts.black,
                        ).copyWith(color: GameColors.of(context).ink),
                      ),
                      StepTags([
                        (words.refJoined, true),
                        (words.refGames('${friend.games}'), friend.played),
                        (
                          words.refLevel(
                            '${friend.level.clamp(0, _lastLevel)}',
                          ),
                          friend.leveledUp,
                        ),
                      ]),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// The rewards for a number of friends, one tier after the other.
class _Milestones extends ConsumerWidget {
  const _Milestones();

  static const _metric = 'referrals';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final milestone = ref
        .watch(activitiesProvider)
        .value
        ?.milestones
        .where((milestone) => milestone.current.metric == _metric)
        .firstOrNull;
    if (milestone == null) return const SizedBox.shrink();
    final words = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.x10,
      children: [
        FeltHeading(words.refMilestones),
        FeltNote(words.refMilestonesNote),
        for (final tier in milestone.tiers)
          ActivityLine(
            tier,
            isLocked: tier != milestone.current,
            key: ValueKey(tier.id),
          ),
      ],
    );
  }
}
