import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_domain/gn_domain.dart';

extension GameNames on AppLocalizations {
  String gameName(GameKind game) => switch (game) {
    GameKind.doubleSix => gameDoubleSix,
    GameKind.snakes => gameSnakes,
    GameKind.carrom => gameCarrom,
    GameKind.kat => gameKat,
  };
}
