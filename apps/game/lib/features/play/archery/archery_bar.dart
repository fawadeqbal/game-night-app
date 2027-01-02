import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/player_avatar.dart';
import 'package:game_night/features/play/archery/archery_game.dart';
import 'package:game_night/features/play/archery/archery_hand.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// Which round it is, and which arrow of it.
class ArcheryRoundChip extends StatelessWidget {
  const ArcheryRoundChip(this.table, {super.key});

  final PlayTable table;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final state = ArcheryGame.stateOf(table);
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: Space.x6,
      children: [
        Flexible(
          child: GameChip(
            text: state.isDeciding
                ? words.arcDecider
                : words.arcRoundOf('${state.round}', '${state.rules.rounds}'),
            isUrgent: state.isDeciding,
          ),
        ),
        if (!state.isDeciding)
          Flexible(
            child: GameChip(
              text: words.arcArrowOf(
                '${state.arrow}',
                '${ArcheryState.arrowsInRound}',
              ),
            ),
          ),
      ],
    );
  }
}

/// This player's points, or on a phone that goes round those of who shoots.
class ArcheryPoints extends StatelessWidget {
  const ArcheryPoints(this.table, {super.key});

  final PlayTable table;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final mine = table.view.snapshot.players.where(table.isMe).firstOrNull;
    final player = mine ?? table.playing;
    if (player == null) return const SizedBox.shrink();
    return BarFigure(
      figure: '${player.score}',
      label: mine == null ? player.name : words.arcYourPoints,
    );
  }
}

/// The middle of the bar: what to do with the bow now, or whose turn it is.
class ArcheryHint extends ConsumerWidget {
  const ArcheryHint(this.table, {super.key});

  final PlayTable table;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final onTurn = table.onTurn;
    if (onTurn == null) return const SizedBox.shrink();
    final grip = ref.watch(archeryHandProvider);
    final isMine = table.isMyTurn;
    final (title, detail) = !isMine
        ? (words.turnOf(onTurn.name), words.katWait)
        : table.view.isLocked
        ? (words.arcFlies, words.arcFliesHint)
        : switch (grip) {
            ArcheryGrip.down => (words.arcPull, words.arcPullHint),
            ArcheryGrip.drawing => (words.arcDraw, words.arcDrawHint),
            ArcheryGrip.full => (words.arcHold, words.arcHoldHint),
          };
    return ValueListenableBuilder(
      valueListenable: table.clock,
      builder: (context, clock, child) => TurnClockEdge(
        clock: clock,
        isTimed: table.isTimed,
        radius: HintPill.radius,
        child: child!,
      ),
      child: HintPill(
        title: title,
        detail: detail,
        isMine: isMine,
        picture: isMine
            ? const TargetFace()
            : PlayerAvatar(
                userId: onTurn.userId,
                name: onTurn.name,
                seat: onTurn.seat,
                size: 34,
              ),
      ),
    );
  }
}
