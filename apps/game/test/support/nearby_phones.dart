import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_night/app.dart';
import 'package:game_night/features/nearby/nearby_visit.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_nearby/gn_nearby.dart';
import 'package:gn_nearby/testing.dart';
import 'package:material_ui/material_ui.dart';

/// Friends of the player, on phones without a screen.
final class NearbyFriends {
  NearbyFriends(this.tester, this.air);

  final WidgetTester tester;
  final PretendAir air;
  final _seats = <NearbySeat>[];

  static final engines = GameEngines([
    for (final game in playGames.values) game.engine,
  ]);

  /// Lets everything that was sent arrive.
  Future<T> _wait<T>(Future<T> future) async {
    late T value;
    var isDone = false;
    unawaited(
      future.then((it) {
        value = it;
        isDone = true;
      }),
    );
    for (var tries = 0; !isDone && tries < 100; tries++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(isDone, isTrue);
    return value;
  }

  /// [name] opens a table on their phone.
  Future<NearbyHost> open(
    String name, {
    GameRules rules = const DoubleSixRules(),
    String code = 'K7QX',
    int seed = 1,
  }) async {
    final id = name.toLowerCase();
    final host = NearbyHost(
      (
        snapshot: NearbyReferee.open(
          id: 'table-$id',
          code: code,
          name: "$name's table",
          rules: rules,
          host: RoomPlayer(userId: id, name: name, seat: 0),
          at: const SystemClock().now(),
        ),
        messages: const [],
        tokens: const {},
      ),
      engines: engines,
      clock: const SystemClock(),
      random: Random(seed),
    );
    _seats.add(host);
    await _wait(host.open((await _wait(air.host(host.table))).valueOrNull!));
    return host;
  }

  /// [name] comes to the only table there is.
  Future<NearbyGuest> join(String name, String code) async {
    final table = air.tables.single;
    final guest = NearbyGuest(
      userId: name.toLowerCase(),
      name: name,
      code: code,
      connect: () => air.join(table),
      clock: const SystemClock(),
    );
    _seats.add(guest);
    expect((await _wait(guest.join())).valueOrNull, isNull);
    return guest;
  }

  Future<Result<Object?>> ask(
    NearbySeat seat,
    NearbyAsk what, [
    NearbyNote more = const {},
  ]) => _wait(seat.ask(what, more));

  /// The friend plays, if it is their turn.
  Future<void> play(NearbySeat seat, Random chance) async {
    final snapshot = seat.snapshot!;
    if (snapshot.turnPlayer?.userId != seat.userId) return;
    final engine = engines[snapshot.room.game]!;
    final moves = NearbyMoves(seat);
    Object? choose() => engine.choose(engine.read(snapshot), chance);
    await _wait(switch (snapshot.room.game) {
      GameKind.doubleSix => moves.rollDoubleSix(''),
      GameKind.snakes => moves.rollSnakes(''),
      GameKind.kat => moves.moveKat('', (choose()! as KatMove).toMap()),
      GameKind.carrom => moves.shootCarrom(
        '',
        (choose()! as CarromStroke).toShotMap(),
      ),
      GameKind.ticTacToe => moves.markTicTacToe(
        '',
        (choose()! as TicTacToeMove).cell,
      ),
      GameKind.archery => moves.shootArrow(
        '',
        ArcheryEvent.writeShot((choose()! as ArcheryMove).shot!),
      ),
      _ => throw UnsupportedError('Not on nearby phones'),
    });
  }

  /// Everyone puts their phone away, or the timers would run on.
  Future<void> goHome() async {
    final app = find.byType(GameNightApp).evaluate().firstOrNull;
    final container = app == null ? null : ProviderScope.containerOf(app);
    final own = container?.read(nearbyVisitProvider)?.seat;
    await tester.pumpWidget(const SizedBox());
    for (final seat in [..._seats, ?own]) {
      unawaited(switch (seat) {
        final NearbyHost host => host.pause(),
        _ => seat.close(),
      });
    }
    await tester.pump(const Duration(seconds: 20));
  }
}
