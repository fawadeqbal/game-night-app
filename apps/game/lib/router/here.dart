import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/router/app_router.dart';
import 'package:game_night/router/navigation.dart';

/// The address of the screen on top, for what stands above every screen.
final hereProvider = NotifierProvider<Here, String>(Here.new);

final class Here extends Notifier<String> {
  @override
  String build() {
    final router = ref.watch(routerProvider);
    final delegate = router.routerDelegate;
    String now() => AppNavigation(router).path.lastOrNull ?? '';
    // After the frame, because the router may say so while one is built.
    void follow() => unawaited(
      Future.microtask(() {
        if (ref.mounted) state = now();
      }),
    );
    delegate.addListener(follow);
    ref.onDispose(() => delegate.removeListener(follow));
    return now();
  }
}
