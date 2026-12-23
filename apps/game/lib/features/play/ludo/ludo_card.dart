import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// What [player]'s game came to. A game of Ludo has far too many rolls to
/// list them.
PlayerCard ludoCard(GameRecordPlayer player, AppLocalizations words) {
  final tally = switch (player.results) {
    [final Map<dynamic, dynamic> map, ...] => LudoTally.fromMap(map.cast()),
    _ => const LudoTally(),
  };
  return (
    title: words.cardRolls,
    stats: [
      ('${player.score}', words.ludoPiecesHome),
      ('${tally.rolls}', words.cardRollCount),
      ('${tally.sixes}', words.cardSixes),
      ('${tally.captures}', words.ludoStatCaptures),
      ('${tally.lost}', words.ludoStatLost),
    ],
    lines: const [],
  );
}
