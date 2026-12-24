import 'package:flutter/widgets.dart';
import 'package:game_night/app/game_looks.dart';
import 'package:game_night/l10n/game_names.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// Which game to play, for every way to play one.
class PickGamePage extends StatefulWidget {
  const PickGamePage({
    required this.title,
    required this.note,
    required this.games,
    required this.initial,
    required this.numbersOf,
    required this.nextOf,
    required this.onNext,
    this.popular,
    this.headers = const [],
    this.actions = const [],
    this.onRefresh,
    super.key,
  });

  final String title;
  final String note;

  /// Empty when none can be played this way now.
  final List<GameKind> games;
  final GameKind initial;

  /// The two facts on a game's card.
  final (TableNumber, TableNumber) Function(GameKind game) numbersOf;

  /// What comes after the button, with the game's name in it.
  final String Function(String game) nextOf;
  final ValueChanged<GameKind> onNext;
  final GameKind? popular;
  final List<Widget> actions;
  final Future<void> Function()? onRefresh;

  /// Above the deck, such as a game to go on with.
  final List<Widget> headers;

  /// The deck, its dots and the line above.
  static const double leastHeight = 320;

  /// A row in a card. It grows with the text, and pushes the deck down.
  static const double _headerHeight = 98;

  @override
  State<PickGamePage> createState() => _PickGamePageState();
}

class _PickGamePageState extends State<PickGamePage> {
  late GameKind _game = widget.initial;

  void _next() => widget.onNext(_game);

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final games = widget.games;
    if (games.isNotEmpty && !games.contains(_game)) _game = games.first;
    final next = widget.nextOf(words.gameName(_game));
    return GamePage(
      title: widget.title,
      onBack: AppNavigation.of(context).back,
      actions: widget.actions,
      onRefresh: widget.onRefresh,
      leastHeight:
          PickGamePage.leastHeight +
          MediaQuery.textScalerOf(context).scale(PickGamePage._headerHeight) *
              widget.headers.length,
      dock: games.isEmpty
          ? null
          : ActionDock(
              child: DockButton(
                label: words.next,
                detail: Text(next),
                detailLabel: next,
                onPressed: _next,
              ),
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ...widget.headers,
          FeltNote(games.isEmpty ? words.noGamesOpen : widget.note),
          if (games.isNotEmpty)
            Expanded(
              child: CardDeck(
                key: ValueKey(games.length),
                count: games.length,
                initial: games.indexOf(_game),
                isGames: true,
                onChanged: (at) => setState(() => _game = games[at]),
                onTap: (_) => _next(),
                cardBuilder: (context, at, {required current}) =>
                    TableCard.game(
                      name: words.gameName(games[at]),
                      tagline: words.gameTag(games[at]),
                      light: games[at].look.light,
                      dark: games[at].look.dark,
                      scene: TableScene.ofGame(games[at].look),
                      numbers: widget.numbersOf(games[at]),
                      current: current,
                      ribbon: games[at] == widget.popular
                          ? words.popular
                          : null,
                    ),
              ),
            ),
        ],
      ),
    );
  }
}
