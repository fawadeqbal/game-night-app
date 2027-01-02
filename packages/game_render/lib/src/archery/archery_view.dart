import 'package:flutter/widgets.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_render/src/archery/archery_pictures.dart';
import 'package:gn_game_render/src/archery/archery_scene.dart';

/// The range over the whole of its box. It draws again whenever [scene]
/// changes, and nothing else does.
class ArcheryView extends StatelessWidget {
  const ArcheryView({
    required this.pictures,
    required this.scene,
    this.middle = .46,
    super.key,
  });

  /// Null while they are read.
  final ArcheryPictures? pictures;
  final ValueNotifier<ArcheryScene?> scene;

  /// What is straight ahead, 0 to 1 from the top.
  final double middle;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      size: Size.infinite,
      painter: _RangePainter(pictures, scene, middle),
    ),
  );
}

class _RangePainter extends CustomPainter {
  _RangePainter(this.pictures, this.scene, this.middle) : super(repaint: scene);

  final ArcheryPictures? pictures;
  final ValueNotifier<ArcheryScene?> scene;
  final double middle;

  @override
  void paint(Canvas canvas, Size size) {
    final now = scene.value;
    final all = pictures;
    if (now == null || all == null) {
      canvas.drawRect(Offset.zero & size, Paint()..color = ArcheryColors.veil);
      return;
    }
    ArcheryPaint.paint(canvas, size, now, all, middle: middle);
  }

  @override
  bool shouldRepaint(_RangePainter old) =>
      old.pictures != pictures || old.middle != middle || old.scene != scene;
}
