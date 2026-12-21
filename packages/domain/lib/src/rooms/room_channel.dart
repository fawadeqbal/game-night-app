import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/src/rooms/room.dart';

part 'room_channel.freezed.dart';

/// Opens rooms to follow live.
// ignore: one_member_abstracts, a repository like the others.
abstract interface class RoomChannels {
  /// Follows the room with [code] as [userId]. [watching] is for someone who
  /// isn't playing; [name] is what players see for them.
  RoomChannel open(
    String code, {
    required String userId,
    required String name,
    bool watching = false,
  });
}

/// One room, live. It reconnects by itself and catches up on what it missed,
/// so every [RoomEvent] arrives exactly once, however bad the connection. One
/// that was lost on the way comes late, before the next [RoomChanged].
abstract interface class RoomChannel {
  /// Listening opens the room. Cancelling closes the channel. One listener.
  Stream<RoomUpdate> get updates;

  /// Tells the other phones something that is only worth seeing now. Nothing
  /// is saved, and nothing is sent while the connection is down.
  void send(RoomSignal signal);

  /// Reads the room again, such as after this phone's own move.
  Future<void> refresh();

  /// The app went to the background or came back.
  void setVisible({required bool visible});

  Future<void> close();
}

/// What a [RoomChannel] tells its listener.
@freezed
sealed class RoomUpdate with _$RoomUpdate {
  /// The room as it is now. Events that led to it have already been given.
  const factory RoomUpdate.changed(RoomSnapshot snapshot) = RoomChanged;

  /// Something new happened: a roll, a join, a pot won.
  const factory RoomUpdate.happened(RoomEvent event) = RoomHappened;

  /// Someone wrote in the chat. Earlier messages come first, with [old].
  const factory RoomUpdate.said(RoomMessage message, {required bool old}) =
      RoomSaid;

  const factory RoomUpdate.signalled(RoomSignal signal) = RoomSignalled;

  /// Who is watching without playing.
  const factory RoomUpdate.watchers(List<RoomWatcher> watchers) =
      RoomWatchersChanged;

  /// The room can't be read right now. It keeps trying; [RoomChanged] follows
  /// when it works again.
  const factory RoomUpdate.unreachable(Failure failure) = RoomUnreachable;

  /// The room closed, or the player isn't in it any more. Nothing follows.
  const factory RoomUpdate.gone() = RoomGone;
}

/// Something shown on the other phones as it happens, and never saved.
@freezed
sealed class RoomSignal with _$RoomSignal {
  /// This player tapped Roll: spin the die until the result comes.
  const factory RoomSignal.rolling({
    required int seat,
    required String userId,
  }) = RollingSignal;

  /// Where the shooter is aiming. Carrom reads [aim].
  const factory RoomSignal.aim(Map<String, Object?> aim) = AimSignal;

  /// An emote from a player. [emoteId] is one the server lists.
  const factory RoomSignal.emote({
    required String emoteId,
    required String userId,
    required String name,
  }) = EmoteSignal;

  /// Applause from someone watching.
  const factory RoomSignal.cheer({
    required String emoji,
    required String name,
  }) = CheerSignal;

  /// Voice chat setting up a call. Only the voice package reads [data].
  const factory RoomSignal.voice(Map<String, Object?> data) = VoiceSignal;

  /// The host closed the room.
  const factory RoomSignal.closed() = ClosedSignal;
}

enum RoomMessageKind { text, emote, sticker }

/// A line in the room's chat.
@freezed
abstract class RoomMessage with _$RoomMessage {
  const factory RoomMessage({
    required int id,
    required String userId,
    required String name,
    required RoomMessageKind kind,

    /// The text, the emoji, or the sticker's id.
    required String body,
    required DateTime at,
  }) = _RoomMessage;
}

@freezed
abstract class RoomWatcher with _$RoomWatcher {
  const factory RoomWatcher({required String userId, required String name}) =
      _RoomWatcher;
}
