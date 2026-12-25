import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/looks/look_art.dart';
import 'package:material_ui/material_ui.dart';

/// How a die is painted (`[data-dice]`). The names are the ids in the locker.
enum DiceSkin {
  classic(_Plain(GameColors.die), GameColors.pip),
  ruby(_Plain(Color(0xFFC42A40)), Color(0xFFFFF3F0)),
  ocean(_Plain(Color(0xFF1E88C7)), Color(0xFFF0FBFF)),
  emerald(_Plain(Color(0xFF1F9D5A)), Color(0xFFF2FFF6)),
  marble(
    _Slant(
      135,
      [
        Color(0xFFFDFCFA),
        Color(0xFFE6E2DC),
        Color(0xFFFBFAF7),
        Color(0xFFD8D3CC),
        Color(0xFFF4F2EE),
      ],
      [0, .35, .55, .8, 1],
    ),
    Color(0xFF2A2A2A),
  ),
  ice(
    _Slant(
      145,
      [Color(0xFFF4FDFF), Color(0xFFBFE6F5), Color(0xFFE8F8FD)],
      [0, .5, 1],
    ),
    Color(0xFF1B5D7A),
  ),
  midnight(_Plain(Color(0xFF1C1C2E)), Color(0xFFF6E7A8)),
  candy(
    _Slant(
      135,
      [
        Color(0xFFFFD1E6),
        Color(0xFFFFD1E6),
        Color(0xFFFFFFFF),
        Color(0xFFFFFFFF),
        Color(0xFFFFD1E6),
        Color(0xFFFFD1E6),
        Color(0xFFFFFFFF),
        Color(0xFFFFFFFF),
      ],
      [0, .25, .25, .5, .5, .75, .75, 1],
    ),
    Color(0xFF7A0F45),
  ),
  neon(
    _Plain(Color(0xFF111111)),
    Color(0xFF39FF88),
    glow: [(8, Color(0xFF39FF88))],
  ),
  wood(_Grain(), Color(0xFF3A2210)),
  gold(
    _Slant(
      145,
      [Color(0xFFFFE48A), Color(0xFFE0A92C), Color(0xFFFFD35C)],
      [0, .55, 1],
    ),
    Color(0xFF5A3A08),
  ),
  galaxy(
    _Round(
      Alignment(-.4, -.5),
      [Color(0xFF7A5CFF), Color(0xFF2A1A6A), Color(0xFF0C0626)],
      [0, .55, 1],
    ),
    Color(0xFFFFFFFF),
    glow: [(6, Color(0xFFC9B8FF)), (12, Color(0xFF7A5CFF))],
  ),
  lava(
    _Round(Alignment(.4, .6), [Color(0xFF5A1200), Color(0xFF1A0806)], [0, .6]),
    Color(0xFFFF7A1A),
    glow: [(8, Color(0xFFFF7A1A)), (14, Color(0xFFFF3D00))],
  ),
  onyx(_Plain(Color(0xFF17151B)), Color(0xFFE7BB5C), isPicture: true),
  mughal(_Plain(Color(0xFFF7F3EA)), Color(0xFF1A3591), isPicture: true),
  truck(_Plain(Color(0xFFFFC415)), Color(0xFFC8142A), isPicture: true);

  const DiceSkin(
    this._fill,
    this.pip, {
    this.glow = const [],
    this.isPicture = false,
  });

  /// The one with [id]. Classic for one this version doesn't know.
  factory DiceSkin.of(String? id) => values.asNameMap()[id] ?? classic;

  final _Fill _fill;
  final Color pip;

  /// Light around the pips: how far, for a die of 92, and in what colour.
  final List<(double, Color)> glow;

  /// A premium one, whose faces are pictures. Its colours show until they are
  /// read.
  final bool isPicture;

  /// The six faces in a row.
  LookArt? get art => isPicture ? LookArt.of(name, 'dice') : null;

  /// The light round a die that shines.
  LookArt? get shine => isPicture ? LookArt.of(name, 'shine') : null;

  /// All it is drawn from that has to be loaded first.
  List<LookArt> get pictures => [?art, ?shine];

  /// The die itself, which shows at most as a hair between two faces.
  Color get body => Color.lerp(_fill.middle, const Color(0xFF000000), .08)!;

  /// The paint of a face that fills [box].
  Paint paintFor(Rect box) => _fill.paintFor(box);
}

sealed class _Fill {
  const _Fill();

  /// The colour it comes to.
  Color get middle;

  Paint paintFor(Rect box);
}

final class _Plain extends _Fill {
  const _Plain(this.color);

  final Color color;

  @override
  Color get middle => color;

  @override
  Paint paintFor(Rect box) => Paint()..color = color;
}

/// `linear-gradient(<degrees>, …)`.
final class _Slant extends _Fill {
  const _Slant(this.degrees, this.colors, this.stops);

  final double degrees;
  final List<Color> colors;
  final List<double> stops;

  @override
  Color get middle => colors[1];

  @override
  Paint paintFor(Rect box) {
    final angle = degrees * math.pi / 180;
    final way = Offset(math.sin(angle), -math.cos(angle));
    final half =
        way * (box.width * way.dx.abs() + box.height * way.dy.abs()) / 2;
    return Paint()
      ..shader = ui.Gradient.linear(
        box.center - half,
        box.center + half,
        colors,
        stops,
      );
  }
}

/// `radial-gradient(circle at …)`, to the farthest corner.
final class _Round extends _Fill {
  const _Round(this.center, this.colors, this.stops);

  final Alignment center;
  final List<Color> colors;
  final List<double> stops;

  @override
  Color get middle => colors[1];

  @override
  Paint paintFor(Rect box) {
    final from = center.withinRect(box);
    final reach = [
      box.topLeft,
      box.topRight,
      box.bottomLeft,
      box.bottomRight,
    ].map((corner) => (corner - from).distance).reduce(math.max);
    return Paint()..shader = ui.Gradient.radial(from, reach, colors, stops);
  }
}

/// Oak: `repeating-linear-gradient(100deg, …)`, three stripes over and over.
final class _Grain extends _Fill {
  const _Grain();

  static const _light = Color(0xFFC9925A);
  static const _dark = Color(0xFFB98049);
  static const _warm = Color(0xFFD3A06A);

  @override
  Color get middle => _dark;

  @override
  Paint paintFor(Rect box) {
    const angle = 100 * math.pi / 180;
    // 15 px on a die of 92.
    final way =
        Offset(math.sin(angle), -math.cos(angle)) * (box.width * 15 / 92);
    return Paint()
      ..shader = ui.Gradient.linear(
        box.topLeft,
        box.topLeft + way,
        const [_light, _light, _dark, _dark, _warm, _warm],
        const [0, .4, .4, .6, .6, 1],
        TileMode.repeated,
      );
  }
}
