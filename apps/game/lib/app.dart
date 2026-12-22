import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/live.dart';
import 'package:game_night/app/looks.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/features/home/ongoing_cards.dart';
import 'package:game_night/features/shell/maintenance_screen.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/app_router.dart';
import 'package:gn_design_system/gn_design_system.dart';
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
  /// Coming back to the app renews what is old.
  late final _life = AppLifecycleListener(
    onResume: () {
      unawaited(ref.read(servicesProvider).refresh());
      ref.invalidate(ongoingProvider);
    },
  );

  @override
  void initState() {
    super.initState();
    _life;
    // Listening is what shows this player as online.
    ref.listenManual(onlineProvider, (_, _) {});
  }

  @override
  void dispose() {
    _life.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
    debugShowCheckedModeBanner: false,
    theme: GameTheme.build(ref.watch(boardProvider), Brightness.light),
    darkTheme: GameTheme.build(ref.watch(boardProvider), Brightness.dark),
    themeMode: ref.watch(modeProvider),
    locale: ref.watch(languageProvider) ?? widget.locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    routerConfig: ref.watch(routerProvider),
    builder: (context, screen) =>
        MaintenanceGate(child: ToastHost(child: screen!)),
  );
}
