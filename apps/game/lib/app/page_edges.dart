import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Keeps what is around the app in the colour of the board and the mode.
class PageEdges extends ConsumerStatefulWidget {
  const PageEdges({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<PageEdges> createState() => _PageEdgesState();
}

class _PageEdgesState extends ConsumerState<PageEdges> {
  Color? _painted;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final felt = GameColors.of(context).felt;
    if (felt == _painted) return;
    _painted = felt;
    ref.read(servicesProvider).paintEdges?.call(felt);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
