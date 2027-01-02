import 'dart:math' as math;
import 'dart:ui';

import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_render/src/archery/archery_pictures.dart';
import 'package:gn_game_render/src/archery/archery_scene.dart';

/// The bow in front of everything, and the sight on it.
abstract final class SightPaint {
  /// How high the whole box is for a thing one away, as the bow was pictured.
  static const _high = 1.0634;

  static void paintBow(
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
    final paint = Paint()
      ..filterQuality = FilterQuality.medium
      ..color = Color.from(alpha: bow.seen, red: 0, green: 0, blue: 0);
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
        paint,
      );
    }
    canvas.restore();
  }

  static void paint(
    Canvas canvas,
    Size size,
    Offset middle,
    ArcheryScene scene,
    double scale,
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
    if (scene.drift case final drift?) {
      _paintDrift(
        canvas,
        middle,
        Offset(drift.dx, -drift.dy) * (scale / 1000000),
        point,
      );
    }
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

  /// The way the wind takes the arrow: dots that end where it comes down.
  static void _paintDrift(Canvas canvas, Offset from, Offset by, double point) {
    final long = by.distance;
    final end = from + by;
    for (var at = point * 3; at < long - point * 2; at += point * 2.6) {
      canvas.drawCircle(
        from + by * (at / long),
        point * .55,
        Paint()..color = ArcheryColors.drift,
      );
    }
    canvas
      ..drawCircle(
        end,
        point * 1.9,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = point * 1.7
          ..color = ArcheryColors.driftEdge,
      )
      ..drawCircle(
        end,
        point * 1.9,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = point * .9
          ..color = ArcheryColors.drift,
      );
  }

  /// The ring of the sight, half as wide as it is, for a thing one away.
  static const _ringWide = .0262;
}
