import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/src/base/board_grain.dart';
import 'package:gn_game_render/src/carrom/carrom_board_painter.dart';
import 'package:gn_game_render/src/carrom/carrom_discs.dart';
import 'package:gn_game_render/src/carrom/carrom_film.dart';
import 'package:gn_game_render/src/carrom/carrom_sight.dart';

/// A turn that is being shown, and how far it is.
typedef CarromShowing = ({CarromFilm film, Animation<double> time});

/// The carrom board with its pieces and the striker, turned so that [side] is
/// at the bottom, and a player's finger on it.
///
/// The board is a picture. Only what lies on it is drawn again, and only when
/// something moves.
class CarromBoardView extends StatefulWidget {
  const CarromBoardView({
    required this.side,
    required this.shooter,
    required this.team,
    required this.pieces,
    required this.pose,
    required this.label,
    this.isMyTurn = false,
    this.aimReach,
    this.showing,
    this.onTouch,
    super.key,
  });

  /// Who looks at it, and who shoots: the side each sits on.
  final int side;
  final int shooter;

  /// Which of the two sides shoots, 0 or 1.
  final int team;

  /// While nothing is shown.
  final List<CarromPiece> pieces;

  /// The striker and its line, while nothing is shown.
  final CarromPose? pose;

  /// How far ahead of the striker its line is drawn. Null draws it to the
  /// first thing it meets, and where both go from there.
  final double? aimReach;
  final CarromShowing? showing;
  final bool isMyTurn;

  /// A finger on the board, as the player at the bottom sees the board. Null
  /// when touching does nothing.
  final CarromTouch? onTouch;

  /// What a screen reader says it is.
  final String label;

  @override
  State<CarromBoardView> createState() => _CarromBoardViewState();
}

/// Where a finger is on the board. [isStart] when it has just come down.
typedef CarromTouch = void Function(
  double x,
  double y, {
  required bool isStart,
});

class _CarromBoardViewState extends State<CarromBoardView> {
  int? _finger;

  @override
  void initState() {
    super.initState();
    if (BoardGrain.carrom.image == null) unawaited(_loadGrain());
  }

  Future<void> _loadGrain() async {
    await BoardGrain.carrom.load();
    if (mounted) setState(() {});
  }

  void _touch(PointerEvent event, double size, {required bool isStart}) {
    final scale = carromUnits / size;
    widget.onTouch?.call(
      event.localPosition.dx * scale - carromFrame,
      event.localPosition.dy * scale - carromFrame,
      isStart: isStart,
    );
  }

  @override
  Widget build(BuildContext context) {
    final look = GameColors.of(context).board.table;
    final edge = TurnTint.edgeOf(context, isMine: widget.isMyTurn);
    final radius = (MediaQuery.sizeOf(context).shortestSide * .03).clamp(
      14.0,
      22.0,
    );
    return Semantics(
      image: true,
      label: widget.label,
      child: LayoutBuilder(
        builder: (context, box) => Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: (event) {
            if (_finger != null || widget.onTouch == null) return;
            _finger = event.pointer;
            _touch(event, box.maxWidth, isStart: true);
          },
          onPointerMove: (event) => event.pointer == _finger
              ? _touch(event, box.maxWidth, isStart: false)
              : null,
          onPointerUp: _lift,
          onPointerCancel: _lift,
          child: CustomPaint(
            painter: OutsideShadows(
              radius: radius,
              shadows: [
                cssShadow(0, 26, 44, CarromColors.boardDrop),
                cssShadow(0, 8, 14, CarromColors.boardNear),
                if (edge.isEmpty) cssShadow(0, 2, 0, CarromColors.boardFoot),
                ...edge,
              ],
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                ListenableBuilder(
                  listenable: Listenable.merge([look?.carromArt]),
                  builder: (context, _) => BakedPaint(
                    CarromBoardPainter(
                      BoardGrain.carrom.image,
                      picture: look?.carromArt.image,
                    ),
                  ),
                ),
                RepaintBoundary(
                  child: CustomPaint(
                    painter: _PlayPainter(
                      widget,
                      look?.strikerArt,
                      band: TurnTint.of(context),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _lift(PointerEvent event) {
    if (event.pointer == _finger) _finger = null;
  }
}

/// Everything that moves: pieces, striker and the line of the shot.
class _PlayPainter extends CustomPainter {
  _PlayPainter(this.view, this.striker, {TurnColor? band})
    : band = switch (band) {
        TurnColor.white => CarromColors.white.edge,
        final turn? => turn.color,
        null => CarromColors.teams[view.team],
      },
      super(repaint: Listenable.merge([view.showing?.time, striker]));

  /// On the striker, for the pieces of who shoots.
  final Color band;

  final CarromBoardView view;

  /// The picture of a premium board's striker.
  final LookArt? striker;

  Offset _seen(double x, double y) {
    final (across, down) = CarromBoard.seenFrom(x, y, view.side);
    return Offset(across, down);
  }

  CarromFrame get _frame {
    if (view.showing case (:final film, :final time)) {
      return film.at(film.total * time.value);
    }
    final pose = view.pose;
    return (
      pieces: {
        for (final (:id, :x, :y) in view.pieces) id: (x: x, y: y, part: 1),
      },
      striker: pose == null ? null : (x: pose.x, y: pose.y, part: 1),
      pose: pose,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..scale(size.width / carromUnits)
      ..translate(carromFrame, carromFrame);
    final (:pieces, :striker, :pose) = _frame;
    for (final MapEntry(key: id, value: spot) in pieces.entries) {
      paintCarromPiece(
        canvas,
        CarromColor.of(id),
        at: _seen(spot.x, spot.y),
        part: spot.part,
      );
    }
    if (striker != null) {
      paintCarromStriker(
        canvas,
        at: _seen(striker.x, striker.y),
        band: band,
        part: striker.part,
        picture: this.striker?.image,
      );
    }
    if (pose == null) return;
    final lying = [
      for (final MapEntry(:key, :value) in pieces.entries)
        (id: key, x: value.x, y: value.y),
    ];
    if (CarromBoard.isTaken(lying, pose.x, pose.y)) {
      canvas.drawCircle(
        _seen(pose.x, pose.y),
        CarromBoard.strikerRadius + 5,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6
          ..color = CarromColors.blocked,
      );
    }
    if (pose.dx == 0 && pose.dy == 0) return;
    const middle = CarromBoard.middle;
    canvas
      ..translate(middle, middle)
      ..rotate(-view.side * math.pi / 2)
      ..translate(-middle, -middle);
    CarromSight.of(pose, lying).paint(canvas, reach: view.aimReach);
  }

  @override
  bool shouldRepaint(_PlayPainter old) =>
      old.striker != striker ||
      old.band != band ||
      old.view.pose != view.pose ||
      old.view.aimReach != view.aimReach ||
      old.view.pieces != view.pieces ||
      old.view.showing != view.showing ||
      old.view.side != view.side ||
      old.view.shooter != view.shooter ||
      old.view.team != view.team;
}
