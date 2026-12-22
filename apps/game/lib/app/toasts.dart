import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/feel.dart';
import 'package:game_night/l10n/failure_words.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';

final toastsProvider = NotifierProvider<Toasts, Toast?>(Toasts.new);

/// A short message at the top of the screen.
@immutable
final class Toast {
  const Toast(String this._text, this.kind, {this.undo}) : _failure = null;

  /// Why something didn't work, in words for the player.
  const Toast.failure(Failure this._failure)
    : _text = null,
      undo = null,
      kind = ToastKind.error;

  final String? _text;
  final Failure? _failure;
  final ToastKind kind;

  /// Brings back what was just taken away.
  final void Function()? undo;

  String text(AppLocalizations words) => _text ?? words.problem(_failure!);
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
    _show(Toast(text, kind), length: text.length);
  }

  /// For something that went at once and can come back.
  void showUndo(String text, void Function() undo) =>
      _show(Toast(text, ToastKind.info, undo: undo), length: text.length);

  void _undo(Toast toast) {
    _hiding?.cancel();
    state = null;
    toast.undo?.call();
  }

  /// For a failure outside a form. Forms show it above themselves.
  void showFailure(Failure failure) => _show(Toast.failure(failure));

  /// Most failures are about 60 letters.
  void _show(Toast toast, {int length = 60}) {
    if (toast.kind == ToastKind.error) {
      ref.read(buzzProvider)(BuzzKind.medium);
    }
    state = toast;
    _hiding?.cancel();
    _hiding = Timer(
      toast.undo == null ? _timeToRead(length, toast.kind) : _timeToUndo,
      () => state = null,
    );
  }

  static const _timeToUndo = Duration(seconds: 6);

  /// At least as long as on the web, and longer for more words.
  static Duration _timeToRead(int length, ToastKind kind) {
    final least = kind == ToastKind.error ? 3600 : 2400;
    final reading = length * 60;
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
            ignoring: toast?.undo == null,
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
                            message: toast.text(AppLocalizations.of(context)),
                            kind: toast.kind,
                            actionLabel: AppLocalizations.of(context).undo,
                            onAction: toast.undo == null
                                ? null
                                : () => ref
                                      .read(toastsProvider.notifier)
                                      ._undo(toast),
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
