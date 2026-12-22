import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/player_avatar.dart';
import 'package:game_night/features/friends/calls.dart';
import 'package:game_night/features/friends/pending_invites.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/app_router.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_design_system/gn_design_system.dart';

/// Shows the calls to a game above [child].
class CallHost extends ConsumerWidget {
  const CallHost({required this.child, super.key});

  final Widget child;

  static const double _widest = 520;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final calls = ref.watch(callsProvider);
    return Stack(
      children: [
        child,
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.all(Space.x8),
              child: Center(
                heightFactor: 1,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: _widest),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    spacing: Space.x8,
                    children: [
                      for (final call in calls)
                        _SlidingCall(call, key: ValueKey(call)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Slides down, and goes by itself after a while. A swipe up puts it away.
class _SlidingCall extends ConsumerStatefulWidget {
  const _SlidingCall(this.call, {super.key});

  final Call call;

  @override
  ConsumerState<_SlidingCall> createState() => _SlidingCallState();
}

class _SlidingCallState extends ConsumerState<_SlidingCall>
    with SingleTickerProviderStateMixin {
  static const _stay = Duration(seconds: 15);
  static const double _flick = 200;

  late final _in = AnimationController(vsync: this);
  Timer? _leaving;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_in.isDismissed) {
      unawaited(_in.animateTo(1, duration: Motion.of(context).swipe));
    }
    _wait();
  }

  @override
  void dispose() {
    _leaving?.cancel();
    _in.dispose();
    super.dispose();
  }

  /// It stays for someone who has it read to them.
  void _wait() {
    _leaving?.cancel();
    _leaving = MediaQuery.accessibleNavigationOf(context)
        ? null
        : Timer(_stay, _leave);
  }

  Future<void> _leave() async {
    _leaving?.cancel();
    await _in.animateTo(0, duration: Motion.of(context).swipe);
    if (mounted) ref.read(callsProvider.notifier).close(widget.call);
  }

  void _go(String location) {
    ref.read(callsProvider.notifier).close(widget.call);
    AppNavigation(ref.read(routerProvider)).open(location);
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    return SlideTransition(
      position: Tween(
        begin: const Offset(0, -1.6),
        end: Offset.zero,
      ).animate(CurvedAnimation(parent: _in, curve: Curves.easeOutCubic)),
      child: Listener(
        onPointerDown: (_) => _leaving?.cancel(),
        onPointerUp: (_) => _wait(),
        onPointerCancel: (_) => _wait(),
        child: GestureDetector(
          onVerticalDragEnd: (drag) =>
              drag.primaryVelocity! < -_flick ? unawaited(_leave()) : null,
          child: switch (widget.call) {
            InviteCall(:final invite) => NoticeCard(
              leading: PlayerAvatar(
                userId: invite.fromId,
                name: invite.fromName,
                size: 40,
              ),
              caption: invite.isTournament
                  ? words.invitedToCup(invite.fromName)
                  : words.invitedToPlay(invite.fromName),
              title: invite.title,
              action: words.join,
              onAction: () => _go(invite.place),
              dismissLabel: words.dismiss,
              onDismiss: () => unawaited(_leave()),
            ),
            GameCall(:final room) => NoticeCard(
              leading: const NoticeBadge(GameIcons.play),
              caption: words.gameStillOn,
              title: room.name,
              action: words.goBackToGame,
              onAction: () => _go(AppScreen.room.location(room.code)),
              dismissLabel: words.dismiss,
              onDismiss: () => unawaited(_leave()),
            ),
          },
        ),
      ),
    );
  }
}
