import 'package:flutter/widgets.dart';
import 'package:game_night/features/play/bluff/bluff_game.dart';
import 'package:game_night/features/play/cards/card_hint.dart';
import 'package:game_night/features/play/cards/card_side.dart';
import 'package:game_night/features/play/cards/card_words.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_render/gn_game_render.dart';

/// What the round is about, and how many cards lie in the middle.
class BluffRound extends StatelessWidget {
  const BluffRound(this.table, {super.key});

  final PlayTable table;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final state = BluffGame.stateOf(table);
    return TallyPill([
      (
        words.blfRound,
        switch (state.rank) {
          null => '–',
          final rank => CardLook.printOf(rank),
        },
      ),
      (words.blfPile, '${state.pile}'),
    ]);
  }
}

/// How many cards they still have to get rid of.
class BluffMine extends StatelessWidget {
  const BluffMine(this.table, {super.key});

  final PlayTable table;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final state = BluffGame.stateOf(table);
    final side = CardSide.of(table, [
      for (final seat in state.seats) seat.seat,
    ]);
    return BarFigure(
      figure: '${state.at(side.mine ?? side.seats.first)?.cards ?? 0}',
      label: words.blfYourCards,
    );
  }
}

class BluffHint extends StatelessWidget {
  const BluffHint(this.table, {super.key});

  final PlayTable table;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final state = BluffGame.stateOf(table);
    return CardHint(
      table,
      title: words.yourTurn,
      detail: switch (state.rank) {
        null => words.blfHintStart,
        _ when state.isLastChance => words.blfHintLast,
        final rank => words.blfHintRound(words.rankName(rank)),
      },
      waiting: state.by == null ? null : words.blfHintCall,
    );
  }
}
