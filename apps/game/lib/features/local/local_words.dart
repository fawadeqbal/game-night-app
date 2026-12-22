import 'package:game_night/features/local/local_table.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:material_ui/material_ui.dart';

/// What sets the two ways to play on this phone apart on their screens.
extension LocalModeLook on LocalMode {
  AppScreen get screen => switch (this) {
    LocalMode.computer => AppScreen.cpu,
    LocalMode.onePhone => AppScreen.offline,
  };

  /// The address of the game itself, after its screen's.
  static const game = 'play';

  String title(AppLocalizations words) => switch (this) {
    LocalMode.computer => words.titleCpu,
    LocalMode.onePhone => words.playOnOnePhone,
  };

  String pickNote(AppLocalizations words) => switch (this) {
    LocalMode.computer => words.pickPracticeNote,
    LocalMode.onePhone => words.pickOnePhoneNote,
  };

  String pickNext(AppLocalizations words, String game) => switch (this) {
    LocalMode.computer => words.pickPracticeNext(game),
    LocalMode.onePhone => words.pickOnePhoneNext(game),
  };

  /// What a game's card says about it.
  (TableNumber, TableNumber) facts(AppLocalizations words) => switch (this) {
    LocalMode.computer => (
      TableNumber(words.against, Text(words.computer)),
      TableNumber(words.coinsLabel, Text(words.noneOf)),
    ),
    LocalMode.onePhone => (
      TableNumber(words.rulePlayers, Text(words.onePhone)),
      TableNumber(words.internet, Text(words.notNeeded)),
    ),
  };
}
