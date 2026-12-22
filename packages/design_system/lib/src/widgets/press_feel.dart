import 'package:flutter/widgets.dart';

/// What happens at every tap on a button under it, such as a small sound.
class PressFeel extends InheritedWidget {
  const PressFeel({required this.onPress, required super.child, super.key});

  final VoidCallback onPress;

  static void tell(BuildContext context) =>
      context.getInheritedWidgetOfExactType<PressFeel>()?.onPress();

  @override
  bool updateShouldNotify(PressFeel old) => false;
}
