import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/game_looks.dart';
import 'package:game_night/app/live.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/new_room/new_room.dart';
import 'package:game_night/features/wallet/wallet_action.dart';
import 'package:game_night/l10n/game_names.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:material_ui/material_ui.dart';

/// Which game to start a room for.
class ChooseGameScreen extends ConsumerStatefulWidget {
  const ChooseGameScreen({super.key});

  /// The deck, its dots and the line above.
  static const double leastHeight = 320;

  @override
  ConsumerState<ChooseGameScreen> createState() => _ChooseGameScreenState();
}

class _ChooseGameScreenState extends ConsumerState<ChooseGameScreen> {
  late GameKind _game = ref.read(newRoomProvider).game;

  void _next() {
    ref.read(newRoomProvider.notifier).choose(_game);
    AppNavigation.of(context).open(AppScreen.newRoom.location(_game.id));
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final games = ref.watch(configProvider).gamesFor(PlayMode.room);
    if (games.isNotEmpty && !games.contains(_game)) _game = games.first;
    return GamePage(
      title: words.titleChooseGame,
      onBack: AppNavigation.of(context).back,
      actions: const [WalletAction()],
      leastHeight: ChooseGameScreen.leastHeight,
      dock: games.isEmpty
          ? null
          : ActionDock(
              child: DockButton(
                label: words.next,
                detail: Text(words.chooseGameNext(words.gameName(_game))),
                detailLabel: words.chooseGameNext(words.gameName(_game)),
                onPressed: _next,
              ),
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FeltNote(games.isEmpty ? words.noGamesOpen : words.chooseGameNote),
          if (games.isNotEmpty)
            Expanded(
              child: GameDeck(
                games: games,
                initial: _game,
                onChanged: (game) => setState(() => _game = game),
                onTap: _next,
              ),
            ),
        ],
      ),
    );
  }
}

/// The games side by side, with how busy each one is.
class GameDeck extends ConsumerWidget {
  const GameDeck({
    required this.games,
    required this.initial,
    required this.onChanged,
    required this.onTap,
    super.key,
  });

  final List<GameKind> games;
  final GameKind initial;
  final ValueChanged<GameKind> onChanged;

  /// A tap on the game in the middle.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final busy = {for (final g in games) g: ref.watch(liveNowProvider(g))};
    final popular = _busiest(busy);
    String number(int? n) => n == null ? '–' : formatShort(n);
    return CardDeck(
      key: ValueKey(games.length),
      count: games.length,
      initial: games.indexOf(initial),
      isGames: true,
      onChanged: (i) => onChanged(games[i]),
      onTap: (_) => onTap(),
      cardBuilder: (context, i, {required current}) {
        final game = games[i];
        final now = busy[game];
        return TableCard.game(
          name: words.gameName(game),
          tagline: words.gameTag(game),
          light: game.look.light,
          dark: game.look.dark,
          art: GameScene(game.look),
          numbers: (
            TableNumber(words.onlineCount, Text(number(now?.online))),
            TableNumber(words.titleOpenRooms, Text(number(now?.openRooms))),
          ),
          current: current,
          ribbon: game == popular ? words.popular : null,
        );
      },
    );
  }

  /// The game most people are in, or null when nobody is.
  static GameKind? _busiest(Map<GameKind, LiveNow?> busy) {
    GameKind? best;
    var most = 0;
    for (final MapEntry(key: game, value: now) in busy.entries) {
      if ((now?.online ?? 0) > most) {
        most = now!.online;
        best = game;
      }
    }
    return best;
  }
}
