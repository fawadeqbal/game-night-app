import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:go_router/go_router.dart';

/// Moves between screens, with one rule: Back walks up to home, and the path
/// never holds a screen twice. Opening one that is already on the path steps
/// back to it, so Back can't bounce between two screens.
final class AppNavigation {
  const AppNavigation(this._router);

  static AppNavigation of(BuildContext context) =>
      AppNavigation(GoRouter.of(context));

  final GoRouter _router;

  RouteMatchList get _stack => _router.routerDelegate.currentConfiguration;

  /// The addresses from the first screen to this one.
  List<String> get path => [
    for (final match in _stack.matches)
      match is ImperativeRouteMatch
          ? match.matches.uri.toString()
          : match.matchedLocation,
  ];

  /// Opens [location] on top of this screen, or steps back to it.
  void open(String location) {
    _closeSheets();
    final path = this.path;
    final key = AppScreen.keyOf(location);
    final at = path.indexWhere((l) => AppScreen.keyOf(l) == key);
    if (at < 0) return unawaited(_router.push(location));
    _backTo(at);
    if (path[at] != location) _show(location);
  }

  /// Swaps this screen for [location]: a step that is done, or an address that
  /// turned out to be another screen. When the new one looks the same at first,
  /// [isSeamless] leaves out the motion between them.
  void replace(String location, {bool isSeamless = false}) {
    _closeSheets();
    final key = AppScreen.keyOf(location);
    final onPath = path
        .take(path.length - 1)
        .any((l) => AppScreen.keyOf(l) == key);
    if (onPath) return open(location);
    if (isSeamless || key == AppScreen.keyOf(path.last)) return _show(location);
    location == AppScreen.home.path
        ? _router.go(location)
        : unawaited(_router.pushReplacement<void>(location));
  }

  /// One step back. A screen that was opened by a link goes home.
  void back() {
    if (_router.canPop()) return _router.pop();
    home();
  }

  /// Back to the first screen, such as after leaving a game.
  void home() {
    _closeSheets();
    _router.go(AppScreen.home.path);
  }

  /// Changes the address of the page that is open, without a new page.
  void _show(String location) => location == AppScreen.home.path
      ? _router.go(location)
      : unawaited(_router.replace<void>(location));

  void _backTo(int index) {
    var stack = _stack;
    if (index == stack.matches.length - 1) return;
    while (stack.matches.length > index + 1) {
      stack = stack.remove(stack.matches.last);
    }
    _router.restore(stack);
  }

  /// A sheet belongs to the screen under it, so it goes before another opens.
  void _closeSheets() => _router.routerDelegate.navigatorKey.currentState
      ?.popUntil((route) => route.settings is Page);
}
