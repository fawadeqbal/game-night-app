import 'dart:typed_data';

import 'package:gn_core/gn_core.dart';
import 'package:gn_data/gn_data.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:http/http.dart' as http;
import 'package:test/test.dart';

import 'harness.dart';

void playerContracts() {
  late Player ali;
  late Player sara;

  setUpAll(() async {
    [ali, sara] = await Future.wait([Player.join('Ali'), Player.join('Sara')]);
  });
  tearDownAll(() => Future.wait([ali.dispose(), sara.dispose()]));

  test('copies asked for together come in one trip', () async {
    final alone = (await ali.progress.mine().load()).value;
    final (progress, stash, prices) = await (
      ali.progress.mine().load(),
      ali.rewards.stash().load(),
      ali.store.prices().load(),
    ).wait;
    expect(progress.value.balance.coins, alone.balance.coins);
    expect(stash.isOk, isTrue);
    expect(prices.isOk, isTrue);
  });

  test('profile, looks and standing', () async {
    final mine = (await ali.profiles.mine().load()).value;
    expect(mine.userId, ali.id);
    expect(mine.friendCode, isNotEmpty);

    final seen = (await sara.profiles.player(ali.id).load()).value!;
    expect(seen.relation, Relation.none);
    expect(seen.name, mine.name);
    expect(
      (await ali.profiles.standing(sara.id).load()).value.players,
      isPositive,
    );
    expect((await ali.profiles.headToHead(sara.id).load()).value.games, 0);
    expect(
      (await ali.profiles.looks([ali.id, sara.id])).value.keys,
      containsAll([ali.id, sara.id]),
    );
    expect((await ali.profiles.photos([sara.id])).value, isEmpty);
    expect((await sara.history.ofPlayer(ali.id)).value, isEmpty);

    if (Stack.hasStorage) {
      // The smallest JPEG header: storage goes by the type it is given.
      final jpeg = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xD9]);
      final photo = (await ali.profiles.setPhoto(jpeg)).value;
      expect((await sara.profiles.photos([ali.id])).value, {ali.id: photo});
      final shown = await http.get(ali.profiles.photoUrl(photo));
      expect(shown.bodyBytes, jpeg);
      (await ali.profiles.removePhoto(photo)).value;
    } else {
      (await ali.profiles.removePhoto('${ali.id}/1.jpg')).value;
    }
    expect((await ali.profiles.mine().load()).value.photo, isNull);
    await ali.profiles.setFriendsCanWatch(allowed: false);
    await ali.sendActions();
    expect((await ali.profiles.friendsCanWatch().load()).value, isFalse);
    expect(
      (await ali.profiles.report(sara.id, ReportReason.other)).value,
      isTrue,
    );
  });

  test('daily reward, top-up, challenges and wallet', () async {
    final before = (await sara.progress.mine().load()).value;
    expect(before.claimedToday, isFalse);
    expect(before.challenges, hasLength(3));
    final reward = (await sara.progress.claimDaily()).value;
    expect(reward.day, 1);
    expect((await sara.progress.claimDaily()).failure, isA<RuleFailure>());
    expect((await sara.progress.mine().load()).value.claimedToday, isTrue);

    await sara.give(coins: 50);
    expect((await sara.progress.claimTopUp()).value.balance.coins, 200);
    final open = before.challenges.firstWhere((c) => !c.done);
    final swapped = (await sara.progress.swapChallenge(open.id)).value;
    expect(swapped.challenges.map((c) => c.id), isNot(contains(open.id)));
    expect(swapped.swapsUsed, 1);

    final wallet = (await sara.progress.wallet()).value;
    expect(wallet.first.reason, 'topup');
    expect((await sara.progress.wallet(before: wallet.last.id)).value, isEmpty);
    (await sara.history.diceFairness()).value;
  });

  test('Lucky dice: kept dice stay, and the play is there again', () async {
    final play = (await sara.progress.startLucky()).value;
    expect(play.dice, hasLength(3));
    expect((play.rollsLeft, play.playsLeft, play.isDone), (2, 2, false));
    final again = (await sara.progress.rollLucky(play.id, {0, 2})).value;
    expect((again.dice[0], again.dice[2]), (play.dice[0], play.dice[2]));
    final open = (await sara.progress.mine().load()).value.lucky;
    expect(open?.dice, again.dice);
    expect(open?.rollsLeft, 1);
    final done = (await sara.progress.cashLucky(play.id)).value;
    expect(done.isDone, isTrue);
    expect((done.hand, done.reward.money), (again.hand, again.reward.money));
    expect((await sara.progress.mine().load()).value.lucky, isNull);
  });

  test('buying, wearing and opening', () async {
    await ali.give(coins: 100000, gems: 1000);
    final prices = (await ali.store.prices().load()).value;
    final store = (await ali.store.store().load()).value;
    expect(prices.dailyCoins, hasLength(7));
    expect((await ali.store.boxOdds().load()).value, hasLength(3));

    LookId cheapest(int? Function(LookPrice price) of, Set<LookId> not) =>
        prices.looks.entries
            .where((e) => !e.value.retired && e.value.level == null)
            .where((e) => (of(e.value) ?? 0) > 0 && !not.contains(e.key))
            .reduce((a, b) => of(a.value)! <= of(b.value)! ? a : b)
            .key;

    final deal = store.deals.firstWhere((deal) => !deal.owned).look;
    expect((await ali.store.buyDeal(deal)).value.owned, contains('$deal'));
    final look = cheapest((price) => price.coins, {deal});
    expect((await ali.store.buyLook(look)).value.owned, contains('$look'));
    final gemmed = prices.looks.entries.where(
      (e) => !e.value.retired && (e.value.gems ?? 0) > 0,
    );
    if (gemmed.isNotEmpty) {
      final byGems = cheapest((price) => price.gems, {deal, look});
      (await ali.store.buyLook(byGems, withGems: true)).value;
    } else {
      (await ali.store.buyLook(look, withGems: true)).failure;
    }
    if (look.kind != 'stickers') {
      await ali.store.wear(look);
      await ali.sendActions();
      final worn = (await ali.progress.mine().load()).value;
      expect(worn.equipped[look.kind], look.id);
    }

    final boosted = (await ali.store.buyItem('boost', count: 2)).value;
    expect(boosted.items['boost'], 2);
    (await ali.store.buyItem('freeze', withGems: true)).value;
    expect((await ali.store.useItem('boost')).value.boostGames, isPositive);
    final coins = (await ali.progress.mine().load()).value.balance.coins;
    expect(
      (await ali.store.swapGemsForCoins()).value.balance.coins,
      greaterThan(coins),
    );
    (await ali.store.takeGift()).value;

    final box = store.offers.firstWhere(
      (offer) => offer.reward.items.containsKey(BoxKind.lucky.itemId),
    );
    (await ali.store.buyOffer(box.id)).value;
    final opened = (await ali.store.openBox(BoxKind.lucky)).value;
    expect(opened.reward, isNot(const Reward()));
  });

  test('training', () async {
    final before = (await sara.training.mine().load()).value;
    expect(before.stars, isEmpty);
    expect(before.prizes, hasLength(3));

    // The server plays the shots again with the same outcome as the app.
    for (final lesson in CarromLessons.all) {
      final won = (await sara.training.save(lesson.id, [
        for (final shot in lesson.answer) shot.toMap(),
      ])).value;
      expect(
        won,
        lesson == CarromLessons.of(lesson.stage).last
            ? before.prizes[lesson.stage - 1]
            : 0,
        reason: lesson.id,
      );
    }
    final after = (await sara.training.mine().load()).value;
    expect(after.stars.values, everyElement(CarromLesson.mostStars));
    expect(after.stars, hasLength(CarromLessons.all.length));
    expect(after.paid, {
      for (final (at, coins) in before.prizes.indexed) at + 1: coins,
    });

    final last = CarromLessons.of(1).last;
    expect(
      (await sara.training.save(last.id, [
        for (final shot in last.answer) shot.toMap(),
      ])).value,
      0,
      reason: 'a stage pays once',
    );
    expect(
      (await ali.training.save(last.id, [last.answer.first.toMap()])).failure,
      isA<RuleFailure>(),
    );
  });

  test('the Daily Shot', () async {
    final lesson = CarromLessons.all.first;
    // Its shots are loaded by hand, so a new stack has none.
    String at(int days) => DateTime.now()
        .toUtc()
        .add(Duration(hours: 5, days: days))
        .toIso8601String()
        .substring(0, 10);
    for (final day in [at(-1), at(0), at(1)]) {
      if (await Stack.admin('GET', '/rest/v1/daily_shots?day=eq.$day') ==
          '[]') {
        await Stack.admin('POST', '/rest/v1/daily_shots', {
          'day': day,
          'pieces': [
            for (final piece in lesson.pieces) [piece.id, piece.x, piece.y],
          ],
          'par': 1,
          'answer': [for (final shot in lesson.answer) shot.toMap()],
        });
      }
    }

    final before = (await sara.dailyShot.mine().load()).value;
    final today = before.today!;
    expect(today.pieces, lesson.pieces);
    expect(before.ends!.isAfter(DateTime.now()), isTrue);
    expect(before.last!.answer, hasLength(1));
    expect(before.tries, isEmpty);
    expect(before.best, isNull);

    // One that solves nothing, then the answer, which the server plays again.
    final answer = [for (final shot in lesson.answer) shot.toMap()];
    expect(
      (await sara.dailyShot.save(today.day, [
        {...answer.single, 'vy': -300.0},
      ])).value,
      (coins: 0, bonus: 0),
    );
    expect((await sara.dailyShot.save(today.day, answer)).value, (
      coins: before.coins,
      bonus: 0,
    ));
    expect((await sara.dailyShot.save(today.day, answer)).value, (
      coins: 0,
      bonus: 0,
    ), reason: 'a day pays once');
    final after = (await sara.dailyShot.mine().load()).value;
    expect(after.tries, [(shots: 1, stars: 0), (shots: 1, stars: 3)]);
    expect((after.best!.attempt, after.best!.stars, after.streak), (2, 3, 1));

    final board = (await sara.dailyShot.board(today.day).load()).value;
    expect(board.friends.single.userId, sara.id);
    expect(board.everyone.map((row) => row.userId), contains(sara.id));

    expect((await sara.dailyShot.remind(isOn: false)).isOk, isTrue);
    expect((await sara.dailyShot.mine().load()).value.hasReminder, isFalse);
    expect(
      (await sara.dailyShot.save('2026-01-01', answer)).failure,
      isA<RuleFailure>(),
    );
  });

  test('stash, activities, calendar and invites', () async {
    final activities = (await ali.rewards.activities().load()).value;
    expect(activities.all, isNotEmpty);
    final notDone = activities.all.firstWhere((a) => a.progress < a.goal);
    expect(
      (await ali.rewards.collectActivity(notDone.id)).failure,
      isA<RuleFailure>(),
    );
    final day = (await ali.rewards.collectCalendar()).value;
    expect(day.day, 1);
    expect((await ali.rewards.calendar().load()).value.claims, 1);

    final code = (await ali.rewards.invites().load()).value.code;
    final redeemed = (await sara.rewards.redeemInvite(code)).value;
    expect(redeemed.canRedeem, isFalse);
    expect(redeemed.invitedBy, ali.name);
    expect(
      (await ali.rewards.invites().load()).value.friends.single.userId,
      sara.id,
    );

    final stash = (await sara.rewards.stash().load()).value;
    expect(stash.waiting, isNotEmpty, reason: 'the invite gift');
    final first = stash.waiting.first;
    expect((await sara.rewards.collect(first.id)).value, first.reward);
    (await sara.rewards.collectAll()).value;
    expect((await sara.rewards.stash().load()).value.waiting, isEmpty);
  });

  test('a new phone gets a copy of everything', () async {
    for (final job in PlayerSync(ali.backend).jobs) {
      final result = await job.run();
      expect(result.isOk, isTrue, reason: '${job.name}: $result');
    }
    expect(await ali.progress.watchWallet().first, isNotEmpty);
    expect((await ali.store.store().watch().first)?.value.offers, isNotEmpty);
  });

  test("app settings, and the server's clock", () async {
    final config = (await ali.config.current().load()).value;
    expect(config.games.keys, containsAll(GameKind.values));
    expect(config.tables, isNotEmpty);
    final emotes = (await ali.config.emotes().load()).value;
    expect(
      emotes.map((emote) => emote.id),
      containsAll(QuickEmote.builtIn.map((emote) => emote.id)),
    );
    final clock = ServerClock(ali.backend);
    await clock.sync();
    expect(
      clock.now().difference(const SystemClock().now()).inSeconds.abs(),
      lessThan(60),
    );
  });
}
