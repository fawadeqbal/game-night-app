import 'package:gn_core/gn_core.dart';
import 'package:gn_data/gn_data.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:test/test.dart';

import 'harness.dart';

void socialContracts() {
  late Player ali;
  late Player sara;

  setUpAll(() async {
    [ali, sara] = await Future.wait([Player.join('Ali'), Player.join('Sara')]);
  });
  tearDownAll(() => Future.wait([ali.dispose(), sara.dispose()]));

  test('from strangers to friends who invite and watch', () async {
    final code = (await sara.profiles.mine().load()).value.friendCode;
    expect((await ali.friends.byCode(code)).value?.userId, sara.id);
    expect((await ali.friends.byCode('ZZZZZZ')).value, isNull);
    final found = (await ali.friends.search(sara.name)).value;
    expect(found.map((p) => p.userId), contains(sara.id));
    (await ali.friends.suggestions().load()).value;

    await ali.befriend(sara);
    expect(
      (await ali.friends.all().load()).value.single.relation,
      Relation.friend,
    );

    final room = (await ali.rooms.create(const GameRules.kat())).value;
    (await ali.friends.invite(sara.id, code: room)).value;
    final invite = (await sara.friends.invites().load()).value.single;
    expect(invite.code, room);
    expect(invite.isTournament, isFalse);
    await sara.friends.dismissInvite(invite.id);
    await sara.sendActions();
    expect(
      (await sara.friends.invites().load()).value.single.dismissed,
      isTrue,
    );
    await sara.friends.declineInvite(invite.id);
    await sara.sendActions();
    expect((await sara.friends.invites().load()).value, isEmpty);
    (await sara.friends.gamesToWatch().load()).value;

    final page = (await sara.inbox.page()).value;
    expect(page.items, isNotEmpty);
    expect((await sara.inbox.unread()).value, isPositive);
    Future<void> syncInbox() async {
      final jobs = PlayerSync(sara.backend).jobs;
      (await jobs.singleWhere((job) => job.name == 'notif_list').run()).value;
    }

    await syncInbox();
    final id = page.items.first.id;
    await sara.inbox.markRead([id]);
    await sara.inbox.hide([id]);
    await sara.inbox.hide([id], hidden: false);
    await sara.inbox.markPathRead('/friends');
    await sara.inbox.markAllRead();
    await sara.sendActions();
    expect((await sara.inbox.unread()).value, 0);
    expect(await sara.inbox.clearRead(), isNotEmpty);
    await sara.sendActions();
    await syncInbox();
    expect(await sara.inbox.watch().first, isEmpty);
    (await sara.inbox.waiting().load()).value;

    await ali.friends.remove(sara.id);
    await ali.sendActions();
    expect((await ali.friends.all().load()).value, isEmpty);
  });

  test('a block ends a friendship and keeps the two apart', () async {
    await ali.befriend(sara);
    (await ali.friends.block(sara.id, isOn: true)).value;
    expect((await ali.friends.blocked().load()).value.single.userId, sara.id);
    expect((await ali.friends.all().load()).value, isEmpty);
    expect((await sara.friends.all().load()).value, isEmpty);
    // The other one can't find out, only that it doesn't work.
    expect((await sara.friends.blocked().load()).value, isEmpty);
    final asked = await sara.backend.run('friend_request', {'p_user': ali.id});
    expect(asked.failureOrNull, isA<RuleFailure>());
    expect((await ali.friends.all().load()).value, isEmpty);

    (await ali.friends.block(sara.id, isOn: false)).value;
    expect((await ali.friends.blocked().load()).value, isEmpty);
    await ali.befriend(sara);
    await ali.friends.remove(sara.id);
    await ali.sendActions();
  });

  test('a club from start to handing it over', () async {
    final name = 'Club ${Player.unique(5)}';
    final code = (await ali.clubs.create(
      name: name,
      tag: Player.unique(4),
      emblem: ClubEmblem.lion,
    )).value;
    final preview = (await sara.clubs.preview(code)).value!;
    expect(preview.inAClub, isFalse);
    expect(preview.badge.emblem, ClubEmblem.lion);
    (await sara.clubs.join(code)).value;
    final club = (await ali.clubs.club().load()).value!;
    expect(club.members, hasLength(2));
    expect((await ali.clubs.search(name)).value.single.id, club.badge.id);
    (await ali.clubs.standings().load()).value;
    (await ali.clubs.makeOwner(sara.id)).value;
    (await sara.clubs.remove(ali.id)).value;

    (await ali.clubs.create(
      name: 'Club ${Player.unique(5)}',
      tag: Player.unique(4),
      emblem: ClubEmblem.star,
    )).value;
    final derby = (await ali.clubs.challenge(
      club.badge.id,
      const GameRules.kat(),
    )).value;
    final detail = (await ali.tournaments.byCode(derby)).value!;
    expect(detail.tournament.format, TournamentFormat.clubs);
    expect(detail.tournament.clubs?.clubBId, club.badge.id);
    (await sara.clubs.leave()).value;
    (await ali.clubs.leave()).value;
  });

  test('a tournament from sign-up to its champion', () async {
    final cups = ali.tournaments;
    final code = (await cups.create(
      name: 'Cup',
      rules: const GameRules.kat(),
      maxPlayers: 4,
    )).value;
    final id = (await cups.byCode(code)).value!.tournament.id;
    (await cups.update(
      id,
      name: 'Friday Cup',
      rules: const GameRules.kat(pieces: 6),
      maxPlayers: 8,
    )).value;
    (await cups.setFee(id, 0)).value;
    (await cups.setPublic(id, public: true)).value;
    final at = const SystemClock().now().add(const Duration(hours: 2));
    (await cups.schedule(id, at)).value;
    expect((await cups.byCode(code)).value!.tournament.startsAt, isNotNull);
    (await cups.schedule(id, null)).value;

    final preview = (await sara.tournaments.preview(code)).value!;
    expect(preview.name, 'Friday Cup');
    expect(preview.canJoin, isTrue);
    expect(
      (await sara.tournaments.open().load()).value.map(
        (t) => t.tournament.code,
      ),
      contains(code),
    );
    (await sara.tournaments.join(code)).value;
    (await sara.tournaments.leave(id)).value;
    (await sara.tournaments.join(code)).value;
    (await cups.remove(id, sara.id)).value;
    (await sara.tournaments.join(code)).value;
    (await cups.start(id)).value;

    final mine = (await cups.mine().load()).value.first;
    expect(mine.isMyTurn, isTrue);
    expect(mine.players, 2);
    final match = (await cups.byCode(code)).value!.nextFor(ali.id)!;
    expect((await cups.openRoom(match.id!)).value, isNull);
    final room = (await cups.matchRoom(match.id!)).value;
    expect((await sara.tournaments.openRoom(match.id!)).value, room);
    expect((await cups.ofMatch(match.id!)).value!.tournament.code, code);
    expect((await sara.tournaments.matchRoom(match.id!)).value, room);
    expect(
      (await ali.ongoing.now()).value,
      contains(
        isA<OngoingMatch>().having((m) => m.tournamentCode, 'code', code),
      ),
    );
    (await cups.award(match.id!, winnerId: ali.id)).value;
    // What is left is the lobby or nothing, never a finished match.
    expect(
      (await ali.ongoing.now()).value,
      isNot(contains(isA<OngoingMatch>())),
    );

    final card = (await cups.card(id)).value!;
    expect(card.tournament.status, TournamentStatus.finished);
    expect(card.tournament.championId, ali.id);
    expect(card.matches.single.winnerId, ali.id);
  });

  test('seasons and leaderboards', () async {
    final season = (await ali.seasons.current().load()).value;
    expect(season.place, isNull);
    (await ali.seasons.standings().load()).value;
    (await ali.seasons.standings(friendsOnly: true).load()).value;
    (await ali.seasons.history().load()).value;
    expect((await ali.seasons.news()).value, isEmpty);
    expect((await ali.seasons.rules().load()).value.rewards, hasLength(4));
    for (final scope in LeaderboardScope.values) {
      (await ali.seasons.leaderboard(GameKind.kat, scope: scope).load()).value;
    }
    (await ali.seasons.doubleSixLengths().load()).value;
  });

  test('a tournament that comes back every week', () async {
    final Player(:tournaments, :weeklyCups) = ali;
    final code = (await tournaments.create(
      name: 'Friday cup',
      rules: const GameRules.kat(),
      maxPlayers: 4,
    )).value;
    final id = (await tournaments.byCode(code)).value!.tournament.id;
    final early = await weeklyCups.make(id, zone: 'Asia/Karachi');
    expect(early.failureOrNull, isA<RuleFailure>());

    final at = DateTime.now().add(const Duration(days: 2));
    (await tournaments.schedule(id, at)).value;
    (await weeklyCups.make(id, zone: 'Asia/Karachi')).value;
    (await sara.tournaments.join(code)).value;

    final weekly = (await sara.weeklyCups.mine().load()).value.single;
    expect(weekly.hostId, ali.id);
    expect(weekly.code, code);
    expect(weekly.nextAt.difference(at).abs(), lessThan(_aSecond));
    expect((weekly.isOn, weekly.isInvited), (true, true));
    expect(weekly.champions, isEmpty);

    (await sara.weeklyCups.setInvited(weekly.id, isInvited: false)).value;
    expect(
      (await sara.weeklyCups.mine().load()).value.single.isInvited,
      isFalse,
    );
    final notTheirs = await sara.weeklyCups.stop(weekly.id);
    expect(notTheirs.failureOrNull, isA<RuleFailure>());
    (await weeklyCups.setOn(weekly.id, isOn: false)).value;
    expect((await weeklyCups.mine().load()).value.single.isOn, isFalse);
    (await weeklyCups.stop(weekly.id)).value;
    expect((await weeklyCups.mine().load()).value, isEmpty);
    // This week's is still there.
    expect((await tournaments.byCode(code)).value, isNotNull);
    (await tournaments.leave(id)).value;
  });
}

const _aSecond = Duration(seconds: 1);
