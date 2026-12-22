import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/player_avatar.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/features/play/play_session.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/l10n/rules_words.dart';
import 'package:gn_design_system/gn_design_system.dart';

/// How everyone stands. It follows the game while it is open.
Future<void> showScoresSheet(BuildContext context, String code) =>
    showGameSheet(context, builder: (_) => _ScoresSheet(code));

class _ScoresSheet extends ConsumerWidget {
  const _ScoresSheet(this.code);

  final String code;

  /// The list doesn't need the time.
  static final _noClock = ValueNotifier<TurnClock?>(null);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final view = ref.watch(playProvider(code));
    final userId = ref.watch(accountProvider.select((account) => account?.id));
    final game = playGames[view?.room.game];
    if (view == null || userId == null || game == null) {
      return const SizedBox.shrink();
    }
    final table = PlayTable(
      view: view,
      userId: userId,
      clock: _noClock,
      onPlay: ([_]) {},
    );
    final best = view.snapshot.players.fold(
      1,
      (best, player) => player.score > best ? player.score : best,
    );
    return GameSheet(
      title: words.scores,
      onClose: () => Navigator.of(context).pop(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x10,
        children: [
          Lead(words.rulesLine(view.room.rules)),
          for (final (:player, :detail, :parts) in game.scores(table, words))
            ScoreCard(
              avatar: PlayerAvatar(
                userId: player.userId,
                name: player.name,
                seat: player.seat,
              ),
              name: table.isMe(player)
                  ? words.nameYou(player.name)
                  : player.name,
              score: player.score,
              detail: detail,
              share: player.score / best,
              parts: parts,
              isOnTurn: view.isTurnOf(player.userId),
            ),
        ],
      ),
    );
  }
}
