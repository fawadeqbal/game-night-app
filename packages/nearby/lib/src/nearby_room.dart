import 'dart:async';

import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_nearby/src/nearby_protocol.dart';
import 'package:gn_nearby/src/nearby_seat.dart';

/// A table nearby as the app's screens know rooms, so the lobby, the game, the
/// chat and the results are the same as online.
final class NearbyRooms implements RoomsRepository {
  const NearbyRooms(this._seat);

  final NearbySeat _seat;

  /// Coins, bots, strangers and links need the server. No screen offers them
  /// at a table nearby.
  static const _onlyOnline = Err<Never>(
    RuleFailure('only_online', 'This needs the internet'),
  );

  Future<Result<void>> _ask(NearbyAsk what, [NearbyNote more = const {}]) =>
      _seat.ask(what, more);

  @override
  Future<Result<RoomSnapshot?>> load(String code) async => Ok(_seat.snapshot);

  @override
  Future<Result<List<RoomEvent>>> events(
    String roomId, {
    required int after,
  }) async => const Ok([]);

  @override
  Future<Result<List<RoomMessage>>> messages(
    String roomId, {
    int after = 0,
  }) async => Ok([
    for (final message in _seat.messages)
      if (message.id > after) message,
  ]);

  @override
  Future<Result<void>> say(String roomId, RoomMessageKind kind, String body) =>
      _ask(NearbyAsk.say, {'kind': kind.name, 'body': body});

  @override
  Future<Result<void>> rename(String roomId, String name) =>
      _ask(NearbyAsk.rename, {'name': name});

  @override
  Future<Result<void>> setRules(String roomId, GameRules rules) =>
      _ask(NearbyAsk.rules, {'rules': rules.toMap()});

  @override
  Future<Result<void>> kick(String roomId, String userId) =>
      _ask(NearbyAsk.kick, {'user': userId});

  @override
  Future<Result<void>> takeSeat(String roomId, int seat, {String? userId}) =>
      _ask(NearbyAsk.seat, {'seat': seat, 'user': userId});

  @override
  Future<Result<void>> shuffleTeams(String roomId) => _ask(NearbyAsk.shuffle);

  @override
  Future<Result<void>> start(String roomId) => _ask(NearbyAsk.start);

  /// Nobody waits for anybody's board: every phone has the game already.
  @override
  Future<Result<BoardReady>> boardReady(String roomId) async =>
      const Ok(BoardReady.go);

  @override
  Future<Result<bool>> rematch(String roomId) async =>
      (await _seat.ask(NearbyAsk.rematch)).map((started) => started == true);

  @override
  Future<Result<void>> reopen(String roomId) => _ask(NearbyAsk.reopen);

  @override
  Future<Result<void>> leave(String roomId) => _ask(NearbyAsk.leave);

  @override
  Future<Result<void>> forfeit(String roomId) => _ask(NearbyAsk.forfeit);

  @override
  Future<Result<void>> close(String roomId) => _ask(NearbyAsk.close);

  @override
  Future<Result<void>> here(String roomId, {required bool looking}) async =>
      const Ok(null);

  @override
  Future<Result<void>> imBack(String roomId) => _ask(NearbyAsk.back);

  @override
  Future<Result<RoomBots>> bots() async => const Ok(RoomBots());

  @override
  Future<Result<List<RoomSummary>>> mine({
    Set<RoomStatus> statuses = const {RoomStatus.lobby, RoomStatus.playing},
    int limit = 20,
  }) async => const Ok([]);

  @override
  Future<Result<List<OpenRoom>>> open({GameKind? game}) async => const Ok([]);

  @override
  Future<Result<String>> create(GameRules rules, {String name = ''}) async =>
      _onlyOnline;
  @override
  Future<Result<String>> join(String code) async => _onlyOnline;
  @override
  Future<Result<RoomPreview?>> preview(String code) async => _onlyOnline;
  @override
  Future<Result<void>> setStake(String roomId, int stake) async => _onlyOnline;
  @override
  Future<Result<void>> setPublic(String roomId, {required bool public}) async =>
      _onlyOnline;
  @override
  Future<Result<void>> addBot(String roomId) async => _onlyOnline;
  @override
  Future<Result<void>> removeBot(String roomId, String botId) async =>
      _onlyOnline;
}

