import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/features/leaderboard/board_words.dart';
import 'package:game_night/features/leaderboard/leaderboard_copies.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// What a table is ranked by. [rolls] is for Double six: only games in which
/// everyone had that many.
typedef BoardSort = ({LeaderboardOrder order, int? rolls});

const BoardSort plainSort = (order: LeaderboardOrder.wins, rolls: null);

/// Returns what was chosen, or null when the sheet was closed.
Future<BoardSort?> showSortSheet(
  BuildContext context,
  BoardSort sort, {
  required GameKind game,
}) => showGameSheet(context, builder: (_) => _SortSheet(sort, game));

class _SortSheet extends ConsumerStatefulWidget {
  const _SortSheet(this.sort, this.game);

  final BoardSort sort;
  final GameKind game;

  @override
  ConsumerState<_SortSheet> createState() => _SortSheetState();
}

class _SortSheetState extends ConsumerState<_SortSheet> {
  /// Stands for any number of rolls.
  static const _any = 0;

  late BoardSort _sort = widget.sort;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final navigator = Navigator.of(context);
    final counts = widget.game == GameKind.doubleSix
        ? (ref.watch(rollCountsProvider).value ?? const <int, int>{})
        : const <int, int>{};
    final hasRolls = counts.length > 1 || _sort.rolls != null;
    return GameSheet(
      title: words.boardSort,
      onClose: navigator.pop,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x14,
        children: [
          ChoiceField(
            label: words.boardRankBy,
            options: {
              for (final order in LeaderboardOrder.forGame(widget.game))
                order: words.boardOrder(order),
            },
            value: _sort.order,
            onChanged: (order) =>
                setState(() => _sort = (order: order, rolls: _sort.rolls)),
          ),
          if (hasRolls)
            ChoiceField(
              label: words.boardRolls,
              note: words.boardRollsNote,
              options: {
                _any: words.allFilter,
                for (final rolls in {
                  ...counts.keys,
                  ?_sort.rolls,
                }.toList()..sort())
                  rolls: '$rolls',
              },
              value: _sort.rolls ?? _any,
              // Points are what the same number of rolls makes comparable.
              onChanged: (rolls) => setState(
                () => _sort = rolls == _any
                    ? (order: _sort.order, rolls: null)
                    : (order: LeaderboardOrder.points, rolls: rolls),
              ),
            ),
          GameButton(
            label: words.boardShow,
            kind: GameButtonKind.gold,
            onPressed: () => navigator.pop(_sort),
          ),
          if (_sort != plainSort)
            LinkButton(
              words.boardReset,
              onPressed: () => navigator.pop(plainSort),
            ),
        ],
      ),
    );
  }
}
