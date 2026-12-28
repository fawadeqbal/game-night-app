import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:game_night/app.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/sharing.dart';
import 'package:game_night/router/app_router.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fake_services.dart';
import '../support/friend_samples.dart';
import '../support/samples.dart';
import 'week.dart';

/// The Daily Shot to try in a browser: the real screens, with a server that
/// only lives in this page.
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  setUrlStrategy(null);
  final fakes = FakeServices(account: ali);
  final trial = _Trial(fakes);
  final container = ProviderContainer(
    overrides: [servicesProvider.overrideWithValue(_services(fakes, trial))],
  );
  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const GameNightApp(),
    ),
  );
  final page = globalContext;
  page['trialNextDay'] = (() {
    trial.nextDay();
    container.read(routerProvider).go('/');
  }).toJS;
  page['trialFriend'] = (() {
    trial.start(streak: 0, friends: false);
    fakes.auth.account.value = null;
    container.read(routerProvider).go('/shot');
  }).toJS;
  trial.tell();
}

/// Moves on by whole days.
final class _Clock implements Clock {
  int days = 0;

  @override
  DateTime now() => DateTime.now().add(Duration(days: days));
}

final class _Trial implements DailyShotRepository {
  _Trial(this.fakes) {
    // The first day is a Monday, the easiest.
    clock.days = -(DateTime.now().weekday - 1);
    fakes.progress.kept.value = sampleProgress(
      coins: 1240,
      gems: 12,
      level: 8,
      intoLevel: 40,
    );
    fakes.friends.people.value = [sara, bilal];
    start(streak: 5);
  }

  final FakeServices fakes;
  final clock = _Clock();
  final server = FakeDailyShot();
  var _hasFriends = true;
  int _number = 8;

  static String _text(DateTime day) => day.toIso8601String().substring(0, 10);

  PastShot? _shotOf(DateTime day, int number, DailyBest? best) {
    final it = trialWeek[day.weekday - 1];
    return PastShot(
      shot: DailyShot(
        day: _text(day),
        number: number,
        pieces: it.pieces,
        par: it.par,
      ),
      answer: it.answer,
      best: best,
    );
  }

  void start({required int streak, bool friends = true, DailyBest? before}) {
    _hasFriends = friends;
    final now = clock.now();
    final today = DateTime(now.year, now.month, now.day, 12);
    server.kept.value = DailyShots(
      today: _shotOf(today, _number, null)!.shot,
      ends: DateTime(now.year, now.month, now.day + 1),
      streak: streak,
      coins: 20,
      weekCoins: 50,
      last: _shotOf(
        today.subtract(const Duration(days: 1)),
        _number - 1,
        before,
      ),
    );
    _rank();
  }

  void nextDay() {
    final done = server.kept.value!;
    clock.days++;
    _number++;
    start(
      streak: done.best == null ? 0 : done.streak,
      before: done.best,
      friends: _hasFriends,
    );
    tell();
  }

  /// The page over the app says which day it is.
  void tell() {
    const names = [
      'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', //
      'Saturday', 'Sunday',
    ];
    globalContext.callMethod(
      'showDay'.toJS,
      names[clock.now().weekday - 1].toJS,
    );
  }

  /// The player among some made-up others.
  void _rank() {
    final daily = server.kept.value!;
    final par = daily.today!.par;
    final me = fakes.auth.current;
    DailyRow row(String id, String name, int shots, int attempt) => DailyRow(
      userId: id,
      name: name,
      shots: shots,
      attempt: attempt,
      stars: 3 - (shots - par),
      place: 0,
    );
    final mine = [
      if (daily.best case final best? when me != null)
        row(me.id, me.isGuest ? 'Guest' : 'Ali', best.shots, best.attempt),
    ];
    List<DailyRow> placed(List<DailyRow> rows) {
      rows.sort(
        (a, b) => (a.shots * 10 + a.attempt) - (b.shots * 10 + b.attempt),
      );
      return [
        for (final one in rows)
          DailyRow(
            userId: one.userId,
            name: one.name,
            shots: one.shots,
            attempt: one.attempt,
            stars: one.stars,
            place:
                1 +
                rows
                    .where(
                      (other) =>
                          other.shots * 10 + other.attempt <
                          one.shots * 10 + one.attempt,
                    )
                    .length,
          ),
      ];
    }

    final friends = [
      if (_hasFriends) ...[
        row('sara', 'Sara', par, 2),
        row('bilal', 'Bilal', par + 1, 3),
      ],
    ];
    server.keptBoard.value = DailyBoard(
      players: 14 + daily.tries.length.clamp(0, 1),
      friends: placed([...mine, ...friends]),
      everyone: placed([
        ...mine,
        ...friends,
        row('hamza', 'Hamza', par, 1),
        row('zoya', 'Zoya', par, 3),
        row('usman', 'Usman', par + 1, 1),
        row('hira', 'Hira', par + 2, 2),
      ]),
    );
  }

