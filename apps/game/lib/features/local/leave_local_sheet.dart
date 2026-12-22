import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/features/local/local_session.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_design_system/gn_design_system.dart';

/// Asks what becomes of a game on this phone that is left before its end: it
/// waits for another day, or it is over.
Future<void> showLeaveLocalSheet(BuildContext context) =>
    showGameSheet(context, builder: (_) => const _LeaveLocal());

class _LeaveLocal extends ConsumerWidget {
  const _LeaveLocal();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final session = ref.watch(localPlayProvider.notifier);

    void goHome(String said) {
      ref.read(toastsProvider.notifier).show(said);
      AppNavigation.of(context).home();
    }

    return GameSheet(
      title: words.leaveGameTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x10,
        children: [
          Lead(words.leaveLocalNote),
          GameButton(
            label: words.keepPlaying,
            kind: GameButtonKind.gold,
            onPressed: Navigator.of(context).pop,
          ),
          GameButton(
            label: words.saveAndLeave,
            kind: GameButtonKind.soft,
            onPressed: () => goHome(words.gameKept),
          ),
          ConfirmButton(
            label: words.endGame,
            confirmLabel: words.tapAgainEnd,
            kind: GameButtonKind.danger,
            onConfirmed: () {
              session.abandon();
              goHome(words.gameEnded);
            },
          ),
        ],
      ),
    );
  }
}
