import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/live.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/games/pick_game_page.dart';
import 'package:game_night/features/new_room/new_room.dart';
import 'package:game_night/features/wallet/wallet_action.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// Which game to start a room for, with how busy each one is.
class ChooseGameScreen extends ConsumerWidget {
  const ChooseGameScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final games = ref.watch(configProvider).gamesFor(PlayMode.room);
    final busy = {for (final g in games) g: ref.watch(liveNowProvider(g))};
    String number(int? n) => n == null ? '–' : formatShort(n);
    return PickGamePage(
      title: words.titleChooseGame,
      note: words.chooseGameNote,
      games: games,
      initial: ref.read(newRoomProvider).game,
      popular: _busiest(busy),
      actions: const [WalletAction()],
      numbersOf: (game) => (
        TableNumber(words.onlineCount, Text(number(busy[game]?.online))),
        TableNumber(words.titleOpenRooms, Text(number(busy[game]?.openRooms))),
      ),
      nextOf: words.chooseGameNext,
      onNext: (game) {
        ref.read(newRoomProvider.notifier).choose(game);
        AppNavigation.of(context).open(AppScreen.newRoom.location(game.id));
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
