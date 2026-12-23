import 'package:gn_design_system/src/looks/avatar_frame.dart';
import 'package:material_ui/material_ui.dart';

/// A player as one of a side, such as the second of a team on the [Podium].
@immutable
final class PlayerFace {
  const PlayerFace({
    required this.name,
    required this.color,
    this.image,
    this.frame = AvatarFrame.none,
  });

  final String name;
  final Color color;
  final ImageProvider? image;

  /// The one they wear.
  final AvatarFrame frame;
}

/// A player on the [Podium], in finishing order. A team of two shares one
/// block: it is one [PodiumPlayer] with a [partner].
@immutable
final class PodiumPlayer {
  const PodiumPlayer({
    required this.name,
    required this.color,
    required this.place,
    required this.placeLabel,
    required this.score,
    required this.unit,
    this.image,
    this.frame = AvatarFrame.none,
    this.partner,
    this.teamName,
    this.me = false,
    this.left = false,
    this.forfeit = false,
    this.onOpen,
  });

  final String name;
  final Color color;
  final ImageProvider? image;

  /// The one they wear, in place of the ring of their place.
  final AvatarFrame frame;
  final PlayerFace? partner;

  /// Both names, such as "Fawad & Sara". Set with [partner].
  final String? teamName;

  /// What stands on the block.
  String get title => teamName ?? name;

  /// 1 for the winner; equal scores share a place.
  final int place;

  /// The place in words on the block ("1st"), or a dash.
  final String placeLabel;
  final String score;

  /// The small word under the score ("points", or "left").
  final String unit;
  final bool me;

  /// No longer in the room: dimmed.
  final bool left;

  /// Left during the game: dimmed, no crown, score struck through.
  final bool forfeit;

  /// Shows who they are.
  final VoidCallback? onOpen;
}
