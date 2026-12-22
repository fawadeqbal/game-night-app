import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_render/src/base/baked_paint.dart';
import 'package:gn_game_render/src/base/board_grain.dart';
import 'package:gn_game_render/src/snakes/art_painter.dart';
import 'package:gn_game_render/src/snakes/board_geometry.dart';
import 'package:gn_game_render/src/snakes/pawn_stand.dart';
import 'package:gn_game_render/src/snakes/snakes_frame.dart';
import 'package:gn_game_render/src/snakes/snakes_walk.dart';
import 'package:gn_game_render/src/snakes/tiles_painter.dart';

/// A move on its way across the board: whose pawn walks, how, and how long it
/// has been going.
typedef PawnWalk = ({int seat, SnakesWalk walk, Animation<double> time});

/// The snakes and ladders board with everyone's pawn on it.
///
/// Only the pawns are drawn while they move; the board itself is a picture.
/// When nothing moves, nothing is drawn at all.
class SnakesBoardView extends StatefulWidget {
  const SnakesBoardView({
    required this.level,
    required this.pawns,
    required this.start,
    this.isMyTurn = false,
    this.walk,
    super.key,
  });

  final SnakesLevel level;
  final List<SnakesPawn> pawns;

  /// What square 1 says.
  final String start;
  final bool isMyTurn;

  /// Null while every pawn stands still.
  final PawnWalk? walk;

  @override
  State<SnakesBoardView> createState() => _SnakesBoardViewState();
}

class _SnakesBoardViewState extends State<SnakesBoardView>
    with SingleTickerProviderStateMixin {
  static const _flickEvery = Duration(seconds: 4);

  late List<SnakeShape> _snakes = snakesOf(widget.level);
  final _tongue = ValueNotifier<(int, double)>((0, 0));
  late final _flick = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  )..addListener(_showTongue);
  final _chance = math.Random();
  Timer? _flicks;
  int _which = 0;

  @override
  void initState() {
    super.initState();
    if (BoardGrain.tiles.image == null) unawaited(_loadGrain());
  }

  Future<void> _loadGrain() async {
    await BoardGrain.tiles.load();
    if (mounted) setState(() {});
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _flicks?.cancel();
    if (Motion.of(context).isReduced) return;
    _flicks = Timer.periodic(_flickEvery, (_) {
      _which = _chance.nextInt(_snakes.length);
      unawaited(_flick.forward(from: 0));
    });
  }

  @override
  void didUpdateWidget(SnakesBoardView old) {
    super.didUpdateWidget(old);
    if (old.level != widget.level) _snakes = snakesOf(widget.level);
  }

  /// Out, half back, out again and in.
  void _showTongue() {
    const keys = [(0.0, 0.0), (.2, 1.0), (.4, .7), (.6, 1.0), (1.0, 0.0)];
    final t = _flick.value;
    final next = keys.indexWhere((key) => key.$1 >= t).clamp(1, 4);
    final (from, low) = keys[next - 1];
    final (to, high) = keys[next];
    final part = Curves.easeInOut.transform(
      ((t - from) / (to - from)).clamp(0, 1),
    );
    _tongue.value = (_which, low + (high - low) * part);
  }

  @override
  void dispose() {
    _flicks?.cancel();
    _flick.dispose();
    _tongue.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final board = GameColors.of(context).board;
    return SnakesFrame(
      isMyTurn: widget.isMyTurn,
      child: Stack(
        fit: StackFit.expand,
        clipBehavior: Clip.none,
        children: [
          BakedPaint(
            TilesPainter(
              palette: board.snakes,
              start: widget.start,
              isWooden: isWooden(board),
              grain: BoardGrain.tiles.image,
            ),
          ),
          RepaintBoundary(child: _trail()),
          BakedPaint(ArtPainter(widget.level)),
          _Pawns(widget.pawns, widget.walk),
        ],
      ),
    );
  }

  Widget _trail() {
    CustomPaint trail(List<int> squares) => CustomPaint(
      painter: TrailPainter(squares: squares, snakes: _snakes, flick: _tongue),
    );
    final walk = widget.walk;
    if (walk == null) return trail(const []);
    return AnimatedBuilder(
      animation: walk.time,
      builder: (context, _) =>
          trail(switch (walk.walk.stageAt(walk.walk.total * walk.time.value)) {
            SnakesStage.walking || SnakesStage.carried => walk.walk.trail,
            _ => const [],
          }),
    );
  }
}

