import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/player_avatar.dart';
import 'package:game_night/features/play/ludo/ludo_game.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/features/play/play_seats.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';

/// The players beside the two corners at the top or at the foot of the board.
class LudoCorners extends ConsumerWidget {
  const LudoCorners(this.table, {required this.isTop, super.key});

  final PlayTable table;
  final bool isTop;

  /// Left and right, clockwise from the bottom left.
  static const _top = (1, 2);
  static const _foot = (0, 3);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (left, right) = isTop ? _top : _foot;
    return SizedBox(
      height: CornerSeat.heightIn(context),
      child: Row(
        textDirection: TextDirection.ltr,
        spacing: Space.x10,
        children: [
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: _seat(context, ref, left),
            ),
          ),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: _seat(context, ref, right, isRight: true),
            ),
          ),
        ],
      ),
    );
  }

  Widget? _seat(
    BuildContext context,
    WidgetRef ref,
    int corner, {
    bool isRight = false,
  }) {
    final words = AppLocalizations.of(context);
    final state = LudoGame.stateOf(table);
    final players = table.view.snapshot.players;
    final seat = state.seats.where((one) => one.corner == corner).firstOrNull;
    final player = players.where((one) => one.seat == seat?.seat).firstOrNull;
    if (seat == null || player == null) return null;
    final mine = state.at(players.where(table.isMe).firstOrNull?.seat);
    final isPartner =
        mine != null && mine.seat != seat.seat && state.areTogether(mine, seat);
    return CornerSeat(
      seatInfoOf(
        ref,
        table,
        player,
        words,
        gap: const LudoGame().backdropColor(GameColors.of(context)),
        color: PlayerAvatar.seatColor(corner),
        hasMarker: false,
      ),
      home: seat.home,
      pieces: seat.pieces.length,
      color: LudoColors.corners[corner],
      tag: isPartner ? words.ludoPartner : null,
      isRight: isRight,
    );
  }
}
