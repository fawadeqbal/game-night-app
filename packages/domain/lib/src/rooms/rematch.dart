import 'package:gn_domain/src/rooms/room.dart';
import 'package:gn_domain/src/rooms/room_bots.dart';

enum RematchStep {
  /// Everyone else left.
  alone,

  /// Nobody asked yet.
  open,

  /// Someone else asked, and this player hasn't answered.
  asked,

  /// This player said yes and waits for the others.
  waiting,
}

/// Who wants to play again. It starts once every person has said yes; bots
/// always do.
final class Rematch {
  Rematch(this._snapshot, {required this.userId, this.bots = const RoomBots()});

  final RoomSnapshot _snapshot;
  final String userId;
  final RoomBots bots;

  Room get _room => _snapshot.room;

  /// Everyone still here, this player first.
  late final List<RoomPlayer> here = [
    for (final player in _snapshot.players)
      if (player.userId == userId) player,
    ...others,
  ];

  late final List<RoomPlayer> others = [
    for (final player in _snapshot.players)
      if (player.userId != userId) player,
  ];

  /// The others who have to say yes themselves.
  late final List<RoomPlayer> people = [
    for (final player in others)
      if (!bots.isBot(player.userId)) player,
  ];

  late final List<RoomPlayer> askers = [
    for (final player in people)
      if (_room.ready.contains(player.userId)) player,
  ];

  late final List<RoomPlayer> undecided = [
    for (final player in people)
      if (!_room.ready.contains(player.userId)) player,
  ];

  bool isIn(RoomPlayer player) =>
      bots.isBot(player.userId) || _room.ready.contains(player.userId);

  RematchStep get step {
    if (others.isEmpty) return RematchStep.alone;
    if (_room.ready.contains(userId)) return RematchStep.waiting;
    return askers.isEmpty ? RematchStep.open : RematchStep.asked;
  }
}
