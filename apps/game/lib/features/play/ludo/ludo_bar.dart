import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/player_looks.dart';
import 'package:game_night/features/play/ludo/ludo_game.dart';
import 'package:game_night/features/play/ludo/ludo_layout.dart';
import 'package:game_night/features/play/ludo/ludo_words.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/gn_game_render.dart';

/// How many of your pieces are home, or on a phone that goes round, of the
/// player on turn.
class LudoHome extends StatelessWidget {
  const LudoHome(this.table, {super.key});

  final PlayTable table;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final mine = table.view.snapshot.players.where(table.isMe).firstOrNull;
    final player = mine ?? table.onTurn;
    final seat = LudoGame.stateOf(table).at(player?.seat);
    if (player == null || seat == null) return const SizedBox.shrink();
    return BarFigure(
      figure: words.homeOf(seat.home, seat.pieces.length),
      label: mine == null ? player.name : words.you,
      isLabelFirst: true,
    );
  }
}

/// The die in the middle of the bar, which is the button. With room to spare
/// under the board it rises out of the bar and is bigger.
class LudoDieButton extends ConsumerStatefulWidget {
  const LudoDieButton(this.table, {super.key});

  final PlayTable table;

  @override
  ConsumerState<LudoDieButton> createState() => _LudoDieButtonState();
}

class _LudoDieButtonState extends ConsumerState<LudoDieButton> {
  /// The die lies like this before anyone has rolled.
  static const _atRest = 6;

  int _face = _atRest;

  /// Who threw last, and the move it was. A piece that goes after it leaves
  /// the die where it is.
  int? _throwId;
  String? _threwIt;

  @override
  void initState() {
    super.initState();
    _look();
  }

  @override
  void didUpdateWidget(LudoDieButton old) {
    super.didUpdateWidget(old);
    _look();
  }

  void _look() {
    final last = widget.table.view.last;
    if (last == null) {
      _face = _atRest;
      _throwId = _threwIt = null;
      return;
    }
    final event = LudoEvent.fromMap(last.data);
    _face = event.face;
    if (event is LudoRolled || _throwId == null) {
      _throwId = last.id;
      _threwIt = last.userId;
    }
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final table = widget.table;
    final onTurn = table.onTurn;
    final view = table.view;
    final state = LudoGame.stateOf(table);
    final size = LudoLayout.of(context, hasTeams: state.rules.teams).die;
    final skin = ref.watch(
      playerDiceProvider(
        (view.isThrowing ? null : _threwIt) ?? onTurn?.userId ?? '',
      ),
    );
    final look = LudoLook.ofDice(skin);
    return SizedBox.square(
      dimension: LudoLayout.smallestDie,
      child: OverflowBox(
        alignment: Alignment.bottomCenter,
        minWidth: size,
        maxWidth: size,
        minHeight: size,
        maxHeight: size,
        child: ValueListenableBuilder(
          valueListenable: table.clock,
          builder: (context, clock, child) =>
              TurnClockEdge(clock: clock, radius: size * .28, child: child!),
          child: DieButton(
            label: table.isMyTurn || onTurn == null
                ? words.snkRollDie
                : words.isRolling(onTurn.name),
            value: _face,
            size: size,
            throwId: _throwId,
            isRolling: view.isThrowing,
            isMine: table.isMyTurn,
            skin: skin,
            picture: look == null
                ? null
                : LudoDie(
                    look: look,
                    value: _face,
                    size: size,
                    throwId: _throwId,
                    isRolling: view.isThrowing,
                  ),
            onPressed: table.canPlay && state.die == null ? table.onPlay : null,
          ),
        ),
      ),
    );
  }
}
