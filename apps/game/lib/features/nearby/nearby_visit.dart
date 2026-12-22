import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/life.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/nearby/nearby_kept.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_nearby/gn_nearby.dart';

/// The table nearby this player sits at, and their place there.
@immutable
final class NearbyVisit {
  const NearbyVisit({required this.code, required this.seat});

  final String code;
  final NearbySeat seat;

  bool get isHost => seat is NearbyHost;
}

/// The code of a table nearby. Shorter than a room's, so nobody mixes them up,
/// and without letters that look like others.
abstract final class NearbyCode {
  static const length = 4;
  static const _letters = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';

  static String next(Random chance) => [
    for (var at = 0; at < length; at++)
      _letters[chance.nextInt(_letters.length)],
  ].join();
}

/// The table nearby to go on with, from this visit or an earlier one.
final nearbyKeptProvider = Provider<NearbyKept?>((ref) {
  final userId = ref.watch(accountProvider.select((account) => account?.id));
  final kept = NearbyKept.tryParse(
    ref.watch(settingsProvider.select((all) => all[NearbyKept.setting])),
  );
  return kept?.userId == userId ? kept : null;
});

/// Stays while the app is open, whatever screen is on: a host who looks up a
/// rule still runs the table.
final nearbyVisitProvider = NotifierProvider<NearbyVisitNotifier, NearbyVisit?>(
  NearbyVisitNotifier.new,
);

final class NearbyVisitNotifier extends Notifier<NearbyVisit?> {
  static final _engines = GameEngines([
    for (final game in playGames.values) game.engine,
  ]);

  final _chance = Random.secure();
  bool _wasAway = false;

  /// The state, for when this is being disposed of and can't be asked.
  NearbyVisit? _visit;

  Services get _services => ref.read(servicesProvider);

  @override
  NearbyVisit? build() {
    listenSelf((_, now) => _visit = now);
    ref
      // Another player has nothing to do at this table.
      ..watch(accountProvider.select((account) => account?.id))
      ..listen(isVisibleProvider, (_, isVisible) {
        if (!isVisible) {
          _wasAway = true;
        } else if (_wasAway) {
          _wasAway = false;
          unawaited(_showAgain());
        }
      })
      ..onDispose(() {
        if (_visit case final visit?) unawaited(_step(visit));
      });
    return null;
  }

  /// Out of the way, with the table and the place kept.
  static Future<void> _step(NearbyVisit visit) => switch (visit.seat) {
    final NearbyHost host => host.pause(),
    final seat => seat.close(),
  };

  void _keep(NearbyKept? kept) => ref
      .read(settingsProvider.notifier)
      .set(NearbyKept.setting, kept?.toText());

  Future<void> _leaveLast() async {
    if (state case final last?) {
      state = null;
      await _step(last);
    }
  }

  /// Opens a table for [rules]. Answers with its code.
  Future<Result<String>> open(GameRules rules, {required String name}) {
    final me = ref.read(accountProvider)!;
    final now = _services.clock.now();
    return _host((
      snapshot: NearbyReferee.open(
        id:
            '${now.millisecondsSinceEpoch.toRadixString(36)}'
            '${_chance.nextInt(1 << 20).toRadixString(36)}',
        code: NearbyCode.next(_chance),
        name: name,
        rules: rules.withoutCoins,
        host: RoomPlayer(userId: me.id, name: me.name, seat: 0),
        at: now,
      ),
      messages: const [],
      tokens: const {},
    ));
  }

  Future<Result<String>> _host(NearbySave save) async {
    await _leaveLast();
    final host = NearbyHost(
      save,
      engines: _engines,
      clock: _services.clock,
      random: _chance,
      onSave: (save) {
        if (ref.mounted) _keep(save == null ? null : NearbyKept.ofHost(save));
      },
    );
    final stand = await _services.nearby.host(host.table);
    if (stand case Err(:final failure)) {
      await host.pause();
      return Err(failure);
    }
    await host.open(stand.valueOrNull!);
    _keep(NearbyKept.ofHost(save));
    final code = save.snapshot.room.code;
    state = NearbyVisit(code: code, seat: host);
    return Ok(code);
  }

  /// The phone may have closed the door while the app was in a pocket.
  Future<void> _showAgain() async {
    final seat = state?.seat;
    if (seat is! NearbyHost || seat.snapshot == null) return;
    final stand = await _services.nearby.host(seat.table);
    if (stand.valueOrNull case final stand?) await seat.open(stand);
  }

  /// Sits down at [table]. Answers with why its host says no, or null.
  Future<Result<NearbyRefusal?>> join(NearbyTable table, String code) => _join(
    NearbyKept(
      tableId: table.id,
      code: code,
      hostName: table.hostName,
      game: table.game,
      userId: ref.read(accountProvider)!.id,
      // Their own place, when they were here before.
      token: switch (ref.read(nearbyKeptProvider)) {
        final kept? when kept.tableId == table.id => kept.token,
        _ => null,
      },
    ),
  );

  Future<Result<NearbyRefusal?>> _join(NearbyKept kept) async {
    await _leaveLast();
    final me = ref.read(accountProvider)!;
    var isIn = false;
    var token = kept.token;
    final table = NearbyTable(
      id: kept.tableId,
      version: NearbyProtocol.version,
      hostName: kept.hostName,
      game: kept.game,
      players: 1,
      places: 1,
    );
    final guest = NearbyGuest(
      userId: me.id,
      name: me.name,
      code: kept.code,
      token: kept.token,
      connect: () => _services.nearby.join(table),
      clock: _services.clock,
      onToken: (next) => token = next,
    );
    final result = await guest.join();
    if (!ref.mounted) return const Err(NetworkFailure());
    isIn = result.isOk && result.valueOrNull == null;
    if (!isIn) {
      // Nothing to come back to any more.
      if (result.isOk && ref.read(nearbyKeptProvider)?.tableId == table.id) {
        _keep(null);
      }
      return result;
    }
    _keep(
      NearbyKept(
        tableId: kept.tableId,
        code: kept.code,
        hostName: kept.hostName,
        game: guest.snapshot!.room.game,
        userId: me.id,
        token: token,
      ),
    );
    guest.updates.listen((update) {
      // Left, taken out, or the table closed.
      if (update is RoomGone && ref.mounted) _keep(null);
    });
    state = NearbyVisit(code: kept.code, seat: guest);
    return result;
  }

  /// Back to the table that was kept. Null when they are there.
  Future<Result<NearbyRefusal?>> carryOn(NearbyKept kept) async {
    if (state case final visit? when visit.code == kept.code) {
      return const Ok(null);
    }
    if (kept.save case final save?) {
      return (await _host(save)).map((_) => null);
    }
    return _join(kept);
  }
}
