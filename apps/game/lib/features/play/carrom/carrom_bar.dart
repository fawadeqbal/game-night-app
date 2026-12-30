import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/player_avatar.dart';
import 'package:game_night/features/play/carrom/carrom_aim.dart';
import 'package:game_night/features/play/carrom/carrom_game.dart';
import 'package:game_night/features/play/carrom/carrom_words.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/gn_game_render.dart';

/// Where the queen is, and which board this is when there are more.
class CarromQueenChip extends StatelessWidget {
  const CarromQueenChip(this.table, {super.key});

  final PlayTable table;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final game = CarromGameScreen.stateOf(table).game;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: Space.x6,
      children: [
        Flexible(
          child: GameChip(
            text: words.queenOf(game, table),
            picture: const CarromDisc(CarromColor.queen),
            isUrgent: game.queenWith != CarromGame.none,
          ),
        ),
        if (game.target > 0)
          GameChip(text: words.crmBoardNumber('${game.number}')),
      ],
    );
  }
}

/// What the player's side has left, or its points in a longer game. On a phone
/// that goes round it is about whoever shoots.
class CarromLeft extends StatelessWidget {
  const CarromLeft(this.table, {super.key});

  final PlayTable table;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final CarromState(:game, :turn) = CarromGameScreen.stateOf(table);
    final mine = table.view.snapshot.players.where(table.isMe).firstOrNull;
    final team = game.teamOf(mine?.seat ?? turn ?? 0);
    final color = game.colorOf(team);
    return game.target > 0
        ? BarFigure(
            figure: '${game.pointsOf(team)}',
            label: words.crmOfPoints(game.target),
          )
        : BarFigure(
            figure: '${game.leftOf(color)}',
            label: words.crmColorLeft(words.colorOf(color)),
          );
  }
}

/// The rail for the striker, or whose turn it is.
class CarromCenter extends ConsumerWidget {
  const CarromCenter(this.table, {super.key});

  final PlayTable table;

  static const double _widest = 220;
  static const double _hintBelow = 10;

  /// The same with a clock round the rail, which stays off the hint.
  static const double _hintBelowClock = 17;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final onTurn = table.onTurn;
    if (onTurn == null) return const SizedBox.shrink();
    final width = MediaQuery.sizeOf(context).width;
    final state = CarromGameScreen.stateOf(table);
    if (!table.isMyTurn) {
      final mine = table.view.snapshot.players.where(table.isMe).firstOrNull;
      final isPartner =
          mine != null &&
          state.game.teamOf(mine.seat) == state.game.teamOf(onTurn.seat);
      return ConstrainedBox(
        constraints: BoxConstraints(maxWidth: width * .5),
        child: PlayerPill(
          isPartner
              ? words.crmPartnerTurn(onTurn.name)
              : words.turnOf(onTurn.name),
          avatar: PlayerAvatar(
            userId: onTurn.userId,
            name: onTurn.name,
            seat: onTurn.seat,
            size: PlayerPill.avatarSize,
          ),
        ),
      );
    }
    ref.watch(carromAimProvider);
    final aims = ref.read(carromAimProvider.notifier);
    return SizedBox(
      width: (width * .52).clamp(0, _widest),
      // The rail can be touched a little below what is drawn of it, where the
      // hint begins.
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          IgnorePointer(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                words.crmRailHint,
                maxLines: 1,
                textScaler: TextScaler.noScaling,
                style: GameType.body(
                  FontSizes.caption,
                  weight: GameFonts.extraBold,
                  height: 1.2,
                ).copyWith(color: GameColors.onFelt.withValues(alpha: .7)),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.only(
              bottom: table.isTimed ? _hintBelowClock : _hintBelow,
            ),
            child: ValueListenableBuilder(
              valueListenable: table.clock,
              builder: (context, clock, child) => TurnClockEdge(
                clock: clock,
                isTimed: table.isTimed,
                // As round as the knob.
                radius: carromTouch,
                child: child!,
              ),
              child: IgnorePointer(
                ignoring: !table.canPlay,
                child: CarromRail(
                  share: aims.on(table, state).share,
                  label: words.crmRail,
                  onSlide: (share) => aims.slide(table, state, share),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
