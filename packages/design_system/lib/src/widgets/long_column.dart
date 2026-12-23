import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// A column that can be long, inside a page that scrolls. It begins with a
/// screenful and makes the rest as the player comes near, so that a page with
/// a hundred lines opens as fast as one with ten.
class LongColumn extends StatefulWidget {
  const LongColumn({
    required this.count,
    required this.builder,
    this.spacing = 0,
    this.step = usualStep,
    this.isWhole = false,
    super.key,
  });

  /// Of lines that are known already.
  LongColumn.of(
    List<Widget> children, {
    double spacing = 0,
    int step = usualStep,
    Key? key,
  }) : this(
         count: children.length,
         builder: (_, at) => children[at],
         spacing: spacing,
         step: step,
         key: key,
       );

  /// The parts of a page. It opens with those that are seen, so opening is
  /// quick, and has all of them once it stands still. Unless [isWaiting] it has
  /// them at once.
  LongColumn.page({
    required List<Widget> children,
    double spacing = 0,
    bool isWaiting = true,
    Key? key,
  }) : this(
         count: children.length,
         builder: (_, at) => children[at],
         spacing: spacing,
         step: isWaiting ? 1 : children.length,
         isWhole: true,
         key: key,
       );

  final int count;
  final IndexedWidgetBuilder builder;
  final double spacing;

  /// Made at a time.
  final int step;

  /// Goes on until all are made, also far below the screen.
  final bool isWhole;

  static const usualStep = 16;

  @override
  State<LongColumn> createState() => _LongColumnState();
}

class _LongColumnState extends State<LongColumn> {
  /// How far below the screen there is always something, in screens.
  static const _ahead = 1.0;

  /// Parts of a page that about fill a phone, so none is seen to come later.
  static const _first = 4;

  late int _made = widget.isWhole ? math.max(_begin, widget.step) : widget.step;

  /// A page inside a part of another begins with one: the parts above it fill
  /// the phone already.
  int get _begin =>
      context.findAncestorStateOfType<_LongColumnState>() == null ? _first : 1;
  ScrollPosition? _position;

  /// How the page they are on comes in.
  Animation<double>? _coming;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final position = Scrollable.maybeOf(context, axis: Axis.vertical)?.position;
    if (position != _position) {
      _position?.removeListener(_look);
      _position = position?..addListener(_look);
    }
    final coming = widget.isWhole ? ModalRoute.of(context)?.animation : null;
    if (coming != _coming) {
      _coming?.removeStatusListener(_arrived);
      _coming = coming?..addStatusListener(_arrived);
    }
    _lookSoon();
  }

  void _arrived(AnimationStatus status) {
    if (status.isCompleted) _look();
  }

  void _lookSoon() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted) _look();
  });

  void _look() {
    if (_made >= widget.count) return;
    final position = _position;
    if (position != null) {
      if (!position.hasContentDimensions) return;
      final isMoving = _coming?.isAnimating ?? false;
      final ahead = widget.isWhole
          ? (isMoving ? 0 : double.infinity)
          : position.viewportDimension * _ahead;
      if (position.extentAfter > ahead) return;
    }
    setState(() => _made += widget.step);
    _lookSoon();
  }

  @override
  void dispose() {
    _position?.removeListener(_look);
    _coming?.removeStatusListener(_arrived);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: widget.spacing,
    children: [
      for (var at = 0; at < widget.count && at < _made; at++)
        // Each is drawn by itself, so a tap or a clock in one draws only that.
        RepaintBoundary(child: widget.builder(context, at)),
    ],
  );
}