class _Pawns extends StatelessWidget {
  const _Pawns(this.pawns, this.walk);

  final List<SnakesPawn> pawns;
  final PawnWalk? walk;

  /// Of the board's width.
  static const _width = .082;
  static final _shape = PawnStand.size.height / PawnStand.size.width;

  @override
  Widget build(BuildContext context) {
    final walking = walk?.seat;
    final spots = <int, Offset>{};
    final onSquare = <int, List<SnakesPawn>>{};
    for (final pawn in pawns) {
      if (pawn.seat != walking) (onSquare[pawn.square] ??= []).add(pawn);
    }
    for (final MapEntry(key: square, value: group) in onSquare.entries) {
      final places = spread(group.length);
      for (final (at, pawn) in group.indexed) {
        spots[pawn.seat] = centreOf(square) + places[at];
      }
    }
    // The nearest is drawn over the ones behind it. On the same square your own
    // is in front, and before that whoever is on turn. Whoever walks is on top
    // of all.
    double depth(SnakesPawn pawn) =>
        (spots[pawn.seat]?.dy ?? boardUnits * 2) +
        (pawn.isMine ? 12 : 0) +
        (pawn.isOnTurn ? 24 : 0);
    final ordered = [...pawns]..sort((a, b) => depth(a).compareTo(depth(b)));
    return LayoutBuilder(
      builder: (context, box) {
        final size = box.maxWidth;
        final width = size * _width;
        final pawnSize = Size(width, width * _shape);

        Widget stand(SnakesPawn pawn, PawnSpot spot) {
          final foot = spot.at * (size / boardUnits);
          return Transform.translate(
            offset: foot - Offset(width / 2, pawnSize.height * .9),
            child: PawnStand(
              pawn,
              lift: spot.lift,
              boardSize: size,
              isTagBelow: spot.at.dy < 130,
            ),
          );
        }

        return Stack(
          clipBehavior: Clip.none,
          children: [
            for (final pawn in ordered)
              Positioned(
                key: ValueKey(pawn.seat),
                left: 0,
                top: 0,
                width: pawnSize.width,
                height: pawnSize.height,
                child: _Mover(
                  rest: spots[pawn.seat],
                  walk: pawn.seat == walking ? walk : null,
                  builder: (spot) => stand(pawn, spot),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Puts a pawn where it stands, and lets it glide there when that changes.
/// On a [walk] it goes its own way.
class _Mover extends StatefulWidget {
  const _Mover({required this.rest, required this.walk, required this.builder});

  /// Null on a [walk].
  final Offset? rest;
  final PawnWalk? walk;
  final Widget Function(PawnSpot spot) builder;

  @override
  State<_Mover> createState() => _MoverState();
}

class _MoverState extends State<_Mover> with SingleTickerProviderStateMixin {
  late final _glide = AnimationController(vsync: this, value: 1);
  late Offset _from = _now;
  late Offset _to = _now;

  PawnSpot _walked(PawnWalk walk) =>
      walk.walk.spotAt(walk.walk.total * walk.time.value);

  Offset get _now => switch (widget) {
    _Mover(:final walk?) => _walked(walk).at,
    _ => widget.rest!,
  };

  Offset get _gliding =>
      Offset.lerp(_from, _to, Curves.ease.transform(_glide.value))!;

  @override
  void didUpdateWidget(_Mover old) {
    super.didUpdateWidget(old);
    if (widget.walk != null) return;
    final rest = widget.rest!;
    if (old.walk case final walk?) {
      _from = _walked(walk).at;
    } else if (rest != _to) {
      _from = _gliding;
    } else {
      return;
    }
    _to = rest;
    _glide.duration = Motion.of(context).turn;
    unawaited(_glide.forward(from: 0));
  }

  @override
  void dispose() {
    _glide.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.walk?.time ?? _glide,
    builder: (context, _) => widget.builder(switch (widget.walk) {
      final walk? => _walked(walk),
      null => (at: _gliding, lift: 0),
    }),
  );
}
