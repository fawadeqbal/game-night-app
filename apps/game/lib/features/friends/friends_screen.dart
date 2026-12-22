import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/copies.dart';
import 'package:game_night/app/live.dart';
import 'package:game_night/app/live_search.dart';
import 'package:game_night/app/refresh.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/silenced.dart';
import 'package:game_night/app/waiting.dart';
import 'package:game_night/features/friends/invite_links.dart';
import 'package:game_night/features/friends/live_games.dart';
import 'package:game_night/features/friends/person_row.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

final _peopleProvider = copyProvider((services) => services.friends.all());
final _playedWithProvider = copyProvider(
  (services) => services.friends.suggestions(),
);

/// Finding players, requests, friends, and the player's own code.
class FriendsScreen extends ConsumerWidget {
  const FriendsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final friends = ref.watch(servicesProvider).friends;
    final live = ref.watch(liveGamesProvider).value ?? const [];
    final playedWith = [
      for (final person
          in ref.watch(_playedWithProvider).value ?? const <Person>[])
        if (!ref.watch(isBlockedProvider(person.userId))) person,
    ];
    return GamePage(
      title: words.titleFriends,
      onBack: AppNavigation.of(context).back,
      maxWidth: GamePage.mid,
      onRefresh: () => Future.wait<void>([
        refreshAll(ref),
        ref.read(_peopleProvider.notifier).refresh(),
        ref.read(_playedWithProvider.notifier).refresh(),
        ref.read(liveGamesProvider.notifier).refresh(),
      ]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x14,
        children: [
          GameCard(
            child: LiveSearch<Person>(
              label: words.friendSearch,
              hint: words.friendSearchHint,
              ask: (text) => friends.search(InviteLink.friendCodeIn(text)),
              none: words.friendNoneFound,
              row: (person) => PersonRow(person, key: ValueKey(person.userId)),
            ),
          ),
          if (live.isNotEmpty) FriendsLive(live),
          CopyArea(
            _peopleProvider,
            icon: GameIcons.friends,
            builder: _People.new,
          ),
          const _MyCode(),
          if (playedWith.isNotEmpty)
            _Group(words.friendsPlayedWith, playedWith),
        ],
      ),
    );
  }
}

/// Requests, friends with those online first, and requests sent.
class _People extends ConsumerWidget {
  const _People(this.all);

  final List<Person> all;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final online = ref.watch(onlineProvider).value?.players ?? const {};
    List<Person> those(Relation relation) =>
        friendsInOrder(all, relation: relation, online: online.keys.toSet());
    final friends = those(Relation.friend);
    final received = those(Relation.received);
    final sent = those(Relation.sent);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.x14,
      children: [
        if (received.isNotEmpty)
          _Group(words.friendRequests, received, detail: words.friendWants),
        _Group(
          words.friendsYours,
          friends,
          count: friends.isEmpty ? null : '${friends.length}',
          none: words.friendsNone,
        ),
        if (sent.isNotEmpty)
          _Group(words.friendsSent, sent, detail: words.friendWaits),
      ],
    );
  }
}

/// A card with people under a title, or [none] without anyone.
class _Group extends StatelessWidget {
  const _Group(this.title, this.people, {this.count, this.detail, this.none});

  final String title;
  final List<Person> people;
  final String? count;
  final String? detail;
  final String? none;

  @override
  Widget build(BuildContext context) {
    final none = this.none;
    return GameCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x8,
        children: [
          SectionTitle(title, count: count),
          if (people.isEmpty && none != null)
            SmallNote(none, textAlign: TextAlign.center),
          for (final person in people)
            PersonRow(person, key: ValueKey(person.userId), detail: detail),
        ],
      ),
    );
  }
}

class _MyCode extends ConsumerWidget {
  const _MyCode();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final code = ref.watch(profileProvider).value?.friendCode;
    if (code == null) return const LoadingArea(height: 184);
    final link = InviteLink.friend(code);
    return GameCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x8,
        children: [
          SectionTitle(words.friendCode),
          SmallNote(words.friendCodeNote),
          BigCode(
            code,
            label: words.friendCodeSpoken(code.split('').join(' ')),
            onTap: () => unawaited(copyText(ref, code, words.codeCopied)),
          ),
          InviteLinks(
            code: code,
            link: link,
            title: words.friendLinkTitle,
            text: words.friendLinkText(link),
          ),
        ],
      ),
    );
  }
}
