import 'package:gn_design_system/gn_design_system.dart';
import 'package:material_ui/material_ui.dart';

/// [children] in a centred column on the table's felt, for pieces that have
/// no background of their own.
class OnFelt extends StatelessWidget {
  const OnFelt({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      const Positioned.fill(child: Felt()),
      Center(
        child: Padding(
          padding: const EdgeInsets.all(Space.x16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: Space.x16,
            children: children,
          ),
        ),
      ),
    ],
  );
}
