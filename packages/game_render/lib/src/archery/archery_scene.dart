import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_render/src/archery/archery_camera.dart';
import 'package:gn_game_render/src/archery/archery_pictures.dart';
import 'package:gn_game_render/src/archery/arrow_paint.dart';
import 'package:gn_game_render/src/archery/target_paint.dart';

/// An arrow that stays in the target: where it went in from the middle of the
/// face in metres, which way it came, and whose it is.
@immutable
final class StuckArrow {
  const StuckArrow({
    required this.x,
    required this.z,
    required this.way,
    required this.seat,
    this.shake = 0,
  });

  final double x;
  final double z;
  final Spot way;
  final int seat;

  /// It still trembles this much, in radians.
  final double shake;

  /// How much of it stands out of the target.
  static const shown = .6;

  ArrowPose poseAt(double far) {
    final tilted = (way.$1 + shake * .6, way.$2, way.$3 + shake);
    final long = math.sqrt(
      tilted.$1 * tilted.$1 + tilted.$2 * tilted.$2 + tilted.$3 * tilted.$3,
    );
    final w = (tilted.$1 / long, tilted.$2 / long, tilted.$3 / long);
    return (
      tail: (x - w.$1 * shown, far - w.$2 * shown, 1.3 + z - w.$3 * shown),
      way: w,
      spin: (x * 97 + z * 61) % (2 * math.pi),
      seat: seat,
    );
  }
}

/// How the bow is held.
@immutable
final class BowPose {
  const BowPose({
    this.pull = 0,
    this.hasArrow = true,
    this.size = 1,
    this.slip = Offset.zero,
    this.lean = 0,
  });

  /// 0 to 1.
  final double pull;
  final bool hasArrow;
  final double size;

  /// Away from its place, for a picture 1 high.
  final Offset slip;
  final double lean;
}

/// One moment on the range.
@immutable
final class ArcheryScene {
  const ArcheryScene({
    required this.distance,
    required this.wind,
    required this.time,
    required this.at,
    required this.turn,
    required this.tilt,
    required this.view,
    this.roll = 0,
    this.soft = 0,
    this.stuck = const [],
    this.flying,
    this.bow,
    this.isAiming = false,
    this.tired = 0,
  });

  final double distance;

  /// To the right, in metres a second.
  final double wind;

  /// Seconds, for the flag.
  final double time;

  final Spot at;
  final double turn;
  final double tilt;
  final double view;
  final double roll;

  /// How far out of focus what is behind the target is, 0 to 1.
  final double soft;

  final List<StuckArrow> stuck;
  final ArrowPose? flying;

  /// Null when it isn't in the picture.
  final BowPose? bow;

  /// The point of the sight is lit, with how far the string is drawn.
  final bool isAiming;

  /// How long it has been held too long, 0 to 1.
  final double tired;
}

/// Draws an [ArcheryScene] over the whole of its box. [middle] is the place in
/// it that is straight ahead, 0 to 1 from the top.
abstract final class ArcheryPaint {
  /// The most that fits across and up in the pictures of the range.
  static const _widest = .82;
  static const _highest = .98;

  /// The view that shows [view] from top to bottom of a phone that is held
  /// upright, for a box of [size]. A wide box shows less above and below.
  static double viewFor(Size size, double view) {
    final tall = math.tan(view / 2);
    final wide = tall * size.width / size.height;
    final most = math.min(1, math.min(_widest / 2 / wide, _highest / 2 / tall));
    return 2 * math.atan(tall * most);
  }

  static void paint(
    Canvas canvas,
    Size size,
    ArcheryScene scene,
    ArcheryPictures pictures, {
    double middle = .46,
  }) {
    final frame = Offset.zero & size;
    final camera = ArcheryCamera(
      at: scene.at,
      frame: frame,
      middle: Offset(size.width / 2, size.height * middle),
      view: viewFor(size, scene.view),
      turn: scene.turn,
      tilt: scene.tilt,
    );
    canvas
      ..save()
      ..clipRect(frame);
    if (scene.roll != 0) {
      canvas
        ..translate(camera.middle.dx, camera.middle.dy)
        ..rotate(scene.roll)
        ..translate(-camera.middle.dx, -camera.middle.dy);
    }
    _paintRange(canvas, camera, scene, pictures);
    TargetPaint.paint(canvas, camera, pictures.target, scene.distance);
    TargetPaint.paintFlag(
      canvas,
      camera,
      scene.distance,
      scene.wind,
      scene.time,
    );
    final poses = [for (final one in scene.stuck) one.poseAt(scene.distance)]
      ..sort((a, b) => b.tail.$2.compareTo(a.tail.$2));
    for (final pose in poses) {
      ArrowPaint.paintShadow(
        canvas,
        camera,
        pose,
        scene.distance,
        StuckArrow.shown,
      );
    }
    for (final pose in poses) {
      ArrowPaint.paint(canvas, camera, pose, shown: StuckArrow.shown);
    }
    if (scene.flying case final flying?) {
      ArrowPaint.paint(canvas, camera, flying);
    }
    canvas.restore();
    if (scene.bow case final bow?) {
      _paintBow(canvas, size, camera.middle, bow, pictures);
    }
    if (scene.isAiming) _paintSight(canvas, size, camera.middle, scene);
  }

