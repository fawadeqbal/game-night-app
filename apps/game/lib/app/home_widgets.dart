import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// The widgets a player can put on the phone's home screen. The phone knows
/// each by its [name].
enum HomeWidgetKind { play, daily, goals, rank, cup, friends, all }

/// One on the home screen, or a few of a kind and a size.
@immutable
final class PlacedWidget {
  const PlacedWidget({
    required this.key,
    required this.kind,
    required this.size,
    this.scale = 3,
    this.isRounded = false,
    this.isPlain = false,
    this.sign = '',
  });

  /// The phone's name for it.
  final String key;
  final HomeWidgetKind kind;
  final Size size;

  /// Real pixels in one of [size].
  final double scale;

  /// The picture brings the round corners.
  final bool isRounded;

  /// On a lock screen: the phone draws it, from [WidgetFacts].
  final bool isPlain;

  /// Of what it shows now, as it was given with it.
  final String sign;
}

/// What the lock screen says.
@immutable
final class WidgetFacts {
  const WidgetFacts({
    required this.title,
    this.detail = '',
    this.share = 0,
    this.until,
  });

  final String title;
  final String detail;

  /// Of the ring around it, 0 to 1.
  final double share;

  /// Counted down to.
  final DateTime? until;
}

/// What a widget shows from a time on, until the next one.
@immutable
final class WidgetPicture {
  const WidgetPicture({
    required this.from,
    required this.says,
    required this.location,
    this.light,
    this.dark,
    this.links = const [],
    this.clock,
    this.facts,
    this.isRtl = false,
  });

  /// Null for at once.
  final DateTime? from;

  /// For someone who listens to the screen.
  final String says;

  /// Where a touch leads in the app.
  final String location;

  /// PNG files, for a phone in light and in dark. Null for a plain one.
  final Uint8List? light;
  final Uint8List? dark;

  /// Parts that lead elsewhere, as shares of the picture.
  final List<({Rect place, String location})> links;

  /// Where the phone counts down itself, from the right if [isRtl].
  final ({Rect place, DateTime until})? clock;
  final WidgetFacts? facts;
  final bool isRtl;
}

/// The phone's home screen.
abstract interface class HomeWidgets {
  Future<List<PlacedWidget>> placed();

  /// [pictures] in the order they come. [sign] is theirs.
  Future<void> show(
    PlacedWidget widget,
    List<WidgetPicture> pictures, {
    required String sign,
  });
}

/// A phone without any.
final class NoHomeWidgets implements HomeWidgets {
  const NoHomeWidgets();

  @override
  Future<List<PlacedWidget>> placed() async => const [];

  @override
  Future<void> show(
    PlacedWidget widget,
    List<WidgetPicture> pictures, {
    required String sign,
  }) async {}
}
