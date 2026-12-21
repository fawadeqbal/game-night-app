import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// The root widget. Theme, router and providers arrive in F2 to F4.
class GameNightApp extends StatelessWidget {
  const GameNightApp({super.key, this.locale});

  /// Forces a language (tests, the in-app language switch); null follows
  /// the device.
  final Locale? locale;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const _Placeholder(),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder();

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(child: Text(AppLocalizations.of(context).appTitle)),
  );
}
