import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/icons/game_icon.dart';
import 'package:gn_design_system/src/tokens/motion.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:material_ui/material_ui.dart';

/// What an action behind a row does, which sets its colour.
enum SwipeTone {
  /// Takes something away.
  red(Color(0xFFD70015)),
  blue(Color(0xFF0066D6)),
  gray(Color(0xFF636366));

  const SwipeTone(this.color);

  final Color color;
}

@immutable
final class SwipeAction {
  const SwipeAction({
    required this.label,
    required this.icon,
    required this.tone,
    required this.onSelected,
  });

  final String label;
  final GameIconData icon;
  final SwipeTone tone;
  final VoidCallback onSelected;
}

/// `js/swipe.js`: a row with actions behind it, the way phones do lists. Drag
/// it to one side for [start], to the other for [end]. All the way runs the
/// action at the edge, which is the first of its list. A long press opens them
/// too, and a screen reader has them in its own menu.
class SwipeActions extends StatefulWidget {
  const SwipeActions({
    required this.child,
    this.start = const [],
    this.end = const [],
    this.radius = Radii.button,
    super.key,
  });

  /// Where a line begins: on the left, or on the right in Urdu.
  final List<SwipeAction> start;
  final List<SwipeAction> end;

  /// Of [child].
  final double radius;
  final Widget child;

  /// The corners of a row with [radius]. Square while it is swiped, so that it
  /// meets the buttons in a straight line; the ends stay round, as the whole is
  /// cut to that shape. Every row that goes in here asks for its corners.
  static double radiusOf(BuildContext context, double radius) =>
      (context.dependOnInheritedWidgetOfExactType<_OpenRow>()?.isOpen ?? false)
      ? 0
      : radius;

  @override
  State<SwipeActions> createState() => _SwipeActionsState();
}

class _SwipeActionsState extends State<SwipeActions>
    with SingleTickerProviderStateMixin {
  static const double _button = 76;

  /// Past this share of the row, letting go runs the action at the edge.
  static const double _all = .62;

  /// Pixels a second that open or close it by themselves.
  static const double _flick = 500;

  /// How far the row is, in pixels: up from 0 shows [SwipeActions.start], down
  /// from it [SwipeActions.end].
  late final _at = AnimationController.unbounded(vsync: this);
  ScrollPosition? _page;
  double _width = 0;
  bool _isPastAll = false;

  bool get _isOpen => _at.value != 0;
  double get _sign => Directionality.of(context) == TextDirection.rtl ? -1 : 1;

  List<SwipeAction> _side(double at) => at > 0 ? widget.start : widget.end;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _page?.isScrollingNotifier.removeListener(_onScroll);
    _page = Scrollable.maybeOf(context)?.position;
    _page?.isScrollingNotifier.addListener(_onScroll);
  }

  @override
  void dispose() {
    _page?.isScrollingNotifier.removeListener(_onScroll);
    _at.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_page!.isScrollingNotifier.value) _close();
  }

  void _go(double to) => unawaited(
    _at.animateTo(
      to,
      duration: Motion.of(context).swipe,
      curve: const Cubic(.2, .8, .2, 1),
    ),
  );

  void _close() {
    if (_isOpen) _go(0);
  }

  void _run(SwipeAction action) {
    _close();
    action.onSelected();
  }

  void _onDrag(DragUpdateDetails drag) {
    var to = _at.value + drag.primaryDelta! * _sign;
    // Nothing is on that side.
    if (_side(to).isEmpty) to = _at.value + drag.primaryDelta! * _sign * .2;
    _at.value = to.clamp(-_width, _width);
    final isPastAll = _side(to).isNotEmpty && to.abs() > _width * _all;
    if (isPastAll != _isPastAll) unawaited(HapticFeedback.selectionClick());
    _isPastAll = isPastAll;
  }

  void _onDrop(DragEndDetails drag) {
    final at = _at.value;
    final actions = _side(at);
    _isPastAll = false;
    if (actions.isEmpty) return _go(0);
    if (at.abs() > _width * _all) return _run(actions.first);
    final speed = drag.primaryVelocity! * _sign * at.sign;
    final open = actions.length * _button;
    final isOpening = speed.abs() > _flick ? speed > 0 : at.abs() > open / 2;
    _go(isOpening ? open * at.sign : 0);
  }

  void _onLongPress() {
    unawaited(HapticFeedback.selectionClick());
    _go(
      widget.end.isEmpty
          ? widget.start.length * _button
          : -widget.end.length * _button,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.start.isEmpty && widget.end.isEmpty) return widget.child;
    return Semantics(
      customSemanticsActions: {
        for (final action in [...widget.start, ...widget.end])
          CustomSemanticsAction(label: action.label): action.onSelected,
      },
      child: TapRegion(
        onTapOutside: (_) => _close(),
        child: LayoutBuilder(
          builder: (context, box) {
            _width = box.maxWidth;
            return GestureDetector(
              // Screen readers have the actions themselves.
              excludeFromSemantics: true,
              onHorizontalDragUpdate: _onDrag,
              onHorizontalDragEnd: _onDrop,
              onLongPress: _onLongPress,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(widget.radius),
                child: AnimatedBuilder(
                  animation: _at,
                  child: widget.child,
                  builder: (context, row) => Stack(
                    children: [
                      if (_isOpen) _actions(),
                      Transform.translate(
                        offset: Offset(_at.value * _sign, 0),
                        // The first tap on an open row only closes it.
                        child: GestureDetector(
                          onTap: _isOpen ? _close : null,
                          child: AbsorbPointer(
                            absorbing: _isOpen,
                            child: _OpenRow(isOpen: _isOpen, child: row!),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _actions() {
    final at = _at.value;
    final isStart = at > 0;
    final actions = _side(at);
    final isAll = at.abs() > _width * _all;
    final buttons = [
      for (final (i, action) in actions.indexed)
        if (i == 0 || !isAll)
          Expanded(child: _ActionButton(action, onTap: () => _run(action))),
    ];
    return PositionedDirectional(
      start: isStart ? 0 : null,
      end: isStart ? null : 0,
      top: 0,
      bottom: 0,
      // A little under the row, or a line shows between them on the way.
      width: at.abs() + 1,
      child: ExcludeSemantics(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: isStart ? buttons : buttons.reversed.toList(),
        ),
      ),
    );
  }
}

/// Tells the row whether it is swiped.
class _OpenRow extends InheritedWidget {
  const _OpenRow({required this.isOpen, required super.child});

  final bool isOpen;

  @override
  bool updateShouldNotify(_OpenRow old) => isOpen != old.isOpen;
}

class _ActionButton extends StatelessWidget {
  const _ActionButton(this.action, {required this.onTap});

  final SwipeAction action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: ColoredBox(
      color: action.tone.color,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Padding(
          padding: const EdgeInsets.all(Space.x4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: Space.x4,
            children: [
              GameIcon(action.icon, size: 22, color: GameColors.onFelt),
              Text(
                action.label,
                maxLines: 1,
                style: GameType.body(
                  FontSizes.label,
                  weight: GameFonts.extraBold,
                  height: 1.1,
                ).copyWith(color: GameColors.onFelt),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
