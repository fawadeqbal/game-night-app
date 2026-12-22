import 'package:flutter/widgets.dart';
import 'package:gn_design_system/src/looks/dice_skin.dart';

/// The dice the player chose, for every picture of dice under it: the art of
/// Double six and the dice that roll while something loads.
class WornDice extends InheritedWidget {
  const WornDice({required this.skin, required super.child, super.key});

  final DiceSkin skin;

  static DiceSkin of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<WornDice>()?.skin ??
      DiceSkin.classic;

  @override
  bool updateShouldNotify(WornDice old) => old.skin != skin;
}
