import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/features/bump/bump.dart';
import 'package:game_night/features/bump/bump_sheet.dart';
import 'package:game_night/router/app_router.dart';
import 'package:gn_design_system/gn_design_system.dart';

/// Shows a meeting of two phones over whatever screen of [child] is open.
class BumpHost extends ConsumerStatefulWidget {
  const BumpHost({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<BumpHost> createState() => _BumpHostState();
}

class _BumpHostState extends ConsumerState<BumpHost> {
  bool _isOpen = false;

  Future<void> _show() async {
    final navigator = ref
        .read(routerProvider)
        .routerDelegate
        .navigatorKey
        .currentContext;
    if (_isOpen || navigator == null) return;
    _isOpen = true;
    await showGameSheet<void>(navigator, builder: (_) => const BumpSheet());
    _isOpen = false;
    // Swiped away or tapped beside. Nothing happens when it closed by itself.
    if (mounted) ref.read(bumpProvider.notifier).close();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(bumpProvider.select((meeting) => meeting != null), (_, isOn) {
      if (isOn) unawaited(_show());
    });
    return widget.child;
  }
}
