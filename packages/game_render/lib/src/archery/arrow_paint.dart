import 'dart:math' as math;
import 'dart:ui';

import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_render/src/archery/archery_camera.dart';
import 'package:gn_game_render/src/archery/soft_strip.dart';

/// An arrow as it is in the air or in the target.
typedef ArrowPose = ({
  /// The end with the nock.
  Spot tail,

  /// Where it points, one metre long.
  Spot way,

  /// How far it has turned round itself, in radians.
  double spin,

  /// Whose it is, for the colour of its vanes.
  int seat,
});

Spot _plus(Spot a, Spot b, [double much = 1]) =>
    (a.$1 + b.$1 * much, a.$2 + b.$2 * much, a.$3 + b.$3 * much);

Spot _cross(Spot a, Spot b) => (
  a.$2 * b.$3 - a.$3 * b.$2,
  a.$3 * b.$1 - a.$1 * b.$3,
  a.$1 * b.$2 - a.$2 * b.$1,
);

double _dot(Spot a, Spot b) => a.$1 * b.$1 + a.$2 * b.$2 + a.$3 * b.$3;

Spot _unit(Spot a) {
  final length = math.sqrt(_dot(a, a));
  return (a.$1 / length, a.$2 / length, a.$3 / length);
}

/// Draws arrows as solid things in the light of the range.
abstract final class ArrowPaint {
  /// Where the light comes from. The pictures were made with the same sun.
  static const Spot sun = (-.661, -.516, .545);

  static const length = .735;

  /// Half as thick as the shaft. A little more than real, so that it can be
  /// seen on a phone.
  static const _thick = .0045;
  static const _vaneFrom = .030;

  /// How far a vane stands out along its length.
  static const _vane = [
    (0.0, .0),
    (.003, .0078),
    (.008, .0115),
    (.015, .0128),
    (.025, .0112),
    (.038, .0074),
    (.050, .0034),
    (.060, .0),
  ];

  /// How long the steel point is.
  static const _point = .045;

  /// Draws [arrow] from its nock to [shown] metres along it.
  static void paint(
    Canvas canvas,
    ArcheryCamera camera,
    ArrowPose arrow, {
    double shown = length,
  }) {
    final way = arrow.way;
    final side = _unit(_cross(way, const (0, 0, 1)));
    final up = _cross(side, way);
    Spot round(double angle) =>
        _plus(_plus((0, 0, 0), side, math.cos(angle)), up, math.sin(angle));
    Spot along(double at) => _plus(arrow.tail, way, at);

    final vanes = [
      for (var i = 0; i < 3; i++)
        (i, round(arrow.spin + i * 2 * math.pi / 3 + math.pi / 2)),
    ];
    // Away from the eye first, then the shaft, then toward the eye.
    final toEye = (
      camera.at.$1 - arrow.tail.$1,
      camera.at.$2 - arrow.tail.$2,
      camera.at.$3 - arrow.tail.$3,
    );
    void vane((int, Spot) one) =>
        _paintVane(canvas, camera, along, way, one.$2, one.$1, arrow.seat);
    for (final one in vanes) {
      if (_dot(one.$2, toEye) <= 0) vane(one);
    }
    _paintShaft(canvas, camera, along, side, up, shown, arrow.seat);
    for (final one in vanes) {
      if (_dot(one.$2, toEye) > 0) vane(one);
    }
    _paintNock(canvas, camera, along, round(arrow.spin), arrow.seat);
  }

  static double _wide(ArcheryCamera camera, Spot spot, double metres) =>
      metres /
      math.max(camera.depth(spot), ArcheryCamera.nearest) *
      camera.scale;

