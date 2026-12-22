import 'package:gn_domain/gn_domain.dart';
import 'package:test/test.dart';

Progress _progress({
  int coins = 0,
  int gems = 0,
  int level = 1,
  int into = 0,
  int boosts = 0,
  List<DailyChallenge> challenges = const [],
}) => Progress(
  balance: Money(coins: coins, gems: gems),
  xp: (level - 1) * 100 + into,
  level: level,
  intoLevel: into,
  streak: 0,
  bestStreak: 0,
  claimedToday: false,
  freezesNeeded: 0,
  challenges: challenges,
  swapsUsed: 0,
  swapCost: SwapCost.free,
  canTopUp: false,
  boostGames: boosts,
  owned: const {},
  items: const {},
  equipped: const {},
  today: DateTime(2026, 12, 22),
);

DailyChallenge _challenge(String id, {required bool done}) => DailyChallenge(
  id: id,
  goal: 1,
  progress: done ? 1 : 0,
  xp: 30,
  coins: 0,
  done: done,
);

RoomSnapshot _room(
  List<String> ids, {
  List<String> ready = const [],
  RoomStatus status = RoomStatus.finished,
  RoomKind kind = RoomKind.casual,
  String? matchId,
}) => RoomSnapshot(
  room: Room(
    id: 'room',
    code: 'ABC234',
    game: GameKind.doubleSix,
    name: 'Friday night',
    hostId: 'ali',
    rules: const GameRules.doubleSix(),
    status: status,
    kind: kind,
    round: 1,
    maxPlayers: 8,
    updatedAt: DateTime.utc(2026, 12, 22, 18),
    matchId: matchId,
    state: {'rematch': ready},
  ),
  players: [
    for (final (seat, id) in ids.indexed)
      RoomPlayer(userId: id, name: id, seat: seat),
  ],
);

void main() {
  group('GameRewards', () {
    test('are what changed during the game', () {
      final rewards = GameRewards.between(
        _progress(
          coins: 100,
          gems: 5,
          into: 40,
          challenges: [
            _challenge('old', done: true),
            _challenge('new', done: false),
          ],
        ),
        _progress(
          coins: 150,
          gems: 5,
          into: 60,
          challenges: [
            _challenge('old', done: true),
            _challenge('new', done: true),
          ],
        ),
        waitingBefore: const WaitingCounts(stash: 1),
        waitingAfter: const WaitingCounts(stash: 3, activities: 2),
      );
      expect(rewards.earned, const Money(coins: 50));
      expect((rewards.intoLevelBefore, rewards.intoLevel), (40, 60));
      expect(rewards.challengesDone.single.id, 'new');
      expect(rewards.newInStash, 2);
      expect(rewards.activitiesReady, 2);
      expect(rewards.isLevelUp, isFalse);
      expect(rewards.isBoosted, isFalse);
    });

    test('of a new level fill its bar from the start', () {
      final rewards = GameRewards.between(
        _progress(into: 90, boosts: 2),
        _progress(level: 2, into: 10, boosts: 1),
      );
      expect(rewards.isLevelUp, isTrue);
      expect(rewards.intoLevelBefore, 0);
      expect(rewards.isBoosted, isTrue);
    });

    test('are never negative', () {
      final rewards = GameRewards.between(
        _progress(coins: 500),
        _progress(coins: 100),
      );
      expect(rewards.earned, const Money());
    });
  });

  group('Rematch', () {
    Rematch of(
      List<String> ids, {
      List<String> ready = const [],
      RoomBots bots = const RoomBots(),
    }) => Rematch(
      _room(ids, ready: ready),
      userId: 'ali',
      bots: bots,
    );

    test('needs someone else', () {
      expect(of(['ali']).step, RematchStep.alone);
      expect(of(['ali', 'sara']).step, RematchStep.open);
    });

    test('says who asked and who is still thinking', () {
      final rematch = of(['ali', 'sara', 'omar'], ready: ['sara']);
      expect(rematch.step, RematchStep.asked);
      expect(rematch.askers.single.userId, 'sara');
      expect(rematch.undecided.single.userId, 'omar');
    });

    test('waits once this player is in, whoever asked first', () {
      expect(
        of(['ali', 'sara'], ready: ['sara', 'ali']).step,
        RematchStep.waiting,
      );
    });

    test('never waits for a bot', () {
      final rematch = of(['ali', 'bot'], bots: const RoomBots(ids: {'bot'}));
      expect(rematch.step, RematchStep.open);
      expect(rematch.undecided, isEmpty);
      expect(rematch.isIn(rematch.others.single), isTrue);
    });
  });

  group('A finished room closes', () {
    Duration? after(RoomSnapshot room) =>
        room.room.closesAt?.difference(room.room.updatedAt);

    test('later for friends than after a quick match', () {
      expect(after(_room(['ali'])), const Duration(minutes: 15));
      expect(
        after(_room(['ali'], kind: RoomKind.quick)),
        const Duration(minutes: 5),
      );
      expect(after(_room(['ali'], matchId: 'm')), const Duration(minutes: 60));
    });

    test('only once it is finished', () {
      expect(after(_room(['ali'], status: RoomStatus.playing)), isNull);
    });
  });
}
