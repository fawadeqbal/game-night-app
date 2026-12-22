import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// How long a finished room stays open when nobody plays again. A tap opens
/// the player's games, where the result stays.
class RoomCloses extends ConsumerStatefulWidget {
  const RoomCloses(this.room, {required this.onOver, super.key});

  final Room room;

  /// The room should be gone by now.
  final VoidCallback onOver;

  @override
  ConsumerState<RoomCloses> createState() => _RoomClosesState();
}

class _RoomClosesState extends ConsumerState<RoomCloses> {
  static const _every = Duration(seconds: 15);

  /// The server looks once a minute, so give it a little longer.
  static const _patience = Duration(seconds: 90);

  late final Timer _timer;

  Duration? get _left =>
      widget.room.closesAt?.difference(ref.read(servicesProvider).clock.now());

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(_every, (timer) {
      final left = _left;
      if (left != null && left < -_patience) {
        timer.cancel();
        widget.onOver();
      }
      setState(() {});
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final left = _left;
    if (left == null) return const SizedBox.shrink();
    final words = AppLocalizations.of(context);
    final minutes = (left.inSeconds / 60).ceil().clamp(1, 60);
    final text = widget.room.matchId == null
        ? words.roomClosesIn('$minutes')
        : words.matchRoomClosesIn('$minutes');
    return Pressable(
      label: text,
      onTap: () => AppNavigation.of(context).open(AppScreen.history.path),
      builder: (context, {required pressed}) => Container(
        constraints: const BoxConstraints(minHeight: HitTarget.button),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: Space.x8,
          children: [
            CountdownRing(
              Countdown(
                left: left.isNegative ? Duration.zero : left,
                whole: widget.room.rest,
              ),
              size: 18,
              color: GameColors.onFelt,
            ),
            Flexible(child: FeltNote(text)),
          ],
        ),
      ),
    );
  }
}
