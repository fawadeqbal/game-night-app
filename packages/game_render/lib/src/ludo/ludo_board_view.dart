import 'package:flutter/widgets.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/src/ludo/ludo_film.dart';
import 'package:gn_game_render/src/ludo/ludo_painters.dart';
import 'package:gn_game_render/src/ludo/ludo_plan.dart';

/// A move that is crossing the board now, and how far it is.
typedef LudoShowing = ({LudoFilm film, Animation<double> time});

/// The Ludo board with everyone's pieces, and a player's taps on it.
///
/// The board is a picture, and only the pieces are drawn again while one
/// moves. When nothing moves, nothing is drawn at all.
class LudoBoardView extends StatelessWidget {
  const LudoBoardView({
    required this.look,
    required this.state,
    required this.labelOf,
    this.showing,
    this.isMyTurn = false,
    this.onTap,
    super.key,
  });

  /// Its width by its height.
  static const double aspect = 1;

  /// A finger this near to a piece, in squares, means that piece.
  static const _reach = 1.35;

  static const _beat = Duration(milliseconds: 1300);

  /// How round the frame in the picture is.
  static const _corner = 5.0;

  final LudoLook look;

  /// While a move is shown, the game before it.
  final LudoState state;
  final LudoShowing? showing;
  final bool isMyTurn;

  /// Chooses a piece of [LudoState.mover]. Null when taps do nothing.
  final ValueChanged<int>? onTap;

  /// A piece that can go, as a screen reader says it.
  final String Function(int piece) labelOf;

  LudoMarks _marksOf(Map<LudoPieceId, LudoSpot> spots) {
    final mover = state.mover;
    if (showing != null || mover == null) return const LudoMarks();
    if (onTap == null) return LudoMarks(lit: state.at(state.turn)?.corner);
    final ways = <LudoSpot>[];
    final targets = <LudoPieceId>{};
    for (final piece in state.choices) {
      final event = LudoEvent.fromMap(
        const LudoEngine().play(state, LudoPick(piece)).event,
      );
      if (event case LudoMoved(:final captures, :final from, :final to)
          when captures.isNotEmpty) {
        for (var step = from + 1; step < to; step++) {
          ways.add(LudoPlan.squareAt(mover.corner, step));
        }
        for (final (:seat, :piece, step: _) in captures) {
          targets.add((seat: seat, piece: piece));
        }
      }
    }
    return LudoMarks(
      lit: mover.corner,
      ways: ways,
      targets: targets,
      chosen: {
        for (final piece in state.choices) (seat: mover.seat, piece: piece),
      },
    );
  }

  /// Where the finger goes for each piece that can.
  Map<int, Offset> _touch(Map<LudoPieceId, LudoSpot> spots, double unit) => {
    for (final piece in state.choices)
      piece:
          LudoPlan.of(spots[(seat: state.mover!.seat, piece: piece)]!) * unit,
  };

  void _onTapUp(TapUpDetails details, Map<int, Offset> touch, double unit) {
    int? nearest;
    var least = _reach * unit;
    for (final MapEntry(key: piece, value: at) in touch.entries) {
      final away = (at - details.localPosition).distance;
      if (away <= least) (nearest, least) = (piece, away);
    }
    if (nearest != null) onTap?.call(nearest);
  }

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: aspect,
    child: LayoutBuilder(
      builder: (context, box) {
        final unit = box.maxWidth / (2 * LudoPlan.half);
        final spots = LudoPlan.spotsOf(state.seats);
        final marks = _marksOf(spots);
        final canTap = onTap != null && showing == null;
        final touch = canTap ? _touch(spots, unit) : const <int, Offset>{};
        final corners = {for (final one in state.seats) one.seat: one.corner};
        Widget pieces(Animation<double> beat) => CustomPaint(
          size: Size.infinite,
          painter: LudoPiecesPainter(
            look: look,
            corners: corners,
            marks: marks,
            beat: beat,
            time: showing?.time,
            spotsNow: switch (showing) {
              null => () => spots,
              (:final film, :final time) => () => film.spotsAt(
                state,
                film.total * time.value,
              ),
            },
          ),
        );
        return GestureDetector(
          excludeFromSemantics: true,
          behavior: HitTestBehavior.opaque,
          onTapUp: canTap ? (up) => _onTapUp(up, touch, unit) : null,
          child: Stack(
            fit: StackFit.expand,
            clipBehavior: Clip.none,
            children: [
              RepaintBoundary(
                child: CustomPaint(painter: LudoBoardPainter(look)),
              ),
              IgnorePointer(
                child: CustomPaint(
                  painter: OutsideShadows(
                    radius: _corner,
                    shadows: TurnTint.edgeOf(context, isMine: isMyTurn),
                  ),
                ),
              ),
              if (canTap)
                Looping(period: _beat, builder: (context, turn) => pieces(turn))
              else
                RepaintBoundary(child: pieces(kAlwaysDismissedAnimation)),
              for (final MapEntry(key: piece, value: at) in touch.entries)
                Positioned.fromRect(
                  rect: Rect.fromCircle(center: at, radius: _reach * unit),
                  child: Semantics(
                    button: true,
                    label: labelOf(piece),
                    onTap: () => onTap!(piece),
                  ),
                ),
            ],
          ),
        );
      },
    ),
  );
}
