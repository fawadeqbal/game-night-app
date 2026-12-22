import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/guards.dart';
import 'package:game_night/router/links.dart';
import 'package:game_night/router/screens.dart';
import 'package:go_router/go_router.dart';

/// The app's one router. Every screen is a child of home, so a link from
/// outside opens with home under it and Back always has somewhere to go.
final routerProvider = Provider<GoRouter>((ref) {
  final pending = ref.watch(pendingLinkProvider);
  final isInBrowser = ref.watch(servicesProvider).isInBrowser;
  final account = ValueNotifier(ref.read(accountProvider));
  ref.listen(accountProvider, (_, next) => account.value = next);
  final router = GoRouter(
    refreshListenable: account,
    redirect: (context, state) {
      final asked = state.uri.toString();
      final wanted = locationFromLink(state.uri);
      // A browser can't reach the phones around it.
      final location = isInBrowser && AppScreen.at(wanted) == AppScreen.nearby
          ? AppScreen.home.path
          : wanted;
      final guarded = redirectFor(
        location,
        account: account.value,
        pending: pending,
      );
      return guarded ?? (location == asked ? null : location);
    },
    routes: [
      GoRoute(
        path: AppScreen.home.path,
        builder: (context, state) => const GuardedScreen(AppScreen.home),
        routes: [
          for (final screen in AppScreen.values)
            if (screen != AppScreen.home) ..._routesOf(screen),
        ],
      ),
    ],
  );
  ref
    ..onDispose(router.dispose)
    ..onDispose(account.dispose);
  return router;
});

List<GoRoute> _routesOf(AppScreen screen) {
  GoRoute route(String path) => GoRoute(
    path: path,
    builder: (context, state) =>
        GuardedScreen(screen, argument: state.pathParameters['rest']),
  );
  final path = screen.path.substring(1);
  return [
    route(path),
    if (screen.argument || screen.tabs) route('$path/:rest'),
  ];
}
