import 'package:gn_design_system/src/tokens/breakpoints.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/widgets/screen_bar.dart';
import 'package:material_ui/material_ui.dart';

/// The end of any game (`.rsp`): the banner, what it paid, then the rest. The
/// way on stays in reach at the bottom. A tablet shows the two halves side by
/// side.
class ResultScaffold extends StatelessWidget {
  const ResultScaffold({
    required this.title,
    required this.onBack,
    required this.hero,
    this.strip,
    this.rewards,
    this.children = const [],
    this.dock,
    this.onRefresh,
    super.key,
  });

  final String title;
  final VoidCallback onBack;

  /// Above everything, such as the room's chat.
  final Widget? strip;

  /// A `ResultHero`.
  final Widget hero;

  /// A `RewardsCard`, when the game paid anything.
  final Widget? rewards;
  final List<Widget> children;

  /// An `ActionDock` with the rematch.
  final Widget? dock;

  final Future<void> Function()? onRefresh;

  /// `.rsp`: 600 px at most.
  static const double _maxWidth = 600;
  static const double _gap = Space.x14;

  @override
  Widget build(BuildContext context) {
    final isWide =
        children.isNotEmpty &&
        MediaQuery.sizeOf(context).width >= Breakpoints.wide;
    final top = [hero, ?rewards];
    return GamePage(
      title: title,
      onBack: onBack,
      dock: dock,
      onRefresh: onRefresh,
      maxWidth: isWide ? _maxWidth * 2 : _maxWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x12,
        children: [
          ?strip,
          if (isWide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: Space.x18,
              children: [
                Expanded(child: _column(top)),
                Expanded(child: _column(children)),
              ],
            )
          else
            _column([...top, ...children]),
        ],
      ),
    );
  }

  static Widget _column(List<Widget> children) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: _gap,
    children: children,
  );
}
