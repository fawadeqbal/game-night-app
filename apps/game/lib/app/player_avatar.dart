import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';

/// Someone only this phone knows: `bot:1`, or `friend:2`.
bool isLocalId(String userId) => userId.contains(':');

/// Photos of the players that were on a screen, by user id. Null for someone
/// without one.
final photosProvider = NotifierProvider<Photos, Map<String, String?>>(
  Photos.new,
);

final class Photos extends Notifier<Map<String, String?>> {
  final _wanted = <String>{};

  @override
  Map<String, String?> build() {
    ref.watch(accountProvider.select((account) => account?.id));
    return const {};
  }

  /// Asks for everyone on a new screen in one go. Computer players and friends
  /// on this phone have none to ask for.
  void want(String userId) {
    if (isLocalId(userId)) return;
    if (state.containsKey(userId) || !_wanted.add(userId)) return;
    if (_wanted.length == 1) unawaited(Future.microtask(_ask));
  }

  /// Asks again the next time they are on a screen: the photo is another one.
  void forget(String userId) => state = {...state}..remove(userId);

  Future<void> _ask() async {
    if (!ref.mounted) return;
    final ids = {..._wanted};
    final result = await ref.read(servicesProvider).profile.photos(ids);
    if (!ref.mounted) return;
    _wanted.removeAll(ids);
    // A failure is asked again the next time they are on a screen.
    if (result case Ok(value: final found)) {
      state = {...state, for (final id in ids) id: found[id]};
    }
    if (_wanted.isNotEmpty) unawaited(_ask());
  }
}

/// The photo of the player with an id, asked for the first time it is needed.
final playerPhotoProvider = Provider.autoDispose.family<ImageProvider?, String>(
  (ref, userId) {
    unawaited(
      Future.microtask(() {
        if (ref.mounted) ref.read(photosProvider.notifier).want(userId);
      }),
    );
    final photo = ref.watch(photosProvider.select((all) => all[userId]));
    return photo == null
        ? null
        : NetworkImage(
            '${ref.watch(servicesProvider).profile.photoUrl(photo)}',
          );
  },
);

/// A player's photo, or their initial in their colour. The one way to show
/// another player.
class PlayerAvatar extends ConsumerWidget {
  const PlayerAvatar({
    required this.userId,
    required this.name,
    this.seat,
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
      color: seat == null ? colorOf(userId) : seatColor(seat),
      image: ref.watch(playerPhotoProvider(userId)),
    );
  }
}
