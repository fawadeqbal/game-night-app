import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/kept_photo.dart';
import 'package:game_night/app/player_looks.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/talking.dart';
import 'package:game_night/app/waiting.dart';
import 'package:gn_design_system/gn_design_system.dart';

/// The photo of the player with an id, asked for the first time it is needed.
final playerPhotoProvider = Provider.autoDispose.family<ImageProvider?, String>(
  (ref, userId) {
    final photo = photosProvider.of(ref, userId);
    return photo == null ? null : keptPhoto(ref, photo);
  },
);

/// A player's photo, or their initial in their colour. The one way to show
/// another player.
class PlayerAvatar extends ConsumerWidget {
  const PlayerAvatar({
    required this.userId,
    required this.name,
    this.seat,
    this.color,
    this.size = 36,
    this.ring,
    this.isOnline = false,
    super.key,
  });

  final String userId;
  final String name;

  /// Their seat in a room, which gives the colour. Elsewhere it is always the
  /// same one for a player.
  final int? seat;

  /// Instead of that one.
  final Color? color;
  final double size;
  final AvatarRing? ring;

  /// With a green dot.
  final bool isOnline;

  /// The web's `colorIx`, so a player has one colour in both apps.
  static Color colorOf(String userId) {
    final hash = userId.codeUnits.fold(
      0,
      (hash, unit) => (hash * 31 + unit) & 0xFFFFFFFF,
    );
    return _colors[hash % _colors.length];
  }

  /// A player's colour in a room.
  static Color seatColor(int seat) => _colors[seat % _colors.length];

  static const _colors = GameAvatar.colors;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final seat = this.seat;
    return GameAvatar(
      name: name,
      size: size,
      ring: ring,
      isOnline: isOnline,
      isTalking: ref.watch(
        talkingProvider.select((talking) => talking.contains(userId)),
      ),
      frame: ref.watch(playerFrameProvider(userId)),
      color: color ?? (seat == null ? colorOf(userId) : seatColor(seat)),
      image: ref.watch(playerPhotoProvider(userId)),
    );
  }
}

/// The player of this phone, with their photo and the frame they wear.
class MyAvatar extends ConsumerWidget {
  const MyAvatar({
    required this.size,
    this.frame,
    this.isHead = false,
    super.key,
  });

  final double size;

  /// To try one on.
  final AvatarFrame? frame;

  /// At the top of a page: with a ring when they wear no frame.
  final bool isHead;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final account = ref.watch(accountProvider);
    final own = ref.watch(myFrameProvider);
    final worn = frame ?? own;
    return GameAvatar(
      name: account?.name ?? '',
      color: GameAvatar.colors.first,
      size: size,
      frame: worn,
      ring: isHead ? ProfileHead.ringFor(worn) : null,
      image: ref.watch(myPhotoProvider),
    );
  }
}
