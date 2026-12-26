import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/home_widgets.dart';
import 'package:game_night/app/life.dart';
import 'package:game_night/app/looks.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/phone_widgets/widget_moments.dart';
import 'package:game_night/features/phone_widgets/widget_painter.dart';
import 'package:game_night/features/phone_widgets/widget_source.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/here.dart';

/// Keeps the widgets on the phone's home screen up to date while the app is
/// open. Drawing one takes a few frames, so it waits until no game is on, and
/// draws only what changed.
class HomeWidgetsHost extends ConsumerStatefulWidget {
  const HomeWidgetsHost({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<HomeWidgetsHost> createState() => _HomeWidgetsHostState();
}

class _HomeWidgetsHostState extends ConsumerState<HomeWidgetsHost> {
  /// Another number draws all of them again, for when they look different.
  static const _version = 1;

  /// So a few changes in a row are one.
  static const _calm = Duration(milliseconds: 1500);

  static const Set<AppScreen> _games = {
    AppScreen.room,
    AppScreen.watch,
    AppScreen.cpu,
    AppScreen.offline,
    AppScreen.nearby,
    AppScreen.replay,
    AppScreen.clip,
    AppScreen.lucky,
  };

  ProviderSubscription<WidgetSource>? _source;
  Timer? _wait;
  bool _isDrawing = false;
  bool _isBehind = false;

  @override
  void initState() {
    super.initState();
    ref
      ..listenManual(placedWidgetsProvider, (_, placed) {
        _source?.close();
        _source = placed.isEmpty
            ? null
            : ref.listenManual(widgetSourceProvider, (_, _) => _soon());
        _soon();
      })
      ..listenManual(isVisibleProvider, (_, isVisible) {
        if (!isVisible) return;
        askForWidgets(ref);
        _look();
      })
      ..listenManual(hereProvider, (before, now) {
        if (_isGame(before) && !_isGame(now)) {
          askForWidgets(ref);
          _soon();
        }
      })
      ..listenManual(boardProvider, (_, _) => _soon())
      ..listenManual(modeProvider, (_, _) => _soon())
      ..listenManual(logoColorProvider, (_, _) => _soon());
    _look();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Another language.
    AppLocalizations.of(context);
    _soon();
  }

  @override
  void dispose() {
    _wait?.cancel();
    super.dispose();
  }

  static bool _isGame(String? location) =>
      location != null && _games.contains(AppScreen.at(location));

  void _look() => unawaited(ref.read(placedWidgetsProvider.notifier).look());

  void _soon() {
    if (_source == null) return;
    _wait?.cancel();
    _wait = Timer(_calm, () => unawaited(_draw()));
  }

  bool get _isFree =>
      mounted &&
      ref.read(isVisibleProvider) &&
      !_isGame(ref.read(hereProvider));

  Future<void> _draw() async {
    if (_isDrawing) {
      _isBehind = true;
      return;
    }
    _isDrawing = true;
    try {
      for (final widget in ref.read(placedWidgetsProvider)) {
        if (!_isFree) return;
        await _drawOne(widget);
      }
    } finally {
      _isDrawing = false;
      if (_isBehind && mounted) {
        _isBehind = false;
        _soon();
      }
    }
  }

  Future<void> _drawOne(PlacedWidget widget) async {
    final services = ref.read(servicesProvider);
    final moments = widgetMoments(
      widget.kind,
      ref.read(widgetSourceProvider),
      AppLocalizations.of(context),
      services.clock.now(),
    );
    if (moments.isEmpty) return;
    final look = (
      board: ref.read(boardProvider),
      mode: ref.read(modeProvider),
      logo: ref.read(logoColorProvider),
      locale: Localizations.localeOf(context),
      direction: Directionality.of(context),
    );
    final sign = [
      _version,
      look.board.name,
      look.mode.name,
      look.logo.name,
      look.locale,
      widget.size,
      widget.scale,
      for (final moment in moments) moment.sign,
    ].join('\n');
    if (!ref.read(placedWidgetsProvider.notifier).isNew(widget.key, sign)) {
      return;
    }
    final pictures = <WidgetPicture>[];
    for (final moment in moments) {
      if (!_isFree) return;
      pictures.add(await WidgetPainter.paint(widget, moment, look));
    }
    if (!mounted) return;
    await services.homeWidgets.show(widget, pictures, sign: sign);
    if (mounted) {
      ref.read(placedWidgetsProvider.notifier).shown(widget.key, sign);
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
