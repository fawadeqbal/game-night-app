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

  final int count;
  final IndexedWidgetBuilder builder;
  final double spacing;

  /// Made at a time.
  final int step;

  static const usualStep = 16;

  @override
  State<LongColumn> createState() => _LongColumnState();
}

class _LongColumnState extends State<LongColumn> {
  /// How far below the screen there is always something, in screens.
  static const _ahead = 1.0;

  late int _made = widget.step;
  ScrollPosition? _position;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final position = Scrollable.maybeOf(context, axis: Axis.vertical)?.position;
    if (position != _position) {
      _position?.removeListener(_look);
      _position = position?..addListener(_look);
    }
    _lookSoon();
  }

  void _lookSoon() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted) _look();
  });

  void _look() {
    if (_made >= widget.count) return;
    final position = _position;
    if (position != null) {
      if (!position.hasContentDimensions) return;
      if (position.extentAfter > position.viewportDimension * _ahead) return;
    }
    setState(() => _made += widget.step);
    _lookSoon();
  }

  @override
  void dispose() {
    _position?.removeListener(_look);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: widget.spacing,
    children: [
      for (var at = 0; at < widget.count && at < _made; at++)
        widget.builder(context, at),
    ],
  );
}
