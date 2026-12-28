import 'dart:async';
import 'dart:ui' show Color;

import 'package:flutter_test/flutter_test.dart';
import 'package:game_night/app/alert_phone.dart';
import 'package:game_night/app/services.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_nearby/testing.dart';

import 'fake_clubs.dart';
import 'fake_daily_shot.dart';
import 'fake_friends.dart';
import 'fake_home_widgets.dart';
import 'fake_kept.dart';
import 'fake_moves.dart';
import 'fake_notifications.dart';
import 'fake_profile.dart';
import 'fake_rooms.dart';
import 'fake_sounds.dart';
import 'fake_store.dart';
import 'fake_support.dart';
import 'fake_tournaments.dart';
import 'fake_training.dart';
import 'fake_voice.dart';
import 'fake_weekly_cups.dart';

export 'fake_clubs.dart';
export 'fake_daily_shot.dart';
export 'fake_friends.dart';
export 'fake_home_widgets.dart';
export 'fake_kept.dart';
export 'fake_profile.dart';
export 'fake_rooms.dart';
export 'fake_store.dart';
export 'fake_support.dart';
export 'fake_tournaments.dart';
export 'fake_training.dart';

const guest = Account(id: 'guest', isGuest: true);
const ali = Account(
  id: 'ali',
  isGuest: false,
  email: 'ali@example.com',
  chosenName: 'Ali',
);

final class FakeAuth extends Fake implements AuthRepository {
  FakeAuth([Account? account]) : account = Watched(account);

  final Watched<Account?> account;

  @override
  Account? get current => account.value;

  /// What the next call fails with.
  Failure? failure;

  /// Each call, such as `code ali@example.com`.
  final calls = <String>[];

  @override
  Stream<Account?> watch() => account.watch();

  Future<Result<T>> _answer<T>(String call, T Function() value) async {
    calls.add(call);
    // Long enough to see the button wait.
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final failure = this.failure;
    this.failure = null;
    return failure == null ? Ok(value()) : Err(failure);
  }

  @override
  Future<Result<void>> deleteAccount({String? photo}) =>
      _answer('delete $photo', () => account.value = null);

  @override
  Future<Result<void>> sendCode(String email) => _answer('code $email', () {});

  @override
  Future<Result<Account>> verifyCode({
    required String email,
    required String code,
  }) => _answer('verify $email $code', () => account.value = ali);

  @override
  Future<Result<Account>> playAsGuest() =>
      _answer('guest', () => account.value = guest);

  @override
  Future<Result<Account>> sendUpgradeCode(String email, {String? name}) =>
      _answer(
        'save $email $name',
        () => account.value = account.value!.copyWith(
          pendingEmail: email,
          chosenName: name ?? account.value!.chosenName,
        ),
      );

  @override
  Future<Result<Account>> verifyUpgradeCode({
    required String email,
    required String code,
  }) => _answer(
    'keep $email $code',
    () => account.value = account.value!.copyWith(
      isGuest: false,
      upgrading: true,
      email: email,
      pendingEmail: null,
    ),
  );

  @override
  Future<Result<Account>> setName(String name) => _answer(
    'name $name',
    () => account.value = account.value!.copyWith(
      chosenName: name,
      upgrading: false,
    ),
  );

  @override
  Future<void> signOut() async {
    calls.add('sign out');
    account.value = null;
  }
}

final class FakeConfig implements ConfigRepository {
  final kept = FakeKept<AppConfig>();

  @override
  Kept<AppConfig> current() => kept;

  final keptEmotes = FakeKept<List<QuickEmote>>();

  @override
  Kept<List<QuickEmote>> emotes() => keptEmotes;
}

final class FakeConnectivity implements Connectivity {
  final online = Watched(true);

  @override
  bool get isOnline => online.value;

  @override
  Stream<bool> watch() => online.watch();
}

final class FakeDevices implements DevicesRepository {
  int told = 0;

  @override
  Future<Result<void>> tell() async {
    told++;
    return const Ok(null);
  }
}

/// A browser that can show notifications while the game is closed.
final class FakeAlertPhone implements AlertPhone {
  /// None, as on a phone, unless a test says so.
  @override
  AlertAccess access = AlertAccess.missing;

  @override
  Future<void> look() async {}

  /// What the player says when the browser asks.
  AlertAccess answer = AlertAccess.allowed;

  /// Why the browser can't, though it is allowed to.
  Failure? failure;

