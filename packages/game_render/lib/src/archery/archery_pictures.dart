import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_render/src/archery/range_plate.dart';

/// The bow at one moment, in pieces, each with its place round the ring of the
/// sight for a thing one away.
typedef BowPicture = List<({Image image, Rect at})>;

/// Everything that the range is drawn from. `tools/art/archery` makes it.
final class ArcheryPictures {
  ArcheryPictures._({
    required this.plates,
    required this.soft,
    required this.far,
    required this.target,
    required this.bow,
    required this.bowGone,
  });

  /// The range from the line and from places down it, the nearest first.
  final List<RangePlate> plates;

  /// The same out of focus.
  final List<RangePlate> soft;

  /// What is behind the target, seen from the line through a narrow view.
  final RangePlate far;

  /// The target, with the small face or with the large one.
  final Image target;

  /// The bow from nothing to full draw, and without its arrow.
  final List<BowPicture> bow;
  final BowPicture bowGone;

  static const _folder = 'packages/gn_game_render/assets/archery';

  /// The eye never goes further for the short distances.
  static const _nearEnd = 34;

  /// Radians. The picture with less than this from top to bottom is the one
  /// of what is behind the target.
  static const _narrow = .6;

  static ArcheryPictures? _all;
  static Future<ArcheryPictures>? _loading;
  static bool? _isFar;

  /// Goes up whenever the pictures are let go, so that those which were still
  /// being read by then aren't kept.
  static int _turn = 0;

  /// Null until [load] is done.
  static ArcheryPictures? get ready => _all;

  /// Only what the long or the short distances need.
  static Future<ArcheryPictures> load({required bool isFar}) {
    if (_isFar != isFar) letGo();
    _isFar = isFar;
    return _loading ??= _read(isFar: isFar);
  }

  /// Gives the memory back once nobody is on the range.
  static void letGo() {
    final all = _all;
    _all = null;
    _loading = null;
    _turn++;
    if (all == null) return;
    for (final plate in [...all.plates, ...all.soft, all.far]) {
      plate.dispose();
    }
    all.target.dispose();
    for (final one in [...all.bow, all.bowGone].expand((one) => one)) {
      one.image.dispose();
    }
  }

  static Future<ArcheryPictures> _read({required bool isFar}) async {
    final turn = _turn;
    try {
      final (list, near) = await (
        // Read once a game, so there is nothing to keep it for.
        rootBundle.loadString('$_folder/archery.json', cache: false),
        rootBundle.load('$_folder/nearness.bin'),
      ).wait;
      final about = jsonDecode(list) as Map<String, Object?>;
      List<Map<String, Object?>> named(String key) => [
        for (final one in about[key]! as List<Object?>)
          one! as Map<String, Object?>,
      ];
      Future<Image> picture(String name) => readPicture('$_folder/$name.webp');
      const places = (RangePlate.columns + 1) * (RangePlate.rows + 1);
      Future<RangePlate> plate(int i, Map<String, Object?> one) async =>
          RangePlate(
            image: await picture(one['name']! as String),
            along: (one['along']! as num).toDouble(),
            view: (one['view']! as num) * math.pi / 180,
            nearness: _nearness(near, i * places, places),
          );
      Future<({Image image, Rect at})> piece(Map<String, Object?> one) async {
        final at = [
          for (final side in one['at']! as List<Object?>)
            (side! as num).toDouble(),
        ];
        return (
          image: await picture(one['name']! as String),
          at: Rect.fromLTRB(at[0], at[1], at[2], at[3]),
        );
      }

      final (plates, bows, target) = await (
        Future.wait([
          for (final (i, one) in named('plates').indexed)
            if (isFar || (one['along']! as num) < _nearEnd) plate(i, one),
        ]),
        Future.wait([
          for (final one in about['bow']! as List<Object?>)
            Future.wait([
              for (final part in one! as List<Object?>)
                piece(part! as Map<String, Object?>),
            ]),
        ]),
        picture(isFar ? 'target_large' : 'target_small'),
      ).wait;
      final wide = [
        for (final one in plates)
          if (one.view > _narrow) one,
      ]..sort((a, b) => a.along.compareTo(b.along));
      final all = ArcheryPictures._(
        plates: wide,
        soft: [
          for (final one in wide)
            RangePlate(
              image: _softened(one.image),
              along: one.along,
              view: one.view,
              nearness: one.nearness,
            ),
        ],
        far: plates.firstWhere((one) => one.view <= _narrow),
        target: target,
        // By name: 0 and up, and last the one without an arrow.
        bow: bows.sublist(0, bows.length - 1),
        bowGone: bows.last,
      );
      if (turn == _turn) _all = all;
      return all;
    } on Object {
      // The next game starts it again.
      if (turn == _turn) _loading = null;
      rethrow;
    }
  }

  static Float32List _nearness(ByteData from, int at, int count) {
    final out = Float32List(count);
    for (var i = 0; i < count; i++) {
      final root = from.getUint16((at + i) * 2, Endian.little) / 65535;
      out[i] = root * root * 2;
    }
    return out;
  }

  static Image _softened(Image image) {
    const tall = 320.0;
    final wide = (tall * image.width / image.height).roundToDouble();
    final recorder = PictureRecorder();
    Canvas(recorder).drawImageRect(
      image,
      Offset.zero & Size(image.width.toDouble(), image.height.toDouble()),
      Offset.zero & Size(wide, tall),
      Paint()
        ..filterQuality = FilterQuality.medium
        ..imageFilter = ImageFilter.blur(
          sigmaX: 2.2,
          sigmaY: 2.2,
          tileMode: TileMode.clamp,
        ),
    );
    final picture = recorder.endRecording();
    final out = picture.toImageSync(wide.toInt(), tall.toInt());
    picture.dispose();
    return out;
  }
}
