import 'package:material_ui/material_ui.dart';

/// The plain icon in tools/tokens/extract_components.py: a 16/24 rounded
/// square in the icon's colour. [size] overrides the icon theme's.
class SquareIcon extends StatelessWidget {
  const SquareIcon({this.size, super.key});

  final double? size;

  @override
  Widget build(BuildContext context) {
    final icon = IconTheme.of(context);
    final s = size ?? icon.size!;
    return SizedBox.square(
      dimension: s,
      child: Center(
        child: Container(
          width: s * 16 / 24,
          height: s * 16 / 24,
          decoration: BoxDecoration(
            color: icon.color,
            borderRadius: BorderRadius.circular(s * 3 / 24),
          ),
        ),
      ),
    );
  }
}
