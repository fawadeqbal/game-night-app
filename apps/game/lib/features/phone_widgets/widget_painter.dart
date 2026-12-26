import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:game_night/app/home_widgets.dart';
import 'package:game_night/features/phone_widgets/widget_moment.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:material_ui/material_ui.dart';

/// How the app looks now, for pictures that have to look the same.
typedef WidgetLook = ({
  Board board,
  ThemeMode mode,
  LogoColor logo,
  Locale locale,
  TextDirection direction,
});

/// Draws widgets for the phone's home screen, off the screen.
abstract final class WidgetPainter {
  /// How much longer than it was made for a widget may be one way. Beyond
  /// this there is room around it.
  static const _stretch = 1.35;

  /// A home screen takes only so many bytes for one widget.
  static const _mostPixels = 1400000.0;

  static PhoneWidgetSize sizeOf(PlacedWidget widget) => switch (widget.kind) {
    HomeWidgetKind.all => PhoneWidgetSize.big,
    HomeWidgetKind.goals || HomeWidgetKind.friends => PhoneWidgetSize.wide,
    _ when widget.size.aspectRatio > 1.5 => PhoneWidgetSize.wide,
    _ => PhoneWidgetSize.small,
  };

  /// The size it is laid out in.
  static Size roomFor(PlacedWidget widget) {
    final Size(:width, :height) = sizeOf(widget).size;
    final scale = min(widget.size.width / width, widget.size.height / height);
    return Size(
      (widget.size.width / scale).clamp(width, width * _stretch),
      (widget.size.height / scale).clamp(height, height * _stretch),
    );
  }

  static Future<WidgetPicture> paint(
    PlacedWidget widget,
    WidgetMoment moment,
    WidgetLook look,
  ) async {
    if (widget.isPlain) {
      return WidgetPicture(
        from: moment.from,
        says: moment.says,
        location: moment.location,
        facts: moment.facts,
        isRtl: look.direction == TextDirection.rtl,
      );
    }
    final modes = switch (look.mode) {
      ThemeMode.system => [Brightness.light, Brightness.dark],
      ThemeMode.light => [Brightness.light],
      ThemeMode.dark => [Brightness.dark],
    };
    final drawn = [
      for (final mode in modes) await _draw(widget, moment, look, mode),
    ];
    final spots = drawn.first.spots;
    return WidgetPicture(
      from: moment.from,
      says: moment.says,
      location: moment.location,
      light: drawn.first.png,
      dark: drawn.last.png,
      links: [
        for (final (spot, place) in spots)
          if (spot.location case final location?)
            (place: place, location: location),
      ],
      clock: [
        for (final (spot, place) in spots)
          if (spot.until case final until?) (place: place, until: until),
      ].firstOrNull,
      facts: moment.facts,
      isRtl: look.direction == TextDirection.rtl,
    );
  }

  static Future<({Uint8List png, List<(RenderPhoneWidgetSpot, Rect)> spots})>
  _draw(
    PlacedWidget widget,
    WidgetMoment moment,
    WidgetLook look,
    Brightness mode,
  ) async {
    final size = roomFor(widget);
    final fit = min(
      widget.size.width / size.width,
      widget.size.height / size.height,
    );
    final scale = min(
      fit * widget.scale,
      sqrt(_mostPixels / (size.width * size.height)),
    );
    final canvas = _Canvas(
      size,
      MediaQuery(
        data: MediaQueryData(
          size: size,
          platformBrightness: mode,
          disableAnimations: true,
        ),
        child: Localizations(
          locale: look.locale,
          delegates: const [
            DefaultMaterialLocalizations.delegate,
            DefaultWidgetsLocalizations.delegate,
          ],
          child: Directionality(
            textDirection: look.direction,
            child: Theme(
              data: GameTheme.build(look.board, mode),
              child: WornLogo(
                color: look.logo,
                child: Material(
                  type: MaterialType.transparency,
                  child: TickerMode(
                    enabled: false,
                    child: moment.face(
                      sizeOf(widget),
                      isRounded: widget.isRounded,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    try {
      return (png: await canvas.png(scale), spots: canvas.spots);
    } finally {
      canvas.dispose();
    }
  }
}

/// A screen of its own that nobody sees.
final class _Canvas {
  _Canvas(Size size, Widget child) {
    final view = RenderView(
      view: ui.PlatformDispatcher.instance.views.first,
      configuration: ViewConfiguration(
        logicalConstraints: BoxConstraints.tight(size),
        physicalConstraints: BoxConstraints.tight(size),
      ),
      child: _boundary,
    );
    _pipeline.rootNode = view;
    view.prepareInitialFrame();
    _root = RenderObjectToWidgetAdapter<RenderBox>(
      container: _boundary,
      child: child,
    ).attachToRenderTree(_owner);
    _owner
      ..buildScope(_root)
      ..finalizeTree();
    _pipeline
      ..flushLayout()
      ..flushCompositingBits()
      ..flushPaint();
  }

  final _boundary = RenderRepaintBoundary();
  final _pipeline = PipelineOwner();
  final _focus = FocusManager();
  late final _owner = BuildOwner(focusManager: _focus, onBuildScheduled: () {});
  late final RenderObjectToWidgetElement<RenderBox> _root;

  List<(RenderPhoneWidgetSpot, Rect)> get spots =>
      PhoneWidgetSpots.of(_boundary);

  Future<Uint8List> png(double scale) async {
    final image = await _boundary.toImage(pixelRatio: scale);
    try {
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      return bytes!.buffer.asUint8List();
    } finally {
      image.dispose();
    }
  }

  void dispose() {
    RenderObjectToWidgetAdapter<RenderBox>(container: _boundary)
        .attachToRenderTree(_owner, _root);
    _owner
      ..buildScope(_root)
      ..finalizeTree();
    _pipeline.rootNode = null;
    _pipeline.dispose();
    // It tells its listeners on the next frame, like the app's own.
    SchedulerBinding.instance.addPostFrameCallback((_) => _focus.dispose());
  }
}