  /// Google answers once this completes.
  Future<void>? wait;
  AlertAddress? held;
  int asked = 0;
  final tapped = Watched<String?>(null);

  static const place = AlertAddress(
    endpoint: 'https://push.example/1',
    publicKey: 'key',
    secret: 'secret',
  );

  @override
  Future<Result<AlertAddress?>> turnOn() async {
    if (access == AlertAccess.askable) {
      asked++;
      access = answer;
    }
    await wait;
    if (failure case final failure?) return Err(failure);
    return Ok(held = access == AlertAccess.allowed ? place : null);
  }

  @override
  Future<AlertAddress?> address() async => held;

  @override
  Future<void> turnOff() async => held = null;

  @override
  Stream<String> get opened =>
      tapped.watch().where((link) => link != null).cast();
}

final class FakeAlerts implements AlertsRepository {
  /// What the server was told, such as `save`.
  final told = <String>[];
  Failure? failure;

  Future<Result<void>> _tell(String what) async {
    told.add(what);
    return failure == null ? const Ok(null) : Err(failure!);
  }

  @override
  Future<Result<void>> save(AlertAddress address) => _tell('save');

  @override
  Future<Result<void>> remove(AlertAddress address) => _tell('remove');
}

final class FakeProgress extends Fake implements ProgressRepository {
  final kept = FakeKept<Progress>();

  /// The wallet kept on this phone, newest first.
  final walletKept = Watched<List<WalletEntry>>(const []);

  /// Each call, such as `top up`.
  final done = <String>[];

  @override
  Kept<Progress> mine() => kept;

  Failure? failure;

  Future<Result<T>> _do<T>(String what, T answer) async {
    if (failure case final failure?) return Err(failure);
    done.add(what);
    return Ok(answer);
  }

  /// What the daily reward gives.
  DailyReward daily = const DailyReward(
    day: 1,
    money: Money(coins: 20),
    xp: 0,
    streak: 1,
    freezesUsed: 0,
  );

  @override
  Future<Result<DailyReward>> claimDaily() => _do('daily', daily);

  /// The answers to rolling and cashing in, in order.
  final plays = <LuckyPlay>[];

  @override
  Future<Result<LuckyPlay>> startLucky() => _do('start', plays.removeAt(0));

  @override
  Future<Result<LuckyPlay>> rollLucky(String playId, Set<int> kept) =>
      _do('roll $playId keeping ${kept.join(' ')}', plays.removeAt(0));

  @override
  Future<Result<LuckyPlay>> cashLucky(String playId) =>
      _do('cash $playId', plays.removeAt(0));

  @override
  Future<Result<Progress>> swapChallenge(String challengeId) =>
      _do('swap $challengeId', kept.value!);

  @override
  Stream<List<WalletEntry>> watchWallet() => walletKept.watch();

  @override
  Future<Result<Progress>> claimTopUp() async {
    done.add('top up');
    return Ok(kept.value!);
  }
}

final class FakeHistory extends Fake implements HistoryRepository {
  Result<DiceFairness>? fairness;

  /// The games kept on this phone, newest first.
  final kept = Watched<List<GameRecord>>(const []);

  /// Anyone's games with others.
  List<PastGame> theirs = const [];

  @override
  Future<Result<List<PastGame>>> ofPlayer(String userId) async => Ok(theirs);

  @override
  Stream<List<GameRecord>> watchMine() => kept.watch();

  /// The game a room just finished.
  GameRecord? record;

  @override
  Future<Result<GameRecord?>> ofRoom(
    String roomId, {
    required int round,
  }) async => Ok(record);

  /// All games of a room.
  List<GameRecord> inRoom = const [];

  @override
  Future<Result<List<GameRecord>>> earlierIn(
    String roomId, {
    required int round,
    int limit = 5,
  }) async => Ok([
    for (final game in inRoom)
      if (game.round <= round) game,
  ]);

  /// Why [game] can't be had now.
  Failure? failure;

  @override
  Future<Result<GameRecord?>> game(String id) async =>
      failure == null ? Ok(record) : Err(failure!);

  /// What was asked, newest last.
  final asked = <(GameKind?, int)>[];

  @override
  Future<Result<DiceFairness>> diceFairness({
    GameKind? game,
    int days = 30,
  }) async {
    asked.add((game, days));
    return fairness ?? const Err(NetworkFailure(''));
  }
}

final class FakeRewards extends Fake implements RewardsRepository {
  final invited = FakeKept<Invites>();

  /// The codes used.
  final codes = <String>[];

