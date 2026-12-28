import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/submitting.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/guards.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';

/// What a friend's link opens for someone without an account: one button, and
/// they play today's shot as a guest.
class DailyWelcome extends ConsumerStatefulWidget {
  const DailyWelcome({super.key});

  @override
  ConsumerState<DailyWelcome> createState() => _DailyWelcomeState();
}

class _DailyWelcomeState extends ConsumerState<DailyWelcome>
    with Submitting<DailyWelcome> {
  Future<void> _play() async {
    final words = AppLocalizations.of(context);
    final toasts = ref.read(toastsProvider.notifier);
    await submit(() async {
      final result = await ref.read(servicesProvider).auth.playAsGuest();
      // The shot is on the screen by now.
      if (result case Ok(value: final account)) {
        toasts.show(words.playingAsGuest(account.name));
      }
      return result;
    });
  }

  void _signIn() {
    ref.read(pendingLinkProvider).save(AppScreen.dailyShot.path);
    // Not on top of this page, which the player would come back to signed in.
    AppNavigation.of(context).home();
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    return SignInPage(
      line: words.tagline,
      credit: words.credit,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SignInHeading(
            title: words.dlyWelcomeTitle,
            body: words.dlyWelcomeBody,
          ),
          if (problem case final problem?) Notice(problem),
          GameButton(
            label: words.dlyPlayNow,
            kind: GameButtonKind.gold,
            busyLabel: isBusy ? words.starting : null,
            onPressed: isBusy ? null : _play,
          ),
          // The gold button's edge comes under it.
          const SizedBox(height: Space.x14),
          GameButton(
            label: words.dlyHaveAccount,
            kind: GameButtonKind.secondary,
            fullWidth: true,
            onPressed: isBusy ? null : _signIn,
          ),
        ],
      ),
    );
  }
}
