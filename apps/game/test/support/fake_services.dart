import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:game_night/app/services.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/gn_domain.dart';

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
}

final class FakeConnectivity implements Connectivity {
  final online = Watched(true);

  @override
  bool get isOnline => online.value;

  @override
  Stream<bool> watch() => online.watch();
}

final class FixedClock implements Clock {
  FixedClock(this.time);

  DateTime time;

  @override
  DateTime now() => time;
}

final class _Profile extends Fake implements ProfileRepository {}

final class FakeProgress extends Fake implements ProgressRepository {
  final kept = FakeKept<Progress>();

  @override
  Kept<Progress> mine() => kept;
}

final class _Friends extends Fake implements FriendsRepository {}

final class _Notifications extends Fake implements NotificationsRepository {}

final class _Outbox extends Fake implements Outbox {}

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
  final progress = FakeProgress();
  final settings = FakeSettings();
  final connectivity = FakeConnectivity();
  final clock = FixedClock(DateTime(2026, 12, 22, 12));
  int refreshes = 0;

  late final services = Services(
    auth: auth,
    config: config,
    profile: _Profile(),
    progress: progress,
    friends: _Friends(),
    notifications: _Notifications(),
    outbox: _Outbox(),
    settings: settings,
    saved: Map.of(settings.values),
    connectivity: connectivity,
    clock: clock,
    refresh: () async => refreshes++,
  );
}