  static void _paintRange(
    Canvas canvas,
    ArcheryCamera camera,
    ArcheryScene scene,
    ArcheryPictures pictures,
  ) {
    final along = scene.at.$2;
    final all = pictures.plates;
    var n = 0;
    while (n + 1 < all.length && all[n + 1].along <= along + .01) {
      n++;
    }
    // The next one comes in before the eye is there, so none jumps in.
    var next = 0.0;
    if (n + 1 < all.length) {
      final gap = all[n + 1].along - all[n].along;
      next = ((along - all[n].along) / gap * 2.2 - 1.2).clamp(0.0, 1.0);
    }
    if (scene.soft < 1) {
      all[n].paint(canvas, camera);
      if (next > 0) {
        all[n + 1].paint(canvas, camera, strength: next, isOver: true);
      }
      // Close to the line a narrow view has a picture of its own.
      final narrow = (1 - (camera.view - .12) / .24).clamp(0.0, 1.0);
      if (along < 1 && narrow > 0) {
        pictures.far.paint(canvas, camera, strength: narrow);
      }
    }
    if (scene.soft > 0) {
      final soft = pictures.soft;
      soft[n].paint(canvas, camera, strength: scene.soft);
      if (next > 0) {
        soft[n + 1].paint(
          canvas,
          camera,
          strength: next * scene.soft,
          isOver: true,
        );
      }
    }
  }

  /// How high the whole box is for a thing one away, as the bow was pictured.
  static const _high = 1.0634;

  static void _paintBow(
    Canvas canvas,
    Size size,
    Offset middle,
    BowPose bow,
    ArcheryPictures pictures,
  ) {
    final steps = pictures.bow.length - 1;
    final pieces = bow.hasArrow
        ? pictures.bow[(bow.pull * steps).round().clamp(0, steps)]
        : pictures.bowGone;
    final one = size.height / _high * bow.size;
    final at = middle + bow.slip * size.height;
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..rotate(bow.lean);
    for (final (:image, at: place) in pieces) {
      canvas.drawImageRect(
        image,
        Offset.zero & Size(image.width.toDouble(), image.height.toDouble()),
        Rect.fromLTRB(
          place.left * one,
          place.top * one,
          place.right * one,
          place.bottom * one,
        ),
        Paint()..filterQuality = FilterQuality.medium,
      );
    }
    canvas.restore();
  }

  static void _paintSight(
    Canvas canvas,
    Size size,
    Offset middle,
    ArcheryScene scene,
  ) {
    final point = math.max(2.2, size.shortestSide * .0062);
    final pull = scene.bow?.pull ?? 0;
    final ring = Rect.fromCircle(
      center: middle,
      radius: _ringWide * size.height / _high * (scene.bow?.size ?? 1),
    );
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = math.max(2.4, size.shortestSide * .0075);
    // It closes while the string comes, and opens again as the arms tire.
    final much = pull < 1 ? pull : 1 - scene.tired;
    canvas
      ..drawArc(
        ring,
        -math.pi / 2,
        2 * math.pi * much,
        false,
        line
          ..color = pull < 1
              ? ArcheryColors.ringEdge
              : Color.lerp(
                  ArcheryColors.ready,
                  ArcheryColors.point,
                  scene.tired,
                )!,
      )
      ..drawCircle(
        middle,
        point * 2.6,
        Paint()
          ..shader = Gradient.radial(middle, point * 2.6, [
            ArcheryColors.point.withValues(alpha: .45),
            ArcheryColors.point.withValues(alpha: 0),
          ]),
      )
      ..drawCircle(middle, point, Paint()..color = ArcheryColors.point);
  }

  /// The ring of the sight, half as wide as it is, for a thing one away.
  static const _ringWide = .0262;
}