  @override
  Kept<Invites> invites() => invited;

  @override
  Future<Result<Invites>> redeemInvite(String code) async {
    if (failure case final failure?) return Err(failure);
    codes.add(code);
    return Ok(invited.value!);
  }

  final month = FakeKept<RewardCalendar>();

  @override
  Kept<RewardCalendar> calendar() => month;

  final waiting = FakeKept<Stash>();
  final collected = <int>[];
  Failure? failure;

  @override
  Kept<Stash> stash() => waiting;

  /// What collecting gives.
  Reward gives = const Reward();

  /// The activities collected, and `all`.
  final taken = <String>[];

  final kept = FakeKept<Activities>();

  @override
  Kept<Activities> activities() => kept;

  Future<Result<Reward>> _take(String what) async {
    if (failure case final failure?) return Err(failure);
    taken.add(what);
    return Ok(gives);
  }

  @override
  Future<Result<CalendarDay>> collectCalendar() async =>
      (await _take('calendar'))
          .map((reward) => CalendarDay(day: 9, reward: reward, rare: false));

  @override
  Future<Result<Reward>> collectAll() => _take('all');

  @override
  Future<Result<Reward>> collectActivity(String activityId) =>
      _take(activityId);

  @override
  Future<Result<Reward>> collect(int stashId) async {
    if (failure case final failure?) return Err(failure);
    collected.add(stashId);
    return Ok(gives);
  }
}

final class FakeOnline implements OnlineRepository {
  final everyone = Watched<Online?>(null);
  Doing? doing;

  /// How many listen, which is what shows this player as online.
  int listeners = 0;

  @override
  Stream<Online?> watch() => Stream.multi((listener) {
    listeners++;
    final changes = everyone.watch().listen(listener.add);
    listener.onCancel = () {
      listeners--;
      return changes.cancel();
    };
  });

  /// Who changed their looks.
  final looks = Watched<String>('');

  @override
  Stream<String> get restyled => looks.watch();

  @override
  void tell(Doing doing) => this.doing = doing;
}

final class FakeMatchmaking extends Fake implements MatchmakingRepository {
  List<GameTraffic> games = [];
  int asked = 0;

  /// How busy the tables of every game are.
  List<TableTraffic> busy = [];

  /// The searches, as `kat 100` or `snakes 100 hard`.
  final finds = <String>[];
  String code = 'ABC234';
  Failure? failure;

  /// Holds the answer to a search until it is done.
  Completer<void>? wait;

  /// The server still has the search.
  bool isKept = true;
  int kept = 0;

  @override
  Future<Result<List<GameTraffic>>> traffic() async {
    asked++;
    return Ok(games);
  }

  @override
  Future<Result<List<TableTraffic>>> tables(GameKind game) async => Ok(busy);

  @override
  Future<Result<String>> find(
    GameKind game, {
    bool ranked = false,
    int stake = 0,
    SnakesLevel? level,
  }) async {
    finds.add([game.id, if (ranked) 'ranked', stake, ?level?.name].join(' '));
    await wait?.future;
    return switch (failure) {
      final failure? => Err(failure),
      null => Ok(code),
    };
  }

  @override
  Future<Result<bool>> keepWaiting(String roomId) async {
    kept++;
    return Ok(isKept);
  }
}

final class FakeOngoing implements OngoingRepository {
  List<Ongoing> going = [];
  int asked = 0;

  @override
  Future<Result<List<Ongoing>>> now() async {
    asked++;
    return Ok(going);
  }
}

final class FakeSeasons extends Fake implements SeasonsRepository {
  final kept = FakeKept<RankedSeason>();
  final keptRules = FakeKept<SeasonRules>();
  final keptHistory = FakeKept<List<PastSeason>>();
  final _tables = <(String?, bool), FakeKept<List<SeasonRow>>>{};
  List<SeasonResult> ended = const [];

  FakeKept<List<SeasonRow>> table(String season, {bool friendsOnly = false}) =>
      _tables.putIfAbsent((season, friendsOnly), FakeKept.new);

  @override
  Kept<RankedSeason> current() => kept;

  @override
  Kept<SeasonRules> rules() => keptRules;

  @override
  Kept<List<PastSeason>> history({int limit = 12}) => keptHistory;

  @override
  Kept<List<SeasonRow>> standings({
    String? season,
    bool friendsOnly = false,
    int limit = 100,
  }) => table(season!, friendsOnly: friendsOnly);