  @override
  Kept<DailyShots> mine() => server.mine();

  @override
  Kept<DailyBoard> board(String day) => server.board(day);

  @override
  Future<Result<DailyPay>> save(
    String day,
    List<Map<String, Object?>> shots,
  ) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final result = await server.save(day, shots);
    if (result case Ok(value: final pay)) {
      final progress = fakes.progress.kept.value!;
      fakes.progress.kept.value = progress.copyWith(
        balance: Money(
          coins: progress.balance.coins + pay.coins + pay.bonus,
          gems: progress.balance.gems,
        ),
      );
      _rank();
    }
    return result;
  }

  @override
  Future<Result<void>> remind({required bool isOn}) async {
    final it = server.kept.value!;
    server.kept.value = DailyShots(
      today: it.today,
      ends: it.ends,
      tries: it.tries,
      best: it.best,
      streak: it.streak,
      coins: it.coins,
      weekCoins: it.weekCoins,
      hasReminder: isOn,
      last: it.last,
    );
    return const Ok(null);
  }
}

/// Shows on the page what a friend would get.
final class _Sharing implements Sharing {
  void _show(String text) =>
      globalContext.callMethod('showMessage'.toJS, text.toJS);

  @override
  Future<void> copy(String text) async {}

  @override
  Future<bool> page(Uri address) async => true;

  @override
  Future<bool> whatsApp(String text) async {
    _show(text);
    return true;
  }

  @override
  Future<void> share(
    String text, {
    String? title,
    Uint8List? picture,
    Rect? from,
  }) async => _show(text);
}

Services _services(FakeServices fakes, _Trial trial) => Services(
  homeWidgets: fakes.homeWidgets,
  auth: fakes.auth,
  config: fakes.config,
  profile: fakes.profile,
  progress: fakes.progress,
  training: fakes.training,
  dailyShot: trial,
  history: fakes.history,
  friends: fakes.friends,
  notifications: fakes.notifications,
  rewards: fakes.rewards,
  store: fakes.store,
  online: fakes.online,
  devices: fakes.devices,
  alerts: fakes.alerts,
  alertPhone: fakes.alertPhone,
  matchmaking: fakes.matchmaking,
  rooms: fakes.rooms,
  roomChannels: fakes.room,
  moves: fakes.moves,
  nearby: fakes.nearby,
  proximity: fakes.bump,
  scanner: fakes.scanner,
  sharing: _Sharing(),
  photos: fakes.photos,
  pictures: fakes.pictures,
  sounds: fakes.sounds,
  voicePhone: fakes.voice,
  voiceServers: fakes.voice,
  timeZone: () async => 'Asia/Karachi',
  weeklyCups: fakes.weekly,
  ongoing: fakes.ongoing,
  seasons: fakes.seasons,
  tournaments: fakes.tournaments,
  clubs: fakes.clubs,
  support: fakes.support,
  outbox: fakes.outbox,
  settings: fakes.settings,
  saved: const {'training_offered_ali': 'yes'},
  connectivity: fakes.connectivity,
  clock: trial.clock,
  isInBrowser: true,
  refresh: ({all = false}) async {},
  keepAwake: ({required on}) async {},
  paintEdges: (color) {},
);
