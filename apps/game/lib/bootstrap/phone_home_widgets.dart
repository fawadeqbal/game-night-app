import 'package:flutter/services.dart';
import 'package:game_night/app/home_widgets.dart';

/// The widgets of `HomeWidgets.kt` and `HomeWidgets.swift`. A phone that has
/// none, or won't let the app reach them, is only without pictures.
final class PhoneHomeWidgets implements HomeWidgets {
  const PhoneHomeWidgets();

  static const _channel = MethodChannel('game_night/widgets');

  @override
  Future<List<PlacedWidget>> placed() async {
    try {
      final found = await _channel.invokeListMethod<Object?>('placed');
      return [
        for (final one in found ?? const <Object?>[])
          if (one is Map<Object?, Object?>) ?_read(one),
      ];
    } on PlatformException {
      return const [];
    } on MissingPluginException {
      return const [];
    }
  }

  static PlacedWidget? _read(Map<Object?, Object?> one) => switch (one) {
    {
      'key': final String key,
      'kind': final String kind,
      'width': final num width,
      'height': final num height,
      'scale': final num scale,
      'rounded': final bool isRounded,
      'plain': final bool isPlain,
      'sign': final String sign,
    } =>
      switch (HomeWidgetKind.values.asNameMap()[kind]) {
        final kind? => PlacedWidget(
          key: key,
          kind: kind,
          size: Size(width.toDouble(), height.toDouble()),
          scale: scale.toDouble(),
          isRounded: isRounded,
          isPlain: isPlain,
          sign: sign,
        ),
        null => null,
      },
    _ => null,
  };

  @override
  Future<void> show(
    PlacedWidget widget,
    List<WidgetPicture> pictures, {
    required String sign,
  }) async {
    try {
      await _channel.invokeMethod<void>('show', {
        'key': widget.key,
        'sign': sign,
        'pictures': [for (final picture in pictures) _write(picture)],
      });
    } on PlatformException {
      return;
    } on MissingPluginException {
      return;
    }
  }

  static Map<String, Object?> _write(WidgetPicture picture) => {
    'from': picture.from?.millisecondsSinceEpoch ?? 0,
    'says': picture.says,
    'location': picture.location,
    'light': picture.light,
    'dark': identical(picture.light, picture.dark) ? null : picture.dark,
    'rtl': picture.isRtl,
    'links': [
      for (final (:place, :location) in picture.links)
        {..._place(place), 'location': location},
    ],
    'clock': switch (picture.clock) {
      (:final place, :final until) => {
        ..._place(place),
        'until': until.millisecondsSinceEpoch,
      },
      null => null,
    },
    'facts': switch (picture.facts) {
      final facts? => {
        'title': facts.title,
        'detail': facts.detail,
        'share': facts.share,
        'until': facts.until?.millisecondsSinceEpoch,
      },
      null => null,
    },
  };

  static Map<String, double> _place(Rect place) => {
    'left': place.left,
    'top': place.top,
    'width': place.width,
    'height': place.height,
  };
}
