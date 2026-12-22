import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' show Rect;

import 'package:flutter_test/flutter_test.dart';
import 'package:game_night/app/code_scanner.dart';
import 'package:game_night/app/sharing.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/gn_domain.dart';

import 'samples.dart';

/// Rooms on a server that does what the host asks, to [current].
final class FakeRooms extends Fake implements RoomsRepository {
  Failure? failure;

  /// Only for the choices made after a room is there.
  Failure? choiceFailure;
  final left = <String>[];

  /// What was asked, in order.
  final asked = <String>[];
  GameRules? made;

  /// The room as it is now. Null once it is closed.
  RoomSnapshot? current = RoomSnapshot(
    room: sampleRoom(),
    players: const [aliInRoom],
  );

  RoomPreview? found;
  RoomBots allBots = const RoomBots();

  /// Rooms of others, and this player's own.
  List<OpenRoom> openOnes = const [];
  List<RoomSummary> own = const [];

  @override
  Future<Result<List<OpenRoom>>> open({GameKind? game}) => _answer([
    for (final room in openOnes)
      if (game == null || room.game == game) room,
  ]);

  @override
  Future<Result<List<RoomSummary>>> mine({
    Set<RoomStatus> statuses = const {RoomStatus.lobby, RoomStatus.playing},
    int limit = 20,
  }) => _answer([
    for (final room in own)
      if (statuses.contains(room.status)) room,
  ]);

  /// Holds every answer until it is done.
  Completer<void>? wait;

  Future<Result<T>> _answer<T>(T value, [Failure? why]) async {
    await wait?.future;
    return switch (why ?? failure) {
      final failure? => Err(failure),
      null => Ok(value),
    };
  }

  Future<Result<void>> _change(
    String what,
    RoomSnapshot Function(RoomSnapshot room) change,
  ) async {
    asked.add(what);
    final result = await _answer<void>(null, choiceFailure);
    if (result.isOk) current = change(current!);
    return result;
  }

  Future<Result<void>> _changeRoom(String what, Room Function(Room r) change) =>
      _change(what, (now) => now.copyWith(room: change(now.room)));

  @override
  Future<Result<void>> leave(String roomId) {
    left.add(roomId);
    return _answer(null);
  }

  @override
  Future<Result<void>> close(String roomId) => _changeRoom('close', (r) => r);

  @override
  Future<Result<String>> create(GameRules rules, {String name = ''}) {
    asked.add('create $name');
    made = rules;
    return _answer('ABC234');
  }

  @override
  Future<Result<String>> join(String code) {
    asked.add('join $code');
    return _answer(code, choiceFailure);
  }

  @override
  Future<Result<RoomPreview?>> preview(String code) => _answer(found);

  @override
  Future<Result<RoomBots>> bots() => _answer(allBots);

  @override
  Future<Result<RoomSnapshot?>> load(String code) => _answer(current);

  @override
  Future<Result<void>> setStake(String roomId, int stake) =>
      _changeRoom('stake $stake', (r) => r.copyWith(stake: stake));

  @override
  Future<Result<void>> setPublic(String roomId, {required bool public}) =>
      _changeRoom('public $public', (r) => r.copyWith(isPublic: public));

  @override
  Future<Result<void>> setRules(String roomId, GameRules rules) =>
      _changeRoom('rules', (r) => r.copyWith(rules: rules));

  @override
  Future<Result<void>> start(String roomId) => _changeRoom('start', (r) {
    // A tournament's match begins once both players said so.
    final ready = {...r.ready, 'ali'};
    return r.matchId == null || ready.length > 1
        ? r.copyWith(status: RoomStatus.playing)
        : r.copyWith(state: {'ready': ready.toList()});
  });

  /// Everyone else says yes to a rematch at once.
  bool everyoneIsIn = false;

  @override
  Future<Result<bool>> rematch(String roomId) async {
    final isStarting = everyoneIsIn;
    final result = await _changeRoom(
      'rematch',
      (r) => isStarting
          ? r.copyWith(
              status: RoomStatus.playing,
              round: r.round + 1,
              turnSeat: 0,
              state: const {},
            )
          : r.copyWith(
              state: {
                ...r.state,
                'rematch': [...r.ready, 'ali'],
              },
            ),
    );
    return switch (result) {
      Ok() => Ok(isStarting),
      Err(:final failure) => Err(failure),
    };
  }

  @override
  Future<Result<void>> reopen(String roomId) =>
      _changeRoom('reopen', (r) => r.copyWith(status: RoomStatus.lobby));

