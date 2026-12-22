import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';

/// Whether the player can see the app. False in the background and behind the
/// lock screen, but not under a notification shade or a call banner.
///
/// Anything that listens, asks again and again or shows the player as online
/// follows this, so the app is quiet in a pocket and catches up on return.
final isVisibleProvider = NotifierProvider<IsVisibleNotifier, bool>(
  IsVisibleNotifier.new,
);

final class IsVisibleNotifier extends Notifier<bool> {
  @override
  bool build() {
    final life = AppLifecycleListener(
      onShow: () => state = true,
      onHide: () => state = false,
    );
    ref.onDispose(life.dispose);
    return switch (WidgetsBinding.instance.lifecycleState) {
      AppLifecycleState.hidden || AppLifecycleState.paused => false,
      _ => true,
    };
  }
}

/// The screens that want the phone's screen to stay on.
final _awakeProvider = NotifierProvider<_Awake, int>(_Awake.new);

final class _Awake extends Notifier<int> {
  @override
  int build() {
    final keepAwake = ref.watch(servicesProvider).keepAwake;
    listenSelf((before, now) {
      if ((before ?? 0) > 0 != now > 0) unawaited(keepAwake(on: now > 0));
    });
    return 0;
  }

  /// After the frame, because a provider can't change while one is built.
  void change(int by) => unawaited(
    Future.microtask(() {
      if (ref.mounted) state += by;
    }),
  );
}

/// Keeps the phone's screen on while [child] is on show and [on], such as a
/// lobby or a game where it's someone else's turn. A sheet over it changes
/// nothing; another screen over it lets the phone sleep.
class KeepAwake extends ConsumerStatefulWidget {
  const KeepAwake({required this.child, this.on = true, super.key});

  final bool on;
  final Widget child;

  @override
  ConsumerState<KeepAwake> createState() => _KeepAwakeState();
}

class _KeepAwakeState extends ConsumerState<KeepAwake> {
  late final _awake = ref.read(_awakeProvider.notifier);
  bool _isHolding = false;

  void _set({required bool on}) {
    if (on == _isHolding) return;
    _isHolding = on;
    _awake.change(on ? 1 : -1);
  }

  @override
  void dispose() {
    _set(on: false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // The navigator stops the tickers of a screen that is fully covered.
    _set(on: widget.on && TickerMode.valuesOf(context).enabled);
    return widget.child;
  }
}
