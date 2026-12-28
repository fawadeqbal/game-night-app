import 'package:gn_core/gn_core.dart';
import 'package:gn_data/src/config/supabase_config_repository.dart';
import 'package:gn_data/src/economy/supabase_rewards_repository.dart';
import 'package:gn_data/src/economy/supabase_store_repository.dart';
import 'package:gn_data/src/history/supabase_history_repository.dart';
import 'package:gn_data/src/profile/supabase_profile_repository.dart';
import 'package:gn_data/src/progress/supabase_daily_shot_repository.dart';
import 'package:gn_data/src/progress/supabase_progress_repository.dart';
import 'package:gn_data/src/progress/supabase_training_repository.dart';
import 'package:gn_data/src/remote/backend.dart';
import 'package:gn_data/src/remote/json.dart';
import 'package:gn_data/src/seasons/supabase_seasons_repository.dart';
import 'package:gn_data/src/social/supabase_clubs_repository.dart';
import 'package:gn_data/src/social/supabase_friends_repository.dart';
import 'package:gn_data/src/social/supabase_notifications_repository.dart';
import 'package:gn_data/src/sync/local_copies.dart';
import 'package:gn_data/src/sync/local_outbox.dart';
import 'package:gn_data/src/sync/sync_engine.dart';
import 'package:gn_data/src/sync/sync_marks.dart';
import 'package:gn_data/src/tournaments/supabase_tournaments_repository.dart';
import 'package:gn_data/src/tournaments/supabase_weekly_cups_repository.dart';
import 'package:gn_domain/gn_domain.dart';

/// Everything a player can see without a connection, most wanted first. The
/// names are those the copies are kept under. [backend] must keep copies.
final class PlayerSync {
  PlayerSync(this._backend, {this._clock = const SystemClock()})
    : _marks = SyncMarks(_backend.copies!.database, clock: _clock);

  /// Pages of games or wallet lines to go back at most.
  static const _pages = 4;
  static const _pageSize = 50;

  final Backend _backend;
  final Clock _clock;
  final SyncMarks _marks;

  late final outbox = LocalOutbox(_backend);

  LocalCopies get _copies => _backend.copies!;

  SyncEngine engine(AuthRepository auth, Connectivity connectivity) =>
      SyncEngine(
        auth: auth,
        connectivity: connectivity,
        copies: _copies,
        jobs: jobs,
        signals: signals,
        clock: _clock,
      );

  List<SyncJob> get jobs {
    const often = Duration(minutes: 1);
    const seldom = Duration(minutes: 15);
    SyncJob job(String name, Kept<Object?> kept, [Duration age = often]) =>
        (name: name, freshFor: age, run: kept.load);

    final store = SupabaseStoreRepository(_backend);
    final rewards = SupabaseRewardsRepository(_backend);
    final profiles = SupabaseProfileRepository(_backend);
    final config = SupabaseConfigRepository(_backend);
    final friends = SupabaseFriendsRepository(_backend);
    return [
      (name: LocalCopies.outboxJob, freshFor: Duration.zero, run: outbox.flush),
      job('my_progress', SupabaseProgressRepository(_backend).mine()),
      job('app_config', config.current(), seldom),
      job('emote_sets', config.emotes(), seldom),
      job('my_profile', profiles.mine()),
      (name: 'notif_list', freshFor: often, run: _inbox),
      job('game_invites', friends.invites()),
      job('friends_list', friends.all()),
      job('players_blocked', friends.blocked(), seldom),
      job('tournaments', SupabaseTournamentsRepository(_backend).mine()),
      job('weekly_cups_list', SupabaseWeeklyCupsRepository(_backend).mine()),
      job('inbox_counts', SupabaseNotificationsRepository(_backend).waiting()),
      (name: 'games', freshFor: often, run: _games),
      job('stash_list', rewards.stash()),
      job('activity_list', rewards.activities()),
      job('my_calendar', rewards.calendar()),
      job('my_training', SupabaseTrainingRepository(_backend).mine(), seldom),
      job('daily_shot', SupabaseDailyShotRepository(_backend).mine()),
      job('my_ranked', SupabaseSeasonsRepository(_backend).current()),
      job('club_card', SupabaseClubsRepository(_backend).club()),
      job('watch_setting', profiles.friendsCanWatch(), seldom),
      job('store', store.store(), seldom),
      job('game_prices', store.prices(), seldom),
      (name: 'wallet', freshFor: often, run: _wallet),
    ];
  }

  List<SyncSignal> get signals => [
    (
      listen: SupabaseFriendsRepository(_backend).changes,
      jobs: const {'friends_list', 'game_invites'},
    ),
    (
      listen: SupabaseNotificationsRepository(_backend).changes,
      jobs: const {'notif_list', 'inbox_counts'},
    ),
  ];

  Future<Result<void>> _inbox() async {
    final asker = _backend.playerId;
    final result = await SupabaseNotificationsRepository(_backend).newest();
    if (result case Ok(value: final rows)) {
      await _copies.write(
        asker,
        _backend.playerId,
        () => _copies.inbox.saveNewest(
          rows,
          isAll: rows.length < SupabaseNotificationsRepository.newestCount,
        ),
      );
    }
    return result;
  }

  Future<Result<void>> _games() => _newSince(
    'games',
    page: (last) =>
        SupabaseHistoryRepository(_backend)
            .page(before: last?.time('finished_at')),
    cursorOf: (row) => row.time('finished_at').toIso8601String(),
    reached: (row, cursor) =>
        !row.time('finished_at').isAfter(DateTime.parse(cursor)),
    save: _copies.games.saveAll,
  );

  Future<Result<void>> _wallet() => _newSince(
    'wallet',
    page: (last) =>
        SupabaseProgressRepository(_backend)
            .walletPage(before: last?.integer('id')),
    cursorOf: (row) => '${row.integer('id')}',
    reached: (row, cursor) => row.integer('id') <= int.parse(cursor),
    save: _copies.inbox.saveWallet,
  );

  /// Reads back from the newest row to where the last sync ended, and saves
  /// it all at once, so there is never a hole in the list.
  Future<Result<void>> _newSince(
    String name, {
    required Future<Result<List<Json>>> Function(Json? last) page,
    required String Function(Json row) cursorOf,
    required bool Function(Json row, String cursor) reached,
    required Future<void> Function(List<Json> rows) save,
  }) async {
    final asker = _backend.playerId;
    final cursor = await _marks.cursor(name);
    final rows = <Json>[];
    for (var n = 0; n < _pages; n++) {
      final result = await page(rows.lastOrNull);
      if (result case Err(:final failure)) return Err(failure);
      final more = (result as Ok<List<Json>>).value;
      rows.addAll(more);
      if (more.length < _pageSize) break;
      if (cursor != null && reached(rows.last, cursor)) break;
    }
    if (rows.isEmpty) return const Ok(null);
    await _copies.write(
      asker,
      _backend.playerId,
      () => _copies.database.transaction(() async {
        await save(rows);
        await _marks.done(name, cursor: cursorOf(rows.first));
      }),
    );
    return const Ok(null);
  }
}