  static void _paintShaft(
    Canvas canvas,
    ArcheryCamera camera,
    Spot Function(double) along,
    Spot side,
    Spot up,
    double shown,
    int seat,
  ) {
    final hasPoint = shown >= length;
    final end = hasPoint ? shown - _point : shown;
    // Only what is ahead of the eye, when it flies past it.
    final deep = camera.depth(along(0));
    final deeper = camera.depth(along(end));
    if (deeper <= ArcheryCamera.nearest) return;
    final begin = deep >= ArcheryCamera.nearest
        ? 0.0
        : end * (ArcheryCamera.nearest - deep) / (deeper - deep);
    final a = along(begin);
    final b = along(end);
    final from = camera.show(a);
    final to = camera.show(b);
    final way = to - from;
    final long = way.distance;
    if (long < .01) return;
    final square = Offset(-way.dy, way.dx) / long;
    final wideA = math.max(_wide(camera, a, _thick), .55);
    final wideB = math.max(_wide(camera, b, _thick), .45);
    final middle = Offset.lerp(from, to, .5)!;
    final wide = math.max(wideA, wideB);
    // The light is on the left and over it.
    final lit = square.dx + square.dy > 0 ? -1.0 : 1.0;
    Shader round(List<Color> colors) => Gradient.linear(
      middle + square * (wide * lit),
      middle - square * (wide * lit),
      colors,
      const [0, .24, .5, 1],
    );
    if (hasPoint) {
      final tip = camera.show(along(shown));
      final wideTip = math.max(_wide(camera, along(shown), _thick * .2), .2);
      canvas.drawPath(
        Path()..addPolygon([
          to + square * wideB,
          tip + square * wideTip,
          tip - square * wideTip,
          to - square * wideB,
        ], true),
        Paint()
          ..shader = round(const [
            ArcheryColors.steel,
            ArcheryColors.steelShine,
            ArcheryColors.steel,
            ArcheryColors.shaft,
          ]),
      );
    }
    canvas.drawPath(
      Path()..addPolygon([
        from + square * wideA,
        to + square * wideB,
        to - square * wideB,
        from - square * wideA,
      ], true),
      Paint()
        ..shader = round(const [
          ArcheryColors.shaft,
          ArcheryColors.shaftShine,
          ArcheryColors.shaft,
          ArcheryColors.shaftDark,
        ]),
    );
    // A band in the colour of whose arrow it is.
    final c = along(.105);
    final d = along(.135);
    if (camera.depth(c) < ArcheryCamera.nearest) return;
    final wideC = math.max(_wide(camera, c, _thick * 1.06), .55);
    final band = Path()
      ..addPolygon([
        camera.show(c) + square * wideC,
        camera.show(d) + square * wideC,
        camera.show(d) - square * wideC,
        camera.show(c) - square * wideC,
      ], true);
    canvas.drawPath(
      band,
      Paint()
        ..shader = Gradient.linear(
          camera.show(c) + square * (wideC * lit),
          camera.show(c) - square * (wideC * lit),
          [
            ArcheryColors.vanes[seat % 4],
            Color.lerp(
              ArcheryColors.vanes[seat % 4],
              ArcheryColors.shaftDark,
              .65,
            )!,
          ],
        ),
    );
  }

  static void _paintVane(
    Canvas canvas,
    ArcheryCamera camera,
    Spot Function(double) along,
    Spot way,
    Spot out,
    int number,
    int seat,
  ) {
    if (camera.depth(along(0)) < ArcheryCamera.nearest) return;
    final edge = [
      for (final (at, tall) in _vane)
        camera.show(_plus(along(_vaneFrom + at), out, _thick * .8 + tall)),
    ];
    final foot = [
      for (final (at, _) in _vane)
        camera.show(_plus(along(_vaneFrom + at), out, _thick * .8)),
    ];
    final light = _dot(_cross(way, out), sun);
    final body = number == 0
        ? ArcheryColors.cockVane
        : ArcheryColors.vanes[seat % 4];
    final color = Color.lerp(
      body,
      ArcheryColors.shaftDark,
      (.62 - light.abs() * .75).clamp(0, .55),
    )!;
    StripLine line(double up, Color color) => (
      at: [
        for (final (i, high) in edge.indexed) Offset.lerp(foot[i], high, up)!,
      ],
      colors: List.filled(edge.length, color),
    );
    SoftStrip.paint(canvas, [
      line(1, Color.lerp(color, ArcheryColors.nockShine, .22)!),
      line(.45, color),
      line(0, Color.lerp(color, ArcheryColors.shaftDark, .42)!),
    ]);
  }

