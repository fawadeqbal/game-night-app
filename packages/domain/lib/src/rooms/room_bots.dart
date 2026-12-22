import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gn_domain/src/game_kind.dart';

part 'room_bots.freezed.dart';

/// The bots a host can invite to a friendly room, as the team set them up.
/// Nobody can add one until this is known.
@freezed
abstract class RoomBots with _$RoomBots {
  const factory RoomBots({
    /// Every bot's user id.
    @Default(<String>{}) Set<String> ids,

    /// The games they play. Empty when they are switched off.
    @Default(<GameKind>{}) Set<GameKind> games,
    @Default(0) int mostPerRoom,
  }) = _RoomBots;

  const RoomBots._();

  bool isBot(String userId) => ids.contains(userId);
}
