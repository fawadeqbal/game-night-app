import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:game_night/app/services.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_nearby/testing.dart';

import 'fake_moves.dart';
import 'fake_rooms.dart';

export 'fake_rooms.dart';

const guest = Account(id: 'guest', isGuest: true);
const ali = Account(
  id: 'ali',
  isGuest: false,
  email: 'ali@example.com',
  chosenName: 'Ali',
);

/// A value with everyone who watches it, now and after each change.
final class Watched<T> {
  Watched(this._value);

  T _value;
  final _changes = StreamController<T>.broadcast(sync: true);

  T get value => _value;
  set value(T next) {
    _value = next;
    _changes.add(next);
  }

  Stream<T> watch() => Stream.multi((listener) {
    listener.add(_value);
    final changes = _changes.stream.listen(listener.add);
    listener.onCancel = changes.cancel;
  });
}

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

/// What a test puts in [value], as the copy on the phone. [load] brings
/// [answer].
final class FakeKept<T> implements Kept<T> {
  FakeKept([T? value]) : _copy = Watched(_at(value));

  final Watched<Copy<T>?> _copy;
  Result<T>? answer;
  int loads = 0;

  static Copy<T>? _at<T>(T? value) =>
      value == null ? null : Copy(value, at: DateTime(2026, 12, 22));

  T? get value => _copy.value?.value;
  set value(T? value) => _copy.value = _at(value);

  @override
  Stream<Copy<T>?> watch() => _copy.watch();

  @override
  Future<Result<T>> load() async {
    loads++;
    final result = answer ?? const Err(NetworkFailure());
    if (result case Ok(value: final answered)) value = answered;
    return result;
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

final class FakeProfile extends Fake implements ProfileRepository {
  final kept = FakeKept<Profile>();

  final canWatch = FakeKept<bool>();

  @override
  Kept<Profile> mine() => kept;

  @override
  Kept<bool> friendsCanWatch() => canWatch;

  @override
  Future<void> setFriendsCanWatch({required bool allowed}) async =>
      canWatch.value = allowed;

  @override
  Future<Result<Map<String, String>>> photos(Iterable<String> userIds) async =>
      const Ok({});

  @override
  Uri photoUrl(String photo) => Uri.parse('https://photos.test/$photo');
}

final class FakeProgress extends Fake implements ProgressRepository {
  final kept = FakeKept<Progress>();

  @override
  Kept<Progress> mine() => kept;
}

final class FakeHistory extends Fake implements HistoryRepository {
  Result<DiceFairness>? fairness;

  /// The game a room just finished.
  GameRecord? record;

  @override
  Future<Result<GameRecord?>> ofRoom(
    String roomId, {
    required int round,
  }) async => Ok(record);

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

final class FakeFriends extends Fake implements FriendsRepository {
  final people = FakeKept<List<Person>>();
  final invited = FakeKept<List<GameInvite>>();

  @override
  Kept<List<Person>> all() => people;

  @override
  Kept<List<GameInvite>> invites() => invited;

  /// Who was invited, and to what.
  final asked = <String>[];
  Failure? failure;

  @override
  Future<Result<void>> invite(String userId, {required String code}) async {
    asked.add('$userId to $code');
    return failure == null ? const Ok(null) : Err(failure!);
  }
}

final class FakeNotifications extends Fake implements NotificationsRepository {
  final counts = FakeKept<WaitingCounts>();
  final byCategory = Watched<Map<NotificationCategory, int>>(const {});

  @override
  Stream<Map<NotificationCategory, int>> watchUnread() => byCategory.watch();

  @override
  Kept<WaitingCounts> waiting() => counts;
}

final class FakeRewards extends Fake implements RewardsRepository {
  final month = FakeKept<RewardCalendar>();

  @override
  Kept<RewardCalendar> calendar() => month;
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

final class FakeTournaments extends Fake implements TournamentsRepository {
  TournamentPreview? found;

  @override
  Future<Result<TournamentPreview?>> preview(String code) async => Ok(found);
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

  @override
  Future<Result<List<SeasonResult>>> news() async {
    final told = ended;
    ended = const [];
    return Ok(told);
  }
}

final class FakeClubs extends Fake implements ClubsRepository {
  ClubPreview? found;

  @override
  Future<Result<ClubPreview?>> preview(String code) async => Ok(found);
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
  final friends = FakeFriends();
  final notifications = FakeNotifications();
  final rewards = FakeRewards();
  final online = FakeOnline();
  final matchmaking = FakeMatchmaking();
  final history = FakeHistory();
  final rooms = FakeRooms();
  late final room = FakeRoomChannel(rooms);
  late final moves = FakeMoves(rooms, room);

  /// The phones around, and the lines between them.
  PretendAir nearby = PretendAir();
  final sharing = FakeSharing();
  final ongoing = FakeOngoing();
  final seasons = FakeSeasons();
  final tournaments = FakeTournaments();
  final clubs = FakeClubs();
  final outbox = FakeOutbox();
  final settings = FakeSettings();
  final connectivity = FakeConnectivity();
  final clock = FixedClock(DateTime(2026, 12, 22, 12));
  int refreshes = 0;

  /// Whether the phone's screen was told to stay on.
  bool isAwake = false;

  late final services = Services(
    auth: auth,
    config: config,
    profile: profile,
    progress: progress,
    history: history,
    friends: friends,
    notifications: notifications,
    rewards: rewards,
    online: online,
    matchmaking: matchmaking,
    rooms: rooms,
    roomChannels: room,
    moves: moves,
    nearby: nearby,
    sharing: sharing,
    ongoing: ongoing,
    seasons: seasons,
    tournaments: tournaments,
    clubs: clubs,
    outbox: outbox,
    settings: settings,
    saved: Map.of(settings.values),
    connectivity: connectivity,
    clock: clock,
    refresh: ({all = false}) async => refreshes++,
    keepAwake: ({required on}) async => isAwake = on,
  );
}
