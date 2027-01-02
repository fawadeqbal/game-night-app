import 'package:flutter/widgets.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_render/gn_game_render.dart';

/// What aims and what shoots, each in a place of its own as in Carrom: a wheel
/// on the left and one under the target for the last touch, and the bar that
/// draws the bow on the right, in every language.
///
/// A finger on the range between them moves the sight. Only who may use them
/// sees them, so nothing lies over the arrow as it flies.
class ArcheryControls extends StatelessWidget {
  const ArcheryControls({
    required this.pull,
    required this.onDrag,
    required this.onDragEnd,
    required this.onRoll,
    required this.onPull,
    required this.onLetGo,
    required this.onLost,
    required this.isNew,
    super.key,
  });

  /// How far the string is drawn, 0 to 1.
  final ValueNotifier<double> pull;

  final void Function(PointerEvent event, {required bool isStart}) onDrag;
  final ValueChanged<PointerEvent> onDragEnd;

  /// A wheel was rolled by so many pixels to the right and down.
  final ValueChanged<Offset> onRoll;
  final ValueChanged<double> onPull;
  final VoidCallback onLetGo;
  final VoidCallback onLost;

  /// The bar wasn't pulled in this game yet.
  final bool isNew;

  static const double _toEdge = 2;

  /// The wind and the points have the top.
  static const double _top = 64;
  static const double _wheel = 200;

  /// The wheel tells tenths of a degree for a pixel.
  static const _pixels = 10.0;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    return Stack(
      children: [
        Positioned.fill(
          child: Listener(
            behavior: HitTestBehavior.opaque,
            onPointerDown: (event) => onDrag(event, isStart: true),
            onPointerMove: (event) => onDrag(event, isStart: false),
            onPointerUp: onDragEnd,
            onPointerCancel: onDragEnd,
          ),
        ),
        Positioned(
          left: _toEdge,
          top: _top,
          bottom: carromTouch + Space.x8,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: _wheel),
              child: CarromFineWheel(
                label: words.arcFineHigh,
                isLight: true,
                onTurn: (by) => onRoll(Offset(0, by * _pixels)),
              ),
            ),
          ),
        ),
        Positioned(
          left: ArcheryDrawBar.touch,
          right: ArcheryDrawBar.touch,
          bottom: 0,
          height: carromTouch,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _wheel),
              child: RotatedBox(
                quarterTurns: 3,
                child: CarromFineWheel(
                  label: words.arcFineWide,
                  isLight: true,
                  onTurn: (by) => onRoll(Offset(by * _pixels, 0)),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          right: _toEdge,
          top: _top - ArcheryDrawBar.spare,
          bottom: 0,
          child: Semantics(
            label: words.arcDrawBar,
            child: ValueListenableBuilder(
              valueListenable: pull,
              builder: (context, pull, _) => ArcheryDrawBar(
                pull: pull,
                isNew: isNew,
                onPull: onPull,
                onLetGo: onLetGo,
                onLost: onLost,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
