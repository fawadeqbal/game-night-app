import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/ahead.dart';
import 'package:game_night/app/alerts.dart';
import 'package:game_night/app/connection.dart';
import 'package:game_night/app/cues.dart';
import 'package:game_night/app/graphics.dart';
import 'package:game_night/app/life.dart';
import 'package:game_night/app/live.dart';
import 'package:game_night/app/looks.dart';
import 'package:game_night/app/page_edges.dart';
import 'package:game_night/app/player_looks.dart';
import 'package:game_night/app/reward_pop.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/features/bump/bump_host.dart';
import 'package:game_night/features/daily/daily_sender.dart';
import 'package:game_night/features/friends/call_host.dart';
import 'package:game_night/features/home/ongoing_cards.dart';
import 'package:game_night/features/phone_widgets/home_widgets_host.dart';
import 'package:game_night/features/shell/maintenance_screen.dart';
import 'package:game_night/features/training/training_host.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/app_router.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/here.dart';
import 'package:game_night/router/links.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:material_ui/material_ui.dart';

/// The root widget: theme, language and router.
class GameNightApp extends ConsumerStatefulWidget {
  const GameNightApp({super.key, this.locale});

  /// The language until the player picks one; null follows the device.
  final Locale? locale;

  @override
  ConsumerState<GameNightApp> createState() => _GameNightAppState();
}

class _GameNightAppState extends ConsumerState<GameNightApp> {
  StreamSubscription<RefusedAction>? _refused;
  StreamSubscription<String>? _opened;

  @override
  void dispose() {
    unawaited(_refused?.cancel());
    unawaited(_opened?.cancel());
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    // Something done offline that the server didn't want after all.
    _refused = ref
        .read(servicesProvider)
        .outbox
        .refused
        .listen(
          (action) =>
              ref.read(toastsProvider.notifier).showFailure(action.failure),
        );
    // A notification that was tapped while the game is open.
    _opened = ref.read(servicesProvider).alertPhone.opened.listen((link) {
      final address = Uri.tryParse(link);
      if (address == null || ref.read(accountProvider) == null) return;
      AppNavigation(ref.read(routerProvider)).open(locationFromLink(address));
    });
    ref
      // Listening is what shows this player as online.
      ..listenManual(onlineProvider, (_, _) {})
      ..listenManual(tellDeviceProvider, (_, _) {})
      ..listenManual(aheadProvider, (_, _) {})
      ..listenManual(keepAlertsProvider, (_, _) {})
      // Whoever is there has seen what leads there.
      ..listenManual(hereProvider, (_, here) {
        final screen = AppScreen.at(here);
        if (screen == null ||
            screen == AppScreen.home ||
            screen == AppScreen.notifications ||
            ref.read(accountProvider) == null) {
          return;
        }
        unawaited(ref.read(servicesProvider).notifications.markPathRead(here));
      })
      // Coming back to the app renews what is old.
      ..listenManual(isVisibleProvider, (_, isVisible) {
        if (!isVisible) return;
        unawaited(ref.read(servicesProvider).refresh());
        ref.invalidate(ongoingProvider);
      });
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
    debugShowCheckedModeBanner: false,
    theme: GameTheme.build(ref.watch(boardProvider), Brightness.light),
    darkTheme: GameTheme.build(ref.watch(boardProvider), Brightness.dark),
    themeMode: ref.watch(modeProvider),
    // At once, as on the web. Fading would build the whole app a dozen times.
    themeAnimationStyle: AnimationStyle.noAnimation,
    locale: ref.watch(languageProvider) ?? widget.locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    routerConfig: ref.watch(routerProvider),
    // The material gives its text style to what is above every screen, such as
    // a toast.
    builder: (context, screen) => Material(
      type: MaterialType.transparency,
      child: PageEdges(
        child: NavButtonGuard(
          child: WornDice(
            skin: ref.watch(
              playerDiceProvider(ref.watch(accountProvider)?.id ?? ''),
            ),
            child: WornLogo(
              color: ref.watch(logoColorProvider),
              child: GraphicsHost(
                child: TapSoundHost(
                  child: ConnectionHost(
                    child: MaintenanceGate(
                      child: ToastHost(
                        child: RewardPopHost(
                          child: CallHost(
                            child: BumpHost(
                              child: TrainingHost(
                                child: DailyHost(
                                  child: HomeWidgetsHost(child: screen!),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
