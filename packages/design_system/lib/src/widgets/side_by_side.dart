import 'package:gn_design_system/src/tokens/breakpoints.dart';
import 'package:material_ui/material_ui.dart';

/// `.grid2`: two cards of a page, beside each other where there is room.
class SideBySide extends StatelessWidget {
  const SideBySide(this.first, this.second, {super.key});

  final Widget first;
  final Widget second;

  static const double _gap = 20;

  @override
  Widget build(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= Breakpoints.wide
      ? Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: _gap,
          children: [
            Expanded(flex: 6, child: first),
            Expanded(flex: 5, child: second),
          ],
        )
      : Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: _gap,
          children: [first, second],
        );
}