/// Playing a turn at a table nearby.
final class NearbyMoves implements GameMoves {
  const NearbyMoves(this._seat);

  final NearbySeat _seat;

  Future<Result<Map<String, Object?>>> _play(
    NearbyAsk what,
    NearbyNote more,
  ) async => (await _seat.ask(
    what,
    more,
  )).map((event) => (event! as Map).cast<String, Object?>());

  @override
  Future<Result<Map<String, Object?>>> rollDoubleSix(
    String roomId, {
    int? seen,
  }) => _play(NearbyAsk.roll, {'seen': seen});

  @override
  Future<Result<Map<String, Object?>>> rerollDoubleSix(
    String roomId, {
    int? seen,
  }) async => NearbyRooms._onlyOnline;

  @override
  Future<Result<Map<String, Object?>>> rollSnakes(String roomId, {int? seen}) =>
      _play(NearbyAsk.roll, {'seen': seen});

  @override
  Future<Result<Map<String, Object?>>> rollLudo(
    String roomId, {
    int? seen,
  }) async => NearbyRooms._onlyOnline;

  @override
  Future<Result<Map<String, Object?>>> moveLudo(
    String roomId,
    int piece, {
    int? seen,
  }) async => NearbyRooms._onlyOnline;

  @override
  Future<Result<Map<String, Object?>>> moveKat(
    String roomId,
    Map<String, Object?> move,
  ) => _play(NearbyAsk.move, move);

  @override
  Future<Result<void>> offerKatDraw(String roomId) =>
      _seat.ask(NearbyAsk.offerDraw);

  @override
  Future<Result<void>> answerKatDraw(String roomId, {required bool accept}) =>
      _seat.ask(NearbyAsk.answerDraw, {'accept': accept});

  @override
  Future<Result<void>> resignKat(String roomId) => _seat.ask(NearbyAsk.resign);

  @override
  Future<Result<Map<String, Object?>>> markTicTacToe(
    String roomId,
    int cell, {
    int? seen,
  }) => _play(NearbyAsk.move, {'mv': cell, 'from': seen});

  @override
  Future<Result<Map<String, Object?>>> playCards(
    String roomId,
    Map<String, Object?> move, {
    int? seen,
  }) async => NearbyRooms._onlyOnline;

  @override
  Future<Result<Map<String, Object?>>> shootArrow(
    String roomId,
    Map<String, Object?> shot, {
    int? seen,
  }) => _play(NearbyAsk.move, {'mv': shot, 'from': seen});

  @override
  Future<Result<Map<String, Object?>>> shootCarrom(
    String roomId,
    Map<String, Object?> shot,
  ) => _play(NearbyAsk.shoot, shot);

  @override
  Future<Result<void>> playForLate(String roomId) => _seat.ask(NearbyAsk.late);

  @override
  Future<Result<void>> skipTurn(String roomId) => _seat.ask(NearbyAsk.skip);
}

/// The table, live.
final class NearbyChannels implements RoomChannels {
  const NearbyChannels(this._seat);

  final NearbySeat _seat;

  @override
  RoomChannel open(
    String code, {
    required String userId,
    required String name,
  }) => _NearbyChannel(_seat);
}

final class _NearbyChannel implements RoomChannel {
  _NearbyChannel(this._seat);

  final NearbySeat _seat;

  /// First the room and the chat as they are, then all that happens.
  @override
  late final Stream<RoomUpdate> updates = Stream.multi((listener) {
    final live = _seat.updates.listen(
      listener.addSync,
      onDone: listener.closeSync,
    );
    listener.onCancel = live.cancel;
    if (_seat.snapshot case final snapshot?) {
      listener.add(RoomUpdate.changed(snapshot));
      for (final message in _seat.messages) {
        listener.add(RoomUpdate.said(message, old: true));
      }
    } else {
      listener.add(const RoomUpdate.gone());
    }
  });

  @override
  void send(RoomSignal signal) => _seat.send(signal);

  /// The host tells everyone of every change, in order.
  @override
  Future<void> refresh() async {}

  @override
  void setVisible({required bool visible}) {}

  /// The place at the table is kept: the screen closes, not the visit.
  @override
  Future<void> close() async {}
}