  static void _paintNock(
    Canvas canvas,
    ArcheryCamera camera,
    Spot Function(double) along,
    Spot across,
    int seat,
  ) {
    final a = along(-.004);
    if (camera.depth(a) < ArcheryCamera.nearest) return;
    final from = camera.show(a);
    final to = camera.show(along(.022));
    final wide = math.max(_wide(camera, a, _thick * .98), .7);
    final color = ArcheryColors.nocks[seat % 4];
    final dark = Color.lerp(color, ArcheryColors.shaftDark, .45)!;
    canvas.drawLine(
      from,
      to,
      Paint()
        ..color = Color.lerp(color, ArcheryColors.shaftDark, .22)!
        ..strokeWidth = wide * 2,
    );
    // Its end, round and with the slot for the string.
    canvas.drawCircle(
      from,
      wide,
      Paint()
        ..shader = Gradient.radial(
          from + Offset(-wide * .4, -wide * .45),
          wide * 1.9,
          [Color.lerp(color, ArcheryColors.nockShine, .4)!, color, dark],
          const [0, .45, 1],
        ),
    );
    if (wide < 2) return;
    final slot = camera.show(_plus(along(-.004), across, _thick)) - from;
    canvas.drawLine(
      from - slot,
      from + slot,
      Paint()
        ..color = dark
        ..strokeWidth = wide * .42,
    );
  }

  /// The dark line that an arrow in the face throws on it. [face] is how far
  /// down the range that is.
  static void paintShadow(
    Canvas canvas,
    ArcheryCamera camera,
    ArrowPose arrow,
    double face,
    double shown,
  ) {
    Spot thrown(Spot from) {
      final long = (face - from.$2) / -sun.$2;
      return (from.$1 - sun.$1 * long, face, from.$3 - sun.$3 * long);
    }

    final tip = _plus(arrow.tail, arrow.way, shown);
    final a = camera.show(thrown(tip));
    final b = camera.show(thrown(arrow.tail));
    final wide = math.max(_wide(camera, tip, _thick * 2), .8);
    // A wide faint line with a narrow one on it: soft without a blur, which
    // is slow on a phone.
    for (final (much, dark) in const [(1.7, .22), (.9, .38)]) {
      canvas.drawLine(
        a,
        b,
        Paint()
          ..shader = Gradient.linear(a, b, [
            ArcheryColors.shadow.withValues(alpha: dark),
            ArcheryColors.shadow.withValues(alpha: dark * .28),
          ])
          ..strokeWidth = wide * much
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  /// Bits of straw that jump out where an arrow went in, [since] seconds after.
  static void paintBits(
    Canvas canvas,
    ArcheryCamera camera,
    ArrowPose arrow,
    double shown,
    double since,
  ) {
    const gone = .55;
    if (since <= 0 || since >= gone) return;
    final from = _plus(arrow.tail, arrow.way, shown);
    final paint = Paint()
      ..strokeCap = StrokeCap.round
      ..color = ArcheryColors.straw.withValues(alpha: (1 - since / gone) * .95);
    for (var n = 0; n < 14; n++) {
      // Everywhere round the arrow, and each at a speed of its own.
      final angle = n * 2.4 + arrow.spin;
      final quick = .35 + (n * 37 % 11) / 11 * .9;
      final x = math.cos(angle) * quick * since;
      final z = (math.sin(angle) * quick + .5) * since - 4.9 * since * since;
      final at = _plus(from, (x, -quick * .5 * since, z));
      final turn = angle + since * (9 + n);
      final long = .006 + n % 4 * .003;
      paint.strokeWidth = math.max(_wide(camera, at, .0016), .8);
      canvas.drawLine(
        camera.show(at),
        camera.show(
          _plus(at, (math.cos(turn) * long, 0, math.sin(turn) * long)),
        ),
        paint,
      );
    }
  }
}
