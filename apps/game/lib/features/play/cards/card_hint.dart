import 'package:flutter/widgets.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';

/// The middle of the bar in a card game: whose turn it is, and what there is
/// to do. [title] and [detail] are for the player on turn.
class CardHint extends StatelessWidget {
  const CardHint(
    this.table, {
    required this.title,
    required this.detail,
    this.waiting,
    super.key,
  });

  final PlayTable table;
  final String title;
  final String detail;

  /// What the others read while they wait.
  final String? waiting;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final onTurn = table.onTurn;
    if (onTurn == null) return const SizedBox.shrink();
    final isMine = table.isMyTurn;
    return ValueListenableBuilder(
      valueListenable: table.clock,
      builder: (context, clock, child) => TurnClockEdge(
        clock: clock,
        isTimed: table.isTimed,
        radius: HintPill.radius,
        child: child!,
      ),
      child: HintPill(
        title: isMine
            ? table.isShared
                  ? onTurn.name
                  : title
            : words.turnOf(onTurn.name),
        detail: isMine ? detail : waiting ?? words.katWait,
        isMine: isMine,
      ),
    );
  }
}
