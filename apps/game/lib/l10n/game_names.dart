import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_domain/gn_domain.dart';

extension GameNames on AppLocalizations {
  String gameName(GameKind game) => switch (game) {
    GameKind.doubleSix => gameDoubleSix,
    GameKind.snakes => gameSnakes,
    GameKind.carrom => gameCarrom,
    GameKind.kat => gameKat,
    GameKind.ludo => gameLudo,
    GameKind.ticTacToe => gameTicTacToe,
  };

  /// For a tab.
  String gameShort(GameKind game) => switch (game) {
    GameKind.doubleSix => shortDoubleSix,
    GameKind.snakes => shortSnakes,
    GameKind.carrom => gameCarrom,
    GameKind.kat => gameKat,
    GameKind.ludo => gameLudo,
    GameKind.ticTacToe => gameTicTacToe,
  };

  /// The game in a few words.
  String gameTag(GameKind game) => switch (game) {
    GameKind.doubleSix => tagDoubleSix,
    GameKind.snakes => tagSnakes,
    GameKind.carrom => tagCarrom,
    GameKind.kat => tagKat,
    GameKind.ludo => tagLudo,
    GameKind.ticTacToe => tagTicTacToe,
  };

  /// The game in a sentence or two.
  String gameAbout(GameKind game) => switch (game) {
    GameKind.doubleSix => aboutDoubleSix,
    GameKind.snakes => aboutSnakes,
    GameKind.carrom => aboutCarrom,
    GameKind.kat => aboutKat,
    GameKind.ludo => aboutLudo,
    GameKind.ticTacToe => aboutTicTacToe,
  };
}
