import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/features/play/tic_tac_toe/tic_tac_toe_words.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// The cells [player] marked, in order.
PlayerCard ticTacToeCard(GameRecordPlayer player, AppLocalizations words) {
  final turns = [
    for (final turn in player.results)
      TicTacToeTurn.fromMap((turn! as Map).cast()),
  ];
  return (
    title: words.cardMoves,
    stats: [('${turns.length}', words.cardMoveCount)],
    lines: [
      for (final (at, TicTacToeTurn(:cell, :isAuto)) in turns.indexed)
        CardLine(
          lead: '${at + 1}',
          steps: [words.cellName(cell)],
          note: isAuto ? words.cardByClock : null,
        ),
    ],
  );
}
