import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';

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

  /// Asks for everyone on a new screen in one go.
  void want(String userId) {
    if (state.containsKey(userId) || !_wanted.add(userId)) return;
    if (_wanted.length == 1) unawaited(Future.microtask(_ask));
  }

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

/// A player's photo, or their initial in their colour. The one way to show
/// another player.
class PlayerAvatar extends ConsumerStatefulWidget {
  const PlayerAvatar({
    required this.userId,
    required this.name,
    this.seat,
    this.size = 36,
    super.key,
  });

  final String userId;
  final String name;

  /// Their seat in a room, which gives the colour. Elsewhere it is always the
  /// same one for a player.
  final int? seat;
  final double size;

  /// The web's `colorIx`, so a player has one colour in both apps.
  static Color colorOf(String userId) {
    final hash = userId.codeUnits.fold(
      0,
      (hash, unit) => (hash * 31 + unit) & 0xFFFFFFFF,
    );
    return _colors[hash % _colors.length];
  }

  static const _colors = GameAvatar.colors;

  @override
  ConsumerState<PlayerAvatar> createState() => _PlayerAvatarState();
}

class _PlayerAvatarState extends ConsumerState<PlayerAvatar> {
  @override
  void initState() {
    super.initState();
    ref.read(photosProvider.notifier).want(widget.userId);
  }

  @override
  void didUpdateWidget(PlayerAvatar old) {
    super.didUpdateWidget(old);
    if (old.userId != widget.userId) {
      ref.read(photosProvider.notifier).want(widget.userId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final photo = ref.watch(
      photosProvider.select((photos) => photos[widget.userId]),
    );
    final seat = widget.seat;
    return GameAvatar(
      name: widget.name,
      size: widget.size,
      color: seat == null
          ? PlayerAvatar.colorOf(widget.userId)
          : GameAvatar.colors[seat % GameAvatar.colors.length],
      image: photo == null
          ? null
          : NetworkImage(
              '${ref.read(servicesProvider).profile.photoUrl(photo)}',
            ),
    );
  }
}
