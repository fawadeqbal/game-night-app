import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/features/play/board_size.dart';
import 'package:game_night/features/play/carrom/carrom_aim.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/gn_game_render.dart';

/// The board with the wheel on its left and the power bar on its right, in
/// every language. Both stand beside it, so nothing lies over the board.
///
/// This player's aim goes to the other phones, and theirs is shown here as
/// they line up a shot.
class CarromBench extends ConsumerStatefulWidget {
  const CarromBench({
    required this.table,
    required this.state,
    required this.size,
    required this.showing,
    required this.onShoot,
    this.aimReach,
    super.key,
  });

  final PlayTable table;
  final CarromState state;

  /// The board's width.
  final double size;
  final CarromShowing? showing;

  /// Null when the power bar was pulled too little to shoot.
  final ValueChanged<CarromPose?> onShoot;

  /// How far ahead the line of the shot is drawn. Null shows all of it.
  final double? aimReach;

  static const double _largest = 720;

  /// How wide the board is on this screen, with room for its controls.
  static double sizeOf(BuildContext context) =>
      Sideways.of(context, beside: carromBeside)?.board ??
      BoardSize.of(context, largest: _largest, beside: carromBeside);

  @override
  ConsumerState<CarromBench> createState() => _CarromBenchState();
}

class _CarromBenchState extends ConsumerState<CarromBench> {
  static const _tellEvery = Duration(milliseconds: 100);

  /// The bar and the wheel stand this far in from the board's corners.
  static const _inset = .06;

  Timer? _quiet;
  bool _hasNews = false;

  PlayTable get _table => widget.table;
  CarromState get _state => widget.state;
  CarromAims get _aims => ref.read(carromAimProvider.notifier);
  bool get _canPlay => _table.canPlay && widget.showing == null;
  int get _shooter => _state.game.sideOf(_state.turn ?? 0);

  /// Who sits at the bottom. A phone that goes round turns to the shooter.
  int get _side {
    final mine = _table.view.snapshot.players.where(_table.isMe).firstOrNull;
    if (mine != null) return _state.game.sideOf(mine.seat);
    return _table.isShared ? _shooter : 0;
  }

  CarromPose get _mine => _aims.on(_table, _state).poseFrom(_shooter);

  /// At most so many times a second, and always the last one.
  void _tell() {
    final onAim = _table.onAim;
    final seat = _state.turn;
    if (onAim == null || seat == null || !_canPlay) return;
    if (_quiet != null) {
      _hasNews = true;
      return;
    }
    onAim(CarromAimSignal.write(_mine, seat));
    _quiet = Timer(_tellEvery, () {
      _quiet = null;
      if (!mounted || !_hasNews) return;
      _hasNews = false;
      _tell();
    });
  }

  void _release(double? power) {
    final pose = _mine;
    _aims.pull(_table, _state, 0);
    widget.onShoot(
      power == null
          ? null
          : (x: pose.x, y: pose.y, dx: pose.dx, dy: pose.dy, power: power),
    );
  }

  @override
  void dispose() {
    _quiet?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref
      ..watch(carromAimProvider)
      ..listen(carromAimProvider, (_, _) => _tell());
    final seat = _state.turn;
    if (_canPlay) return _bench(context, _mine);
    return ValueListenableBuilder(
      valueListenable: _table.aim,
      builder: (context, aim, _) {
        final theirs = seat == null || _table.isMyTurn
            ? null
            : CarromAimSignal.read(aim, seat: seat, side: _shooter);
        final (x, y) = CarromBoard.spotOn(.5, _shooter);
        final rest = (x: x, y: y, dx: 0.0, dy: 0.0, power: 0.0);
        // It comes a few times a second and glides from one to the next.
        return TweenAnimationBuilder(
          key: ValueKey((seat, _state.from)),
          tween: _PoseTween(end: theirs ?? rest),
          duration: const Duration(milliseconds: 130),
          builder: (context, pose, _) => _bench(context, pose),
        );
      },
    );
  }

  Widget _bench(BuildContext context, CarromPose pose) {
    final words = AppLocalizations.of(context);
    final showing = widget.showing;
    final team = _state.game.teamOf(_state.turn ?? 0);
    final size = widget.size;
    int left(CarromColor color) => _state.game.leftOf(color);
    return LayoutBuilder(
      builder: (context, box) {
        // From the edge of the screen to what a finger can touch of them.
        final beside =
            (box.maxWidth - size) / 2 -
            carromControlGap -
            (carromControl + carromTouch) / 2;
        final top = size * _inset;
        return Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            SizedBox.square(
              dimension: size,
              child: CarromBoardView(
                side: _side,
                shooter: _shooter,
                team: team,
                pieces: _state.pieces,
                pose: pose,
                aimReach: widget.aimReach,
                showing: showing,
                isMyTurn: _table.isMyTurn && showing == null,
                label: words.crmBoardLabel(
                  '${left(CarromColor.black)}',
                  _state.game.pieces.contains(CarromBoard.queen)
                      ? words.crmQueenHere
                      : words.crmQueenGone,
                  '${left(CarromColor.white)}',
                ),
                onTouch: _canPlay
                    ? (x, y, {required isStart}) =>
                          _aims.touch(_table, _state, x, y, isStart: isStart)
                    : null,
              ),
            ),
            Positioned(
              left: beside,
              top: top,
              bottom: top,
              child: CarromFineWheel(
                label: words.crmFine,
                onTurn: _canPlay
                    ? (degrees) => _aims.turn(_table, _state, degrees)
                    : null,
              ),
            ),
            Positioned(
              right: beside,
              top: top,
              bottom: top,
              child: showing == null
                  ? _power(words, pose.power)
                  : AnimatedBuilder(
                      animation: showing.time,
                      builder: (context, _) => _power(
                        words,
                        showing.film
                                .at(showing.film.total * showing.time.value)
                                .pose
                                ?.power ??
                            0,
                      ),
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _power(AppLocalizations words, double power) => CarromPowerBar(
    power: power,
    label: words.crmPower,
    shootLabel: words.crmShoot,
    onPull: _canPlay ? (power) => _aims.pull(_table, _state, power) : null,
    onRelease: _canPlay ? _release : null,
  );
}

/// From one aim to the next. A line that wasn't there comes at once.
class _PoseTween extends Tween<CarromPose> {
  _PoseTween({super.end});

  @override
  CarromPose lerp(double t) {
    final (from, to) = (begin!, end!);
    if (from.dx == 0 && from.dy == 0) return to;
    double mix(double a, double b) => a + (b - a) * t;
    return (
      x: mix(from.x, to.x),
      y: mix(from.y, to.y),
      dx: mix(from.dx, to.dx),
      dy: mix(from.dy, to.dy),
      power: mix(from.power, to.power),
    );
  }
}
