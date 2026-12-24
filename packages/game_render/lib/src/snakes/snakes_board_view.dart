import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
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
    if (!Motion.of(context).hasExtras) return;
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
          RepaintBoundary(child: _Pawns(widget.pawns, widget.walk)),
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

  /// Everyone's place, if [walker] stood on [square]. Your own pawn is at the
  /// back of its square: there its tag hangs over nobody.
  Map<int, PawnPlace> _placesWith(int? walker, int? square) {
    final onSquare = <int, List<SnakesPawn>>{};
    for (final pawn in pawns) {
      final at = pawn.seat == walker ? square : pawn.square;
      if (at == null) continue;
      final group = onSquare[at] ??= [];
      pawn.isMine ? group.insert(0, pawn) : group.add(pawn);
    }
    return {
      for (final group in onSquare.values)
        for (final (at, place) in spread(group.length).indexed)
          group[at].seat: place,
    };
  }

  /// Where each pawn is at any moment of [walk]. The one that walks starts from
  /// its place among the others and ends in one, and they close up behind it
  /// and make room for it.
  Map<int, PawnSpot Function(Duration)> _onTheWay(PawnWalk walk) {
    final (:seat, walk: way, time: _) = walk;
    final before = _placesWith(seat, way.move.from);
    final between = _placesWith(seat, null);
    final after = _placesWith(seat, way.move.to);
    const alone = (at: Offset.zero, size: 1.0);
    return {
      for (final pawn in pawns)
        pawn.seat: (time) {
          final left = way.leftAt(time);
          final joined = way.joinedAt(time);
          final from = before[pawn.seat]!;
          final middle = between[pawn.seat] ?? alone;
          final to = after[pawn.seat]!;
          final spot = pawn.seat == seat
              ? way.spotAt(time)
              : (at: centreOf(pawn.square), lift: 0.0);
          return (
            at:
                spot.at +
                from.at * (1 - left) +
                middle.at * (left - joined) +
                to.at * joined,
            lift: spot.lift,
            size:
                from.size * (1 - left) +
                middle.size * (left - joined) +
                to.size * joined,
          );
        },
    };
  }

  @override
  Widget build(BuildContext context) {
    final walk = this.walk;
    final onTheWay = walk == null ? null : _onTheWay(walk);
    final places = _placesWith(null, null);
    final spots = {
      for (final pawn in pawns)
        pawn.seat: (
          at: centreOf(pawn.square) + places[pawn.seat]!.at,
          lift: 0.0,
          size: places[pawn.seat]!.size,
        ),
    };
    final now = walk == null
        ? Duration.zero
        : walk.walk.total * walk.time.value;
    final isUnderWay = switch (walk?.walk.stageAt(now)) {
      SnakesStage.walking || SnakesStage.carried => true,
      _ => false,
    };
    // The nearest is drawn over the ones behind it, and whoever is under way
    // over everyone. Of those side by side your own comes first, so that its
    // ring lies under the others.
    double depth(SnakesPawn pawn) => isUnderWay && pawn.seat == walk!.seat
        ? boardUnits * 2
        : (onTheWay?[pawn.seat]!(now) ?? spots[pawn.seat]!).at.dy -
              (pawn.isMine ? .5 : 0);
    final ordered = [...pawns]..sort((a, b) => depth(a).compareTo(depth(b)));
    return LayoutBuilder(
      builder: (context, box) {
        final size = box.maxWidth;
        final width = size * _width;
        final pawnSize = Size(width, width * _shape);

        Widget stand(SnakesPawn pawn, PawnSpot spot) {
          final foot = Offset(width / 2, pawnSize.height * .9);
          final at = spot.at * (size / boardUnits);
          return Transform(
            transform: Matrix4.translationValues(at.dx, at.dy, 0)
              ..scaleByDouble(spot.size, spot.size, 1, 1)
              ..translateByDouble(-foot.dx, -foot.dy, 0, 1),
            child: PawnStand(
              pawn,
              lift: spot.lift,
              scale: spot.size,
              // Names side by side would cover each other.
              hasTag: spot.size > .9 || pawn.isMine || pawn.isOnTurn,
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
                  rest: spots[pawn.seat]!,
                  walk: walk,
                  onTheWay: onTheWay?[pawn.seat],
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
/// During a [walk] it is wherever [onTheWay] has it.
class _Mover extends StatefulWidget {
  const _Mover({
    required this.rest,
    required this.walk,
    required this.onTheWay,
    required this.builder,
  });

  final PawnSpot rest;
  final PawnWalk? walk;

  /// Null without a [walk].
  final PawnSpot Function(Duration)? onTheWay;
  final Widget Function(PawnSpot spot) builder;

  @override
  State<_Mover> createState() => _MoverState();
}

class _MoverState extends State<_Mover> with SingleTickerProviderStateMixin {
  late final _glide = AnimationController(vsync: this, value: 1);
  late PawnSpot _from = widget.rest;
  late PawnSpot _to = widget.rest;

  static PawnSpot? _walked(_Mover widget) => switch (widget) {
    _Mover(:final walk?, :final onTheWay?) => onTheWay(
      walk.walk.total * walk.time.value,
    ),
    _ => null,
  };

  PawnSpot get _gliding {
    final part = Curves.ease.transform(_glide.value);
    return (
      at: Offset.lerp(_from.at, _to.at, part)!,
      lift: 0,
      size: _from.size + (_to.size - _from.size) * part,
    );
  }

  @override
  void didUpdateWidget(_Mover old) {
    super.didUpdateWidget(old);
    if (widget.walk != null) return;
    final walked = _walked(old);
    if (walked == null && widget.rest == _to) return;
    _from = walked ?? _gliding;
    _to = widget.rest;
    if ((_from.at - _to.at).distance < .5 && _from.size == _to.size) {
      _glide.value = 1;
      return;
    }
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
    builder: (context, _) => widget.builder(_walked(widget) ?? _gliding),
  );
}
