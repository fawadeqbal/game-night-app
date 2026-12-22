import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/feel.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';

/// Ends a game before its last move: give up, or ask for a draw.
Future<void> showSettleSheet(BuildContext context, PlayTable table) =>
    showGameSheet(context, builder: (_) => _SettleSheet(table));

class _SettleSheet extends StatelessWidget {
  const _SettleSheet(this.table);

  final PlayTable table;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final navigator = Navigator.of(context);
    final game = playGames[table.view.room.game]! as SettledGame;
    // On one phone whoever is on turn gives up.
    final other = table.view.snapshot.players
        .where(
          (player) => table.isShared
              ? player.seat != table.view.room.turnSeat
              : !table.isMe(player),
        )
        .firstOrNull;
    final isAsked = table.drawOfferedBy != null;
    final canDraw = !isAsked && game.canOfferDraw(table);
    // The computer never agrees to a draw.
    final hasDraw = table.isShared || !table.isLocal;
    void settle(Settling what) {
      navigator.pop();
      table.onSettle?.call(what);
    }

    return GameSheet(
      title: words.endGame,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x10,
        children: [
          Lead(
            hasDraw
                ? words.endGameNote(other?.name ?? '')
                : words.endGameGiveUp(other?.name ?? ''),
          ),
          GameButton(
            label: words.keepPlaying,
            kind: GameButtonKind.gold,
            onPressed: navigator.pop,
          ),
          if (hasDraw) ...[
            GameButton(
              label: isAsked
                  ? words.drawOffered
                  : table.isShared
                  ? words.agreeDraw
                  : words.offerDraw,
              kind: GameButtonKind.soft,
              onPressed: canDraw ? () => settle(Settling.offerDraw) : null,
            ),
            if (!isAsked && !canDraw) SmallNote(words.drawLater),
          ],
          ConfirmButton(
            label: words.resign,
            confirmLabel: words.tapAgainResign,
            kind: GameButtonKind.danger,
            onConfirmed: () => settle(Settling.resign),
          ),
        ],
      ),
    );
  }
}

/// The other player offers a draw. It lies over the board until it is
/// answered, or until a move says no.
class DrawQuestion extends ConsumerStatefulWidget {
  const DrawQuestion(this.name, {required this.onAnswer, super.key});

  final String name;
  final void Function(Settling answer) onAnswer;

  @override
  ConsumerState<DrawQuestion> createState() => _DrawQuestionState();
}

class _DrawQuestionState extends ConsumerState<DrawQuestion> {
  @override
  void initState() {
    super.initState();
    ref.read(buzzProvider)(BuzzKind.medium);
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    return QuestionBar(
      text: words.drawAsked(widget.name),
      yes: words.drawAccept,
      no: words.drawRefuse,
      onYes: () => widget.onAnswer(Settling.acceptDraw),
      onNo: () => widget.onAnswer(Settling.refuseDraw),
    );
  }
}
