import 'package:flutter/widgets.dart';
import 'package:game_night/app/player_avatar.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// How many rolls the player on turn has used.
class DoubleSixRolls extends StatelessWidget {
  const DoubleSixRolls(this.state, {super.key});

  final DoubleSixState state;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final player = state.at(state.turn);
    if (player == null) return const SizedBox.shrink();
    final results = [
      for (final result in player.results)
        if (result.superOver == 0) result,
    ];
    final total = state.rules.results;
    final isExtra = state.superOver > 0;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: Space.x6,
      children: [
        Padding(
          // For the glow of the first dot.
          padding: const EdgeInsets.all(2),
          child: RollDots(
            isExtra
                ? const [RollDot.now]
                : [
                    for (var at = 0; at < total; at++)
                      if (at < results.length)
                        results[at].isCancelled
                            ? RollDot.cancelled
                            : RollDot.done
                      else
                        at == results.length ? RollDot.now : RollDot.left,
                  ],
          ),
        ),
        Text(
          isExtra
              ? words.superOver
              : words.rollOf(
                  '${(results.length + 1).clamp(1, total)}',
                  '$total',
                ),
          maxLines: 2,
          style: GameType.body(
            FontSizes.small,
            weight: GameFonts.extraBold,
            height: 1.2,
          ).copyWith(color: GameColors.onFelt),
        ),
      ],
    );
  }
}

/// The Roll button with the time running round it, or who is rolling.
class DoubleSixControl extends StatelessWidget {
  const DoubleSixControl(this.table, {super.key});

  final PlayTable table;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final onTurn = table.onTurn;
    if (onTurn == null) return const SizedBox.shrink();
    if (!table.isMyTurn) {
      return ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * .44,
        ),
        child: PlayerPill(
          words.isRolling(onTurn.name),
          avatar: PlayerAvatar(
            userId: onTurn.userId,
            name: onTurn.name,
            seat: onTurn.seat,
            size: PlayerPill.avatarSize,
          ),
        ),
      );
    }
    return Stack(
      clipBehavior: Clip.none,
      children: [
        ValueListenableBuilder(
          valueListenable: table.clock,
          builder: (context, clock, child) =>
              TurnClockEdge(clock: clock, child: child!),
          child: RollButton(
            label: words.roll,
            onPressed: table.canPlay ? table.onPlay : null,
          ),
        ),
        if (table.reroll case final reroll? when table.canPlay)
          PositionedDirectional(
            end: -Space.x22,
            top: -Space.x18,
            child: RerollButton(
              label: reroll.isTicket
                  ? words.rerollForTicket('${reroll.amount}')
                  : words.rerollForGems('${reroll.amount}'),
              confirmLabel: words.rerollConfirm,
              price: reroll.amount,
              isTicket: reroll.isTicket,
              onConfirmed: () => table.onReroll?.call(),
            ),
          ),
      ],
    );
  }
}
