import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/live.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Whether what counts now is connected, and whether that is a line of its
/// own.
final _lineProvider = Provider<({bool isUp, bool isOwn})>((ref) {
  final own = ref.watch(ownLineProvider);
  return (isUp: own ?? ref.watch(isOnlineProvider), isOwn: own != null);
});

/// Says so while the phone is offline, and for a moment when it's back. The
/// app moves down for it, so it never covers a button.
class ConnectionHost extends ConsumerStatefulWidget {
  const ConnectionHost({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<ConnectionHost> createState() => _ConnectionHostState();
}

class _ConnectionHostState extends ConsumerState<ConnectionHost> {
  static const _backFor = Duration(seconds: 2);

  Timer? _hiding;

  @override
  void dispose() {
    _hiding?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final (isUp: isOnline, :isOwn) = ref.watch(_lineProvider);
    ref.listen(_lineProvider, (before, line) {
      _hiding?.cancel();
      // Another line that is up is no news.
      _hiding = line.isUp && before?.isOwn == line.isOwn
          ? Timer(_backFor, () => setState(() => _hiding = null))
          : null;
    });
    final isShown = !isOnline || _hiding != null;
    final media = MediaQuery.of(context);
    return TweenAnimationBuilder(
      tween: Tween<double>(end: isShown ? 1 : 0),
      duration: Motion.of(context).isReduced
          ? Duration.zero
          : const Duration(milliseconds: 300),
      curve: Curves.easeOut,
      child: widget.child,
      builder: (context, shown, child) => Column(
        children: [
          if (shown > 0)
            ClipRect(
              child: Align(
                alignment: Alignment.bottomCenter,
                heightFactor: shown,
                child: ConnectionBar(
                  text: switch ((isOnline, isOwn)) {
                    (true, true) => words.nearbyBack,
                    (true, false) => words.backOnline,
                    (false, true) => words.nearbyLost,
                    (false, false) => words.reconnecting,
                  },
                  isBack: isOnline,
                ),
              ),
            ),
          Expanded(
            // The bar takes over the space of the status bar as it comes in,
            // so the app moves by the height of its text and never jumps.
            child: MediaQuery(
              data: media.copyWith(
                padding: media.padding.copyWith(
                  top: media.padding.top * (1 - shown),
                ),
                viewPadding: media.viewPadding.copyWith(
                  top: media.viewPadding.top * (1 - shown),
                ),
              ),
              child: child!,
            ),
          ),
        ],
      ),
    );
  }
}

/// How old [copy] is, for when the phone can't ask for a newer one. Takes no
/// room while it can.
class AsOfNote extends ConsumerWidget {
  const AsOfNote(this.copy, {super.key});

  final Copy<Object?>? copy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final at = copy?.at.toLocal();
    if (at == null || ref.watch(isOnlineProvider)) {
      return const SizedBox.shrink();
    }
    final language = Localizations.localeOf(context).languageCode;
    final now = ref.watch(servicesProvider).clock.now().toLocal();
    final isToday = DateUtils.isSameDay(at, now);
    final when = isToday
        ? DateFormat.jm(language)
        : DateFormat.MMMd(language).add_jm();
    return SmallNote(
      AppLocalizations.of(context).savedAt(when.format(at)),
      textAlign: TextAlign.center,
    );
  }
}

extension AskAgainOnline on Ref {
  /// Asks again when the connection is back, if [result] failed without one.
  void askAgainOnline(Result<Object?> result) {
    if (result case Err(failure: NetworkFailure())) {
      listen(isOnlineProvider, (_, isOnline) {
        if (isOnline) invalidateSelf();
      });
    }
  }
}