  @override
  Future<Result<BoardReady>> boardReady(String roomId) {
    asked.add('ready');
    return _answer(BoardReady.wait);
  }

  @override
  Future<Result<void>> forfeit(String roomId) =>
      _changeRoom('forfeit', (r) => r);

  @override
  Future<Result<void>> imBack(String roomId) => _changeRoom('back', (r) => r);

  @override
  Future<Result<List<RoomEvent>>> events(String roomId, {required int after}) =>
      _answer(const []);

  /// The server takes no message for this reason.
  Failure? sayFailure;

  @override
  Future<Result<void>> say(String roomId, RoomMessageKind kind, String body) {
    asked.add('say ${kind.name} $body');
    return _answer(null, sayFailure);
  }

  @override
  Future<Result<void>> addBot(String roomId) => _change(
    'add bot',
    (now) => now.copyWith(players: [...now.players, botInRoom]),
  );

  @override
  Future<Result<void>> removeBot(String roomId, String botId) =>
      _remove('remove $botId', botId);

  @override
  Future<Result<void>> kick(String roomId, String userId) =>
      _remove('kick $userId', userId);

  Future<Result<void>> _remove(String what, String userId) => _change(
    what,
    (now) => now.copyWith(
      players: [
        for (final player in now.players)
          if (player.userId != userId) player,
      ],
    ),
  );

  @override
  Future<Result<void>> takeSeat(String roomId, int seat, {String? userId}) =>
      _change('seat $seat ${userId ?? ''}'.trim(), (now) => now);

  @override
  Future<Result<void>> shuffleTeams(String roomId) =>
      _change('shuffle', (now) => now);
}

/// The live line to a room of [FakeRooms]. A test moves the room on with
/// [change] and [tell].
final class FakeRoomChannel implements RoomChannels, RoomChannel {
  FakeRoomChannel(this._rooms);

  final FakeRooms _rooms;
  final sent = <RoomSignal>[];
  bool? isVisible;
  bool isOpen = false;
  late StreamController<RoomUpdate> _updates;

  @override
  RoomChannel open(
    String code, {
    required String userId,
    required String name,
  }) {
    _updates = StreamController(
      sync: true,
      onListen: () {
        isOpen = true;
        unawaited(refresh());
      },
      onCancel: close,
    );
    return this;
  }

  /// Something happens on another phone.
  Future<void> change(RoomSnapshot? room) {
    _rooms.current = room;
    return refresh();
  }

  void tell(RoomUpdate update) => _updates.add(update);

  int _lastMessage = 0;

  /// Someone writes in the chat.
  void says(
    RoomPlayer player,
    String body, {
    RoomMessageKind kind = RoomMessageKind.text,
    bool isOld = false,
  }) => tell(
    RoomUpdate.said(
      RoomMessage(
        id: ++_lastMessage,
        userId: player.userId,
        name: player.name,
        kind: kind,
        body: body,
        at: DateTime(2026, 12, 22),
      ),
      old: isOld,
    ),
  );

  @override
  Stream<RoomUpdate> get updates => _updates.stream;

  @override
  Future<void> refresh() async {
    final room = _rooms.current;
    await Future<void>.value();
    if (!isOpen) return;
    tell(switch (_rooms.failure) {
      final failure? => RoomUpdate.unreachable(failure),
      null when room == null => const RoomUpdate.gone(),
      null => RoomUpdate.changed(room!),
    });
  }

  @override
  void send(RoomSignal signal) => sent.add(signal);

  @override
  void setVisible({required bool visible}) => isVisible = visible;

  @override
  Future<void> close() async => isOpen = false;
}

final class FakeScanner implements CodeScanner {
  /// What the camera sees. Null when the player goes back.
  Result<String?> sees = const Ok(null);

  @override
  Future<Result<String?>> scan({required String cancel}) async => sees;
}

final class FakeSharing implements Sharing {
  /// What was handed over, such as `copy ABC234`.
  final done = <String>[];
  bool hasWhatsApp = true;
  bool hasBrowser = true;

  /// The picture that was last shared.
  Uint8List? picture;

  @override
  Future<void> copy(String text) async => done.add('copy $text');

  @override
  Future<void> share(
    String text, {
    String? title,
    Uint8List? picture,
    Rect? from,
  }) async {
    done.add('share $text');
    this.picture = picture;
  }

  @override
  Future<bool> page(Uri address) async {
    done.add('page $address');
    return hasBrowser;
  }

  @override
  Future<bool> whatsApp(String text) async {
    done.add('whatsapp $text');
    return hasWhatsApp;
  }
}