  /// Every leaderboard that was asked for, by game.
  final boards = <GameKind, FakeKept<List<LeaderboardRow>>>{};
  final lengths = FakeKept<Map<int, int>>();

  /// The last one, to see what was asked.
  ({DateTime? since, LeaderboardScope scope, int? rolls})? asked;

  @override
  Kept<List<LeaderboardRow>> leaderboard(
    GameKind game, {
    DateTime? since,
    LeaderboardScope scope = LeaderboardScope.all,
    int? results,
  }) {
    asked = (since: since, scope: scope, rolls: results);
    return boards.putIfAbsent(game, FakeKept.new);
  }

  @override
  Kept<Map<int, int>> doubleSixLengths() => lengths;

  @override
  Future<Result<List<SeasonResult>>> news() async {
    final told = ended;
    ended = const [];
    return Ok(told);
  }
}

final class FakeOutbox extends Fake implements Outbox {
  final _refusals = Watched<RefusedAction?>(null);

  void refuse(RefusedAction action) => _refusals.value = action;

  @override
  Stream<RefusedAction> get refused =>
      _refusals.watch().where((action) => action != null).cast();
}

final class FakeSettings extends Fake implements LocalSettings {
  final values = <String, String>{};

  @override
  Future<void> set(String name, String? value) async {
    if (value == null) {
      values.remove(name);
    } else {
      values[name] = value;
    }
  }
}

/// The app's services, with nothing real behind them.
final class FakeServices {
  FakeServices({Account? account}) : auth = FakeAuth(account);

  final FakeAuth auth;
  final config = FakeConfig();
  final profile = FakeProfile();
  final progress = FakeProgress();
  final training = FakeTraining();
  final dailyShot = FakeDailyShot();
  final friends = FakeFriends();
  final notifications = FakeNotifications();
  final rewards = FakeRewards();
  final store = FakeStore();
  final online = FakeOnline();
  final devices = FakeDevices();
  final alerts = FakeAlerts();
  final alertPhone = FakeAlertPhone();
  final matchmaking = FakeMatchmaking();
  final history = FakeHistory();
  final rooms = FakeRooms();
  late final room = FakeRoomChannel(rooms);
  late final moves = FakeMoves(rooms, room);

  /// The phones around, and the lines between them.
  PretendAir nearby = PretendAir();
  final bump = PretendBump();
  final scanner = FakeScanner();
  final sharing = FakeSharing();
  final photos = FakePhotos();
  final pictures = FakePictures();
  final sounds = FakeSounds();
  final voice = FakeVoicePhone();
  final weekly = FakeWeeklyCups();
  final ongoing = FakeOngoing();
  final seasons = FakeSeasons();
  final tournaments = FakeTournaments();
  final clubs = FakeClubs();
  final support = FakeSupport();
  final outbox = FakeOutbox();
  final settings = FakeSettings();
  final connectivity = FakeConnectivity();
  final clock = FixedClock(DateTime(2026, 12, 22, 12));

  /// Set it before the app starts.
  bool isInBrowser = false;
  int refreshes = 0;

  /// Whether the phone's screen was told to stay on.
  bool isAwake = false;

  /// The colours that what is around the app got.
  final edges = <Color>[];

  final homeWidgets = FakeHomeWidgets();

  late final services = Services(
    homeWidgets: homeWidgets,
    auth: auth,
    config: config,
    profile: profile,
    progress: progress,
    training: training,
    dailyShot: dailyShot,
    history: history,
    friends: friends,
    notifications: notifications,
    rewards: rewards,
    store: store,
    online: online,
    devices: devices,
    alerts: alerts,
    alertPhone: alertPhone,
    matchmaking: matchmaking,
    rooms: rooms,
    roomChannels: room,
    moves: moves,
    nearby: nearby,
    proximity: bump,
    scanner: scanner,
    sharing: sharing,
    photos: photos,
    pictures: pictures,
    sounds: sounds,
    voicePhone: voice,
    voiceServers: voice,
    timeZone: () async => 'Asia/Karachi',
    weeklyCups: weekly,
    ongoing: ongoing,
    seasons: seasons,
    tournaments: tournaments,
    clubs: clubs,
    support: support,
    outbox: outbox,
    settings: settings,
    saved: Map.of(settings.values),
    connectivity: connectivity,
    clock: clock,
    isInBrowser: isInBrowser,
    refresh: ({all = false}) async => refreshes++,
    keepAwake: ({required on}) async => isAwake = on,
    paintEdges: edges.add,
  );
}
