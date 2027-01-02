import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:gn_game_render/src/archery/archery_camera.dart';
import 'package:gn_game_render/src/archery/archery_pictures.dart';
import 'package:gn_game_render/src/archery/archery_still.dart';
import 'package:gn_game_render/src/archery/arrow_paint.dart';
import 'package:gn_game_render/src/archery/sight_paint.dart';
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
    this.seen = 1,
  });

  /// 0 to 1.
  final double pull;
  final bool hasArrow;
  final double size;

  /// Away from its place, for a picture 1 high.
  final Offset slip;
  final double lean;

  /// With both eyes open an archer sees the target through the bow. 1 hides
  /// it, and less lets some of it through.
  final double seen;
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
    this.loose,
    this.since = 0,
    this.bow,
    this.aim = Offset.zero,
    this.lit = 0,
    this.tired = 0,
    this.zoom = 1,
    this.isStill = false,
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

  /// The one that has just come and still trembles.
  final StuckArrow? loose;

  /// Seconds since that went in.
  final double since;
  final ArrowPose? flying;

  /// Null when it isn't in the picture.
  final BowPose? bow;

  /// Where the sight is, to the right and up from straight ahead, in
  /// millionths of the distance.
  final Offset aim;

  /// How bright the point of the sight is, 0 to 1. Round it stands how far the
  /// string is drawn.
  final double lit;

  /// How long it has been held too long, 0 to 1.
  final double tired;

  /// How much larger the whole picture is than the eye sees it.
  final double zoom;

  /// The eye stays where it is, so the range behind everything can be kept.
  final bool isStill;

  /// The eye is at the line and straight on, so that only its view can change.
  bool get isAtLine => at.$2 == 0 && turn == 0 && soft == 0;

  /// What is behind everything in it, through a glass that shows [view].
  ArcheryScene behind(double view) => ArcheryScene(
    distance: distance,
    wind: wind,
    time: time,
    at: at,
    turn: turn,
    tilt: tilt,
    view: view,
    stuck: stuck,
  );

  /// Whether [other] has the same range, target and arrows from the same eye,
  /// through whichever glass.
  bool hasStillOf(ArcheryScene other) =>
      identical(stuck, other.stuck) &&
      at == other.at &&
      turn == other.turn &&
      tilt == other.tilt &&
      soft == other.soft &&
      distance == other.distance;
}

/// Draws an [ArcheryScene] over the whole of its box. [middle] is the place in
/// it that is straight ahead, 0 to 1 from the top.
abstract final class ArcheryPaint {
  /// The most that fits across and up in the pictures of the range.
  static const _widest = .82;
  static const _highest = .98;

  /// Through less than [narrowAt] there is only the picture for a narrow view,
  /// and it comes in from [wideAt] on.
  static const narrowAt = .24;
  static const wideAt = .33;

  /// The view that shows [view] from top to bottom of a phone that is held
  /// upright, for a box of [size]. A wide box shows less above and below.
  static double viewFor(Size size, double view) {
    final tall = math.tan(view / 2);
    final wide = tall * size.width / size.height;
    final most = math.min(1, math.min(_widest / 2 / wide, _highest / 2 / tall));
    return 2 * math.atan(tall * most);
  }

  /// The eye of [scene] in a box of [size].
  static ArcheryCamera cameraOf(Size size, ArcheryScene scene, double middle) =>
      ArcheryCamera(
        at: scene.at,
        frame: Offset.zero & size,
        middle: Offset(size.width / 2, size.height * middle),
        view: viewFor(size, scene.view),
        turn: scene.turn,
        tilt: scene.tilt,
      );

  static void paint(
    Canvas canvas,
    Size size,
    ArcheryScene scene,
    ArcheryPictures pictures, {
    double middle = .46,
    ArcheryStill? still,
    double sharp = 1,
  }) {
    final camera = cameraOf(size, scene, middle);
    canvas
      ..save()
      ..clipRect(camera.frame);
    if (scene.roll != 0 || scene.zoom != 1) {
      canvas
        ..translate(camera.middle.dx, camera.middle.dy)
        ..rotate(scene.roll)
        ..scale(scene.zoom)
        ..translate(-camera.middle.dx, -camera.middle.dy);
    }
    // A flat image ends at the box, so it can't be turned.
    if (still == null ||
        scene.roll != 0 ||
        !still.paint(canvas, size, scene, pictures, middle, sharp: sharp)) {
      paintBehind(canvas, camera, scene, pictures);
    }
    TargetPaint.paintFlag(
      canvas,
      camera,
      scene.distance,
      scene.wind,
      scene.time,
    );
    if (scene.loose?.poseAt(scene.distance) case final loose?) {
      _paintStuck(canvas, camera, [loose], scene.distance);
      ArrowPaint.paintBits(
        canvas,
        camera,
        loose,
        StuckArrow.shown,
        scene.since,
      );
    }
    if (scene.flying case final flying?) {
      ArrowPaint.paint(canvas, camera, flying);
    }
    final sight =
        camera.middle +
        Offset(scene.aim.dx, -scene.aim.dy) * (camera.scale / 1000000);
    if (scene.bow case final bow?) {
      SightPaint.paintBow(canvas, size, sight, bow, pictures);
    }
    if (scene.lit > 0) {
      SightPaint.paint(canvas, size, sight, scene);
    }
    canvas.restore();
  }

  /// The range with the target and the arrows in it.
  static void paintBehind(
    Canvas canvas,
    ArcheryCamera camera,
    ArcheryScene scene,
    ArcheryPictures pictures,
  ) {
    _paintRange(canvas, camera, scene, pictures);
    TargetPaint.paint(canvas, camera, pictures.target, scene.distance);
    final poses = [for (final one in scene.stuck) one.poseAt(scene.distance)]
      ..sort((a, b) => b.tail.$2.compareTo(a.tail.$2));
    _paintStuck(canvas, camera, poses, scene.distance);
  }

  static void _paintStuck(
    Canvas canvas,
    ArcheryCamera camera,
    List<ArrowPose> poses,
    double far,
  ) {
    for (final pose in poses) {
      ArrowPaint.paintShadow(canvas, camera, pose, far, StuckArrow.shown);
    }
    for (final pose in poses) {
      ArrowPaint.paint(canvas, camera, pose, shown: StuckArrow.shown);
    }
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
    // Close to the line a narrow view has a picture of its own.
    final narrow = along < 1
        ? ((wideAt - camera.view) / (wideAt - narrowAt)).clamp(0.0, 1.0)
        : 0.0;
    if (narrow == 1) return pictures.far.paint(canvas, camera);
    if (scene.soft < 1) {
      all[n].paint(canvas, camera);
      if (next > 0) {
        all[n + 1].paint(canvas, camera, strength: next, isOver: true);
      }
      pictures.far.paint(canvas, camera, strength: narrow);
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
}
