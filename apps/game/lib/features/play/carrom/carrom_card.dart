import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// How [player] shot, stroke by stroke, with the boards their side won.
PlayerCard carromCard(GameRecordPlayer player, AppLocalizations words) {
  final lines = [
    for (final line in player.results)
      CarromLine.fromMap((line! as Map).cast()),
  ];
  final turns = lines.whereType<CarromTurn>();
  int pocketed(CarromColor color) => turns.fold(
    0,
    (sum, turn) => sum + turn.pocketed.where((c) => c == color).length,
  );
  final hasQueen = turns.any((turn) => turn.queen == CarromQueen.cover);
  bool isFoul(CarromTurn turn) => turn.foul != null || turn.illegal != null;
  return (
    title: words.cardShots,
    stats: [
      ('${turns.length}', words.cardShotCount),
      ('${lines.whereType<CarromBoardLine>().length}', words.cardBoards),
      ('${pocketed(CarromColor.white)}', words.cardWhite),
      ('${pocketed(CarromColor.black)}', words.cardBlack),
      (hasQueen ? words.cardCovered : '–', words.cardQueen),
      ('${turns.where(isFoul).length}', words.cardFouls),
    ],
    lines: [
      for (final (at, line) in lines.indexed)
        switch (line) {
          CarromBoardLine() => CardLine(
            lead: '+${line.points}',
            steps: [words.cardWonBoard('${line.number}')],
            note: line.hasQueen ? words.cardWithQueen : null,
            tone: CardTone.good,
          ),
          CarromTurn() => CardLine(
            lead: '${at + 1}',
            steps: [_shot(line, words)],
            note: switch (line.queen) {
              CarromQueen.cover => words.cardQueenCovered,
              CarromQueen.pend => words.cardQueenIn,
              CarromQueen.early || CarromQueen.back => words.cardQueenBack,
              null => null,
            },
            tone: isFoul(line)
                ? CardTone.bad
                : line.pocketed.isEmpty
                ? CardTone.plain
                : CardTone.good,
          ),
        },
    ],
  );
}

String _shot(CarromTurn turn, AppLocalizations words) => switch (turn) {
  CarromTurn(isPass: true) => words.cardOutOfTime,
  CarromTurn(isNoBreak: true) => words.cardBreakMissed,
  CarromTurn(foul: CarromFoul.striker) => words.cardFoulStriker,
  CarromTurn(foul: CarromFoul.back) => words.cardFoulBack,
  CarromTurn(illegal: _?) => words.cardFoulLast,
  CarromTurn(pocketed: []) => words.cardMissed,
  CarromTurn(:final pocketed) => [
    for (final color in CarromColor.values)
      if (pocketed.where((c) => c == color).length case final n when n > 0)
        n > 1 ? '${_colorName(color, words)} ×$n' : _colorName(color, words),
  ].join(', '),
};

String _colorName(CarromColor color, AppLocalizations words) => switch (color) {
  CarromColor.white => words.cardWhite,
  CarromColor.black => words.cardBlack,
  CarromColor.queen => words.cardQueen,
};
