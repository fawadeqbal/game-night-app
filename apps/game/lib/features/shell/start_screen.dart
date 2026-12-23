import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:material_ui/material_ui.dart';

/// What shows while the app gets ready, before anything the player chose is
/// known: the classic board, in the phone's language.
class StartScreen extends StatelessWidget {
  const StartScreen({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: GameTheme.build(Board.classic, Brightness.light),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    // Not `home`, which would tell a browser that it shows the first page, and
    // then the link that opened it is lost.
    builder: (context, _) {
      final words = AppLocalizations.of(context);
      return StartPage(loading: words.loading, credit: words.credit);
    },
  );
}
