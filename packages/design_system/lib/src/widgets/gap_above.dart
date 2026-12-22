import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// Keeps [gap] from what is above, unless [child] is empty. For lists whose
/// sections come and go by themselves.
class GapAbove extends SingleChildRenderObjectWidget {
  const GapAbove(this.gap, {required Widget super.child, super.key});

  final double gap;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderGapAbove(gap);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderGapAbove).gap = gap;
}

class _RenderGapAbove extends RenderShiftedBox {
  _RenderGapAbove(this._gap) : super(null);

  double _gap;
  set gap(double gap) {
    if (gap == _gap) return;
    _gap = gap;
    markNeedsLayout();
  }

  double _under(double height) => height == 0 ? 0 : height + _gap;

  @override
  double computeMinIntrinsicHeight(double width) =>
      _under(super.computeMinIntrinsicHeight(width));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _under(super.computeMaxIntrinsicHeight(width));

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final size = child!.getDryLayout(constraints);
    return constraints.constrain(Size(size.width, _under(size.height)));
  }

  @override
  void performLayout() {
    final child = this.child!..layout(constraints, parentUsesSize: true);
    final size = child.size;
    this.size = constraints.constrain(Size(size.width, _under(size.height)));
    (child.parentData! as BoxParentData).offset = Offset(
      0,
      size.height == 0 ? 0 : _gap,
    );
  }
}
