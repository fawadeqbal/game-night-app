import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// How [player] ran, roll by roll.
PlayerCard snakesCard(GameRecordPlayer player, AppLocalizations words) {
  final moves = [
    for (final move in player.results)
      SnakesMove.fromMap((move! as Map).cast()),
  ];
  int count(bool Function(SnakesMove move) test) => moves.where(test).length;
  int most(int Function(SnakesMove move) of) =>
      moves.fold(0, (most, move) => of(move) > most ? of(move) : most);
  return (
    title: words.cardRolls,
    stats: [
      ('${moves.length}', words.cardRollCount),
      ('${count((m) => m.via == SnakesVia.ladder)}', words.cardLadders),
      ('${count((m) => m.via == SnakesVia.snake)}', words.cardSnakes),
      ('${count((m) => m.face == 6)}', words.cardSixes),
      ('${most((m) => m.to - m.land)}', words.cardBestClimb),
      ('${most((m) => m.land - m.to)}', words.cardWorstFall),
    ],
    lines: [
      for (final move in moves)
        CardLine(
          face: move.face,
          steps: move.isOver
              ? [words.cardStays('${move.from}')]
              : [
                  '${move.from}',
                  '${move.land}',
                  if (move.via != null) '${move.to}',
                ],
          note: switch (move.via) {
            SnakesVia.ladder => words.cardClimbed('${move.to - move.land}'),
            SnakesVia.snake => words.cardFell('${move.land - move.to}'),
            null => null,
          },
          tone: switch (move.via) {
            SnakesVia.ladder => CardTone.good,
            SnakesVia.snake => CardTone.bad,
            null => CardTone.plain,
          },
        ),
    ],
  );
}
