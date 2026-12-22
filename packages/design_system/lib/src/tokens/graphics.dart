import 'package:flutter/widgets.dart';

/// How much this phone can draw. [isLight] leaves out what costs a slow phone
/// the most and nobody plays by: glows that never stop, moving frames and the
/// frosted glass of the top bar. The games themselves look and move the same.
class Graphics extends InheritedWidget {
  const Graphics({required this.isLight, required super.child, super.key});

  final bool isLight;

  static bool isLightOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<Graphics>()?.isLight ?? false;

  @override
  bool updateShouldNotify(Graphics old) => old.isLight != isLight;
}
