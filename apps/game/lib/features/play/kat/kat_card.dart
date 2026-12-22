import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// How [player] moved, with the points as players write them down.
PlayerCard katCard(
  GameRecord record,
  GameRecordPlayer player,
  AppLocalizations words,
) {
  final seat = KatSeat(
    seat: player.seat,
    turns: [
      for (final turn in player.results) KatTurn.fromMap((turn! as Map).cast()),
    ],
  );
  final board = KatRulebook(record.rules as KatRules).board;
  return (
    title: words.cardMoves,
    stats: [
      ('${seat.turns.length}', words.cardMoveCount),
      ('${seat.mills}', words.cardKats),
      ('${seat.taken}', words.cardTaken),
    ],
    lines: [
      for (final (at, KatTurn(:move, :isAuto)) in seat.turns.indexed)
        CardLine(
          lead: '${at + 1}',
          steps: [
            if (move.from case final from?) board.nameOf(from),
            board.nameOf(move.to),
          ],
          note: [
            if (move.takes.isNotEmpty)
              words.cardTook(move.takes.map<String>(board.nameOf).join(', ')),
            if (isAuto) words.cardByClock,
          ].join(' · ').orNull,
          tone: move.takes.isEmpty ? CardTone.plain : CardTone.good,
        ),
    ],
  );
}

extension on String {
  String? get orNull => isEmpty ? null : this;
}
