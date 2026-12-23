import 'dart:async';

import 'package:gn_core/gn_core.dart';
import 'package:gn_data/src/sync/local_copies.dart';
import 'package:gn_data/src/sync/sync_marks.dart';
import 'package:gn_domain/gn_domain.dart';

/// One kind of data to keep up to date.
typedef SyncJob = ({
  String name,

  /// How long a copy is good enough when the app opens or comes back.
  Duration freshFor,
  Future<Result<Object?>> Function() run,
});

/// Live news from the server, and the jobs it asks for.
typedef SyncSignal = ({Stream<void> Function() listen, Set<String> jobs});

/// Keeps the database on the phone up to date.
///
/// A job runs when the app opens, comes back or reconnects and its copy is
/// old, when the server says something changed, and after an action that
/// changed it. Without a connection jobs wait. The same job never runs twice
/// at once; asked for while it runs, it runs once more after.
///
/// The outbox goes before everything else, so a job never brings back what the
/// player has just changed.
final class SyncEngine {
  SyncEngine({
    required this._auth,
    required this._connectivity,
    required this._copies,
    required List<SyncJob> jobs,
    this._signals = const [],
    this._clock = const SystemClock(),
  }) : _jobs = {for (final job in jobs) job.name: job},
       marks = SyncMarks(_copies.database, clock: _clock);

  /// Jobs at the same time. Enough for all of them: those that are asked for
  /// together share one trip to the server (`SharedTrip`), so opening the app
  /// makes a handful of requests.
  static const _atOnce = 24;

  /// Copies nobody renewed for this long go, such as a leaderboard that was
  /// opened once.
  static const _forgottenAfter = Duration(days: 30);

  /// How long [syncAll] waits. A slow answer still gets into its copy.
  static const _patience = Duration(seconds: 12);

  /// Waits before trying a job again when the connection let it down. After
  /// the last, it waits for the next reason to run.
  static const retries = [
    Duration(seconds: 5),
    Duration(seconds: 30),
    Duration(minutes: 2),
  ];

  final AuthRepository _auth;
  final Connectivity _connectivity;
  final LocalCopies _copies;
  final List<SyncSignal> _signals;
  final Clock _clock;
  final Map<String, SyncJob> _jobs;
  final SyncMarks marks;

  /// In the order they were asked for.
  final _waiting = <String>{};
  final _running = <String>{};
  final _failures = <String, int>{};
  final _retries = <String, Timer>{};
  final _sources = <StreamSubscription<Object?>>[];
  final _live = <StreamSubscription<void>>[];

  /// Changes of player, one after another.
  Future<void> _switching = Future.value();
  Future<void>? _checking;
  Completer<void>? _allDone;
  String? _player;
  bool _stopped = false;

  /// Starts for whoever is signed in. Call it after `AuthRepository.restore`,
  /// because nobody being signed in wipes the database.
  void start() {
    _sources
      ..add(
        _auth
            .watch()
            .map((account) => account?.id)
            .distinct()
            .listen((id) => _switching = _switching.then((_) => _switchTo(id))),
      )
      ..add(_copies.outdated.listen(request))
      ..add(
        _connectivity.watch().distinct().listen((online) {
          if (online) unawaited(syncStale());
        }),
      );
  }

  /// Renews every copy that is old. Call it when the app comes to the front.
  Future<void> syncStale() =>
      _checking ??= _findStale().whenComplete(() => _checking = null);

  Future<void> _findStale() async {
    final player = _player;
    if (player == null) return;
    final ages = await marks.ages();
    final stale = [
      for (final job in _jobs.values)
        if (!_isFresh(ages[job.name], job.freshFor)) job.name,
    ];
    if (_stopped || player != _player) return;
    // One that is running now is about to be fresh.
    _waiting.addAll(stale.where((name) => !_running.contains(name)));
    _next();
  }

  /// A copy from the future is not fresh: then the phone's clock was wrong at
  /// some point.
  static bool _isFresh(Duration? age, Duration freshFor) =>
      age != null && !age.isNegative && age < freshFor;

  /// Renews every copy, old or not, and waits for the answers. For a player
  /// who asks. Without a connection there is nothing to wait for.
  Future<void> syncAll() {
    if (_stopped || _player == null || !_connectivity.isOnline) {
      return Future.value();
    }
    _jobs.keys.forEach(request);
    return (_allDone ??= Completer()).future.timeout(
      _patience,
      onTimeout: () {},
    );
  }

  /// Runs the job [name] as soon as possible. Unknown names are for copies
  /// only a screen asks for.
  void request(String name) {
    if (_stopped || _player == null || !_jobs.containsKey(name)) return;
    _retries.remove(name)?.cancel();
    _waiting.add(name);
    _next();
  }

  Future<void> stop() async {
    _stopped = true;
    await Future.wait([for (final source in _sources) source.cancel()]);
    await _switching;
    await _quiet();
  }

  Future<void> _switchTo(String? id) async {
    if (_stopped) return;
    _player = null;
    await _checking;
    await _quiet();
    await marks.claimFor(id);
    if (id == null || _stopped) return;
    _player = id;
    for (final (:listen, :jobs) in _signals) {
      _live.add(listen().listen((_) => jobs.forEach(request)));
    }
    await syncStale();
    // After the questions have left, so they don't wait for it.
    await _copies.documents.removeOlderThan(
      _clock.now().subtract(_forgottenAfter),
    );
  }

  Future<void> _quiet() async {
    _waiting.clear();
    _failures.clear();
    for (final timer in _retries.values) {
      timer.cancel();
    }
    _retries.clear();
    final live = [..._live];
    _live.clear();
    await Future.wait([for (final signal in live) signal.cancel()]);
  }

  void _next() {
    if (_waiting.isEmpty && _running.isEmpty) {
      _allDone?.complete();
      _allDone = null;
    }
    if (_stopped || !_connectivity.isOnline) return;
    const outbox = LocalCopies.outboxJob;
    if (_running.contains(outbox)) return;
    for (final name in _waiting.contains(outbox) ? [outbox] : [..._waiting]) {
      if (_running.length >= _atOnce) return;
      if (_running.contains(name)) continue;
      _waiting.remove(name);
      unawaited(_run(_jobs[name]!));
    }
  }

  Future<void> _run(SyncJob job) async {
    final (name: name, freshFor: _, :run) = job;
    final player = _player;
    _running.add(name);
    final result = await run();
    if (player == _player) {
      switch (result) {
        case Ok():
          _failures.remove(name);
          await _copies.write(player, _player, () => marks.done(name));
        case Err(failure: NetworkFailure()):
          _retryLater(name);
        case Err():
          // Asking again would get the same answer.
          _failures.remove(name);
      }
    }
    _running.remove(name);
    _next();
  }

  void _retryLater(String name) {
    if (_stopped) return;
    final failed = _failures[name] ?? 0;
    if (failed >= retries.length) {
      _failures.remove(name);
      return;
    }
    _failures[name] = failed + 1;
    _retries[name] = Timer(retries[failed], () => request(name));
  }
}
