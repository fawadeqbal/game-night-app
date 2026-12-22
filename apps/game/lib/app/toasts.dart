import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/feel.dart';
import 'package:gn_design_system/gn_design_system.dart';

final toastsProvider = NotifierProvider<Toasts, Toast?>(Toasts.new);

/// A short message at the top of the screen.
@immutable
final class Toast {
  const Toast(this.text, this.kind);

  final String text;
  final ToastKind kind;
}

/// One message at a time: a new one takes the place of the last.
final class Toasts extends Notifier<Toast?> {
  Timer? _hiding;

  @override
  Toast? build() {
    ref.onDispose(() => _hiding?.cancel());
    return null;
  }

  void show(String text, [ToastKind kind = ToastKind.info]) {
    if (kind == ToastKind.error) ref.read(buzzProvider)(BuzzKind.medium);
    state = Toast(text, kind);
    _hiding?.cancel();
    _hiding = Timer(_timeToRead(text, kind), () => state = null);
  }

  /// At least as long as on the web, and longer for more words.
  static Duration _timeToRead(String text, ToastKind kind) {
    final least = kind == ToastKind.error ? 3600 : 2400;
    final reading = text.length * 60;
    return Duration(milliseconds: reading > least ? reading : least);
  }
}

/// Shows the toasts above [child].
class ToastHost extends ConsumerWidget {
  const ToastHost({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final toast = ref.watch(toastsProvider);
    return Stack(
      children: [
        child,
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: IgnorePointer(
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.only(top: Space.x10),
                child: AnimatedSwitcher(
                  duration: Motion.of(context).isReduced
                      ? Duration.zero
                      : const Duration(milliseconds: 300),
                  transitionBuilder: (child, animation) => SlideTransition(
                    position: Tween(
                      begin: const Offset(0, -2),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                  child: toast == null
                      ? const SizedBox.shrink()
                      : Center(
                          key: ObjectKey(toast),
                          heightFactor: 1,
                          child: ToastCard(
                            message: toast.text,
                            kind: toast.kind,
                          ),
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
