import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_render/src/archery/archery_pictures.dart';
import 'package:gn_game_render/src/archery/archery_rehearsal.dart';
import 'package:gn_game_render/src/archery/archery_scene.dart';
import 'package:gn_game_render/src/archery/archery_still.dart';

/// The range over the whole of its box. It draws again whenever [scene]
/// changes, and nothing else does.
class ArcheryView extends StatefulWidget {
  const ArcheryView({
    required this.pictures,
    required this.scene,
    this.middle = .46,
    this.rehearses = kIsWeb,
    super.key,
  });

  /// Null while they are read.
  final ArcheryPictures? pictures;
  final ValueNotifier<ArcheryScene?> scene;

  /// What is straight ahead, 0 to 1 from the top.
  final double middle;

  /// Whether it goes through a shot behind its veil before it shows anything.
  /// Only browsers need that.
  final bool rehearses;

  @override
  State<ArcheryView> createState() => _ArcheryViewState();
}

class _ArcheryViewState extends State<ArcheryView> {
  final _still = ArcheryStill();

  /// Goes up with every moment that was rehearsed.
  final _rehearsed = ValueNotifier(0);
  ArcheryRehearsal? _rehearsal;
  bool _isReady = false;

  /// A phone may drop what was drawn beforehand while the app is away.
  late final _away = AppLifecycleListener(onShow: _still.letGo);

  @override
  void initState() {
    super.initState();
    _away;
  }

  @override
  void didUpdateWidget(ArcheryView old) {
    super.didUpdateWidget(old);
    if (old.pictures != widget.pictures) _still.startOver();
  }

  @override
  void dispose() {
    _away.dispose();
    _rehearsed.dispose();
    _still.letGo();
    super.dispose();
  }

  /// Paints the veil and a moment behind it, and false once that is over.
  bool _rehearse(Canvas canvas, Size size, double distance) {
    if (_isReady || !widget.rehearses) return false;
    final rehearsal = _rehearsal ??= ArcheryRehearsal(distance);
    if (rehearsal.isOver) {
      _isReady = true;
      _rehearsal = null;
      return false;
    }
    final pictures = widget.pictures!;
    _still.warm(canvas, pictures);
    rehearsal.paint(canvas, size, pictures, widget.middle);
    // The range itself may have nothing new to show until someone moves.
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted) _rehearsed.value++;
    });
    return true;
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
        MediaQuery.devicePixelRatioOf(context),
        _rehearse,
        _rehearsed,
      ),
    ),
  );
}

class _RangePainter extends CustomPainter {
  _RangePainter(
    this.pictures,
    this.scene,
    this.middle,
    this.still,
    this.sharp,
    this.rehearse,
    Listenable rehearsed,
  ) : super(repaint: Listenable.merge([scene, rehearsed]));

  final ArcheryPictures? pictures;
  final ValueNotifier<ArcheryScene?> scene;
  final double middle;
  final ArcheryStill still;
  final double sharp;
  final bool Function(Canvas canvas, Size size, double distance) rehearse;

  @override
  void paint(Canvas canvas, Size size) {
    final now = scene.value;
    final all = pictures;
    if (now == null || all == null) {
      canvas.drawRect(Offset.zero & size, Paint()..color = ArcheryColors.veil);
      return;
    }
    if (rehearse(canvas, size, now.distance)) return;
    still.warm(canvas, all);
    ArcheryPaint.paint(
      canvas,
      size,
      now,
      all,
      middle: middle,
      still: still,
      sharp: sharp,
    );
  }

  @override
  bool shouldRepaint(_RangePainter old) =>
      old.pictures != pictures || old.middle != middle || old.scene != scene;
}
