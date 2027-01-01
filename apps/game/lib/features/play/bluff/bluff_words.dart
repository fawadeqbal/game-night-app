import 'package:game_night/features/play/cards/card_side.dart';
import 'package:game_night/features/play/cards/card_table.dart';
import 'package:game_night/features/play/cards/card_words.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/gn_game_render.dart';

/// What is said at a table of Bluff.
extension BluffWords on AppLocalizations {
  /// How it stands. What was said last stays there until someone answers it.
  CardStory bluffStory(PlayTable table, BluffState state) {
    const plain = StatusTone.plain;
    final view = table.view;
    final onTurn = state.turn;
    if (view.isPlaying && !view.hasStarted) {
      return (text: waitingForBoards, tone: plain);
    }
    if (onTurn == null) return (text: null, tone: plain);
    final by = state.by;
    if (by != null) {
      final name = CardSide.nameOf(table, by);
      final claim = '*${claimOf(state.last, state.rank!)}*';
      return state.isLastChance
          ? (
              text: name == null ? blfLastYou(claim) : blfLast(name, claim),
              tone: name == null ? StatusTone.good : StatusTone.warning,
            )
          : (
              text: name == null ? blfSaidYou(claim) : blfSaid(name, claim),
              tone: plain,
            );
    }
    if (crdLate(table) case final late?) return late;
    return table.isMyTurn
        ? (text: blfStart, tone: StatusTone.mine)
        : (text: blfStarts(CardSide.nameOf(table, onTurn) ?? you), tone: plain);
  }

  /// What just happened.
  CardStory bluffNews(PlayTable table, BluffEvent event, int seat) {
    final name = CardSide.nameOf(table, seat);
    switch (event) {
      case BluffPlayed(:final count, :final rank):
        final claim = '*${claimOf(count, rank)}*';
        return (
          text: name == null ? blfSaidYou(claim) : blfSaid(name, claim),
          tone: StatusTone.plain,
        );
      case BluffPassed(:final isCleared, :final winner):
        if (winner != null) {
          return (text: _wins(table, winner), tone: StatusTone.good);
        }
        return (
          text: isCleared
              ? blfCleared
              : name == null
              ? blfPassedYou
              : blfPassed(name),
          tone: StatusTone.plain,
        );
      case BluffCalled(:final isLie, :final to, :final pile, :final winner):
        if (winner != null) {
          return (text: _wins(table, winner), tone: StatusTone.good);
        }
        final taker = CardSide.nameOf(table, to);
        return (
          text: [
            if (isLie) blfLie else blfTrue,
            if (taker == null) blfTakesYou(pile) else blfTakes(pile, taker),
          ].join(' '),
          tone: taker == null ? StatusTone.bad : StatusTone.plain,
        );
    }
  }

  String _wins(PlayTable table, int seat) {
    final name = CardSide.nameOf(table, seat);
    return name == null ? snkPopWin : resultWins(name);
  }

  /// What jumps out of the table, the moment it is known.
  PopText? bluffPop(
    PlayTable table,
    BluffEvent event,
    int seat, {
    required bool isEnd,
  }) {
    if (event.winner case final winner? when isEnd) {
      return PopText(_wins(table, winner), PopKind.big, detail: blfNoCards);
    }
    return switch (event) {
      BluffCalled(:final isLie) when !isEnd => PopText(
        isLie ? blfLie : blfTrue,
        isLie ? PopKind.stamp : PopKind.lift,
      ),
      _ => null,
    };
  }
}

/// Of the cards that were chosen, what there is most of.
int? commonRank(Iterable<PlayingCard> cards) {
  final counts = <int, int>{};
  for (final card in cards) {
    counts[card.rank] = (counts[card.rank] ?? 0) + 1;
  }
  final order = counts.entries.toList()
    ..sort((a, b) => b.value != a.value ? b.value - a.value : b.key - a.key);
  return order.firstOrNull?.key;
}

/// Every rank to say, the ace first.
final bluffRanks = [
  for (var rank = PlayingCard.ace; rank >= PlayingCard.lowest; rank--) rank,
];

String rankPrint(int rank) => CardLook.printOf(rank);
