import 'package:flutter/widgets.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_render/src/archery/archery_pictures.dart';
import 'package:gn_game_render/src/archery/archery_scene.dart';
import 'package:gn_game_render/src/archery/archery_still.dart';

/// The range over the whole of its box. It draws again whenever [scene]
/// changes, and nothing else does.
class ArcheryView extends StatefulWidget {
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
  State<ArcheryView> createState() => _ArcheryViewState();
}

class _ArcheryViewState extends State<ArcheryView> {
  final _still = ArcheryStill();

  @override
  void didUpdateWidget(ArcheryView old) {
    super.didUpdateWidget(old);
    if (old.pictures != widget.pictures) _still.startOver();
  }

  @override
  void dispose() {
    _still.letGo();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      size: Size.infinite,
      painter: _RangePainter(
        widget.pictures,
        widget.scene,
        widget.middle,
        _still,
      ),
    ),
  );
}

class _RangePainter extends CustomPainter {
  _RangePainter(this.pictures, this.scene, this.middle, this.still)
    : super(repaint: scene);

  final ArcheryPictures? pictures;
  final ValueNotifier<ArcheryScene?> scene;
  final double middle;
  final ArcheryStill still;

  @override
  void paint(Canvas canvas, Size size) {
    final now = scene.value;
    final all = pictures;
    if (now == null || all == null) {
      canvas.drawRect(Offset.zero & size, Paint()..color = ArcheryColors.veil);
      return;
    }
    still.warm(canvas, all);
    ArcheryPaint.paint(canvas, size, now, all, middle: middle, still: still);
  }

  @override
  bool shouldRepaint(_RangePainter old) =>
      old.pictures != pictures || old.middle != middle || old.scene != scene;
}
