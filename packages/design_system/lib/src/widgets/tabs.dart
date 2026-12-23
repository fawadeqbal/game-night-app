import 'dart:async';

import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/tokens/motion.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/count_badge.dart';
import 'package:gn_design_system/src/widgets/menu_tiles.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';
import 'package:gn_design_system/src/widgets/surfaces.dart';
import 'package:material_ui/material_ui.dart';

/// `.tabs.gtabs`: tabs on the felt, a few in a row.
class GameTabs<T> extends StatelessWidget {
  const GameTabs({
    required this.tabs,
    required this.value,
    required this.onChanged,
    this.columns = 2,
    this.counts = const {},
    super.key,
  });

  final Map<T, String> tabs;
  final T value;
  final ValueChanged<T> onChanged;
  final int columns;

  /// How much waits behind some of them. None is not shown.
  final Map<T, int> counts;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: MenuTile.fill,
      borderRadius: BorderRadius.circular(Radii.button),
    ),
    child: Padding(
      padding: const EdgeInsets.all(Space.x4),
      child: TileGrid(
        // Large words would break in the middle.
        columns: columns > 2 && isLargeText(context) ? 1 : columns,
        gap: 0,
        children: [
          for (final MapEntry(:key, value: name) in tabs.entries)
            _Tab(
              name,
              isOn: key == value,
              onTap: () => key == value ? null : onChanged(key),
              height: 42,
              radius: 11,
              size: FontSizes.bodyL,
              count: counts[key] ?? 0,
              isAlert: true,
            ),
        ],
      ),
    ),
  );
}

/// `.pills3`: a few short choices on the felt, side by side.
class FeltPills<T> extends StatelessWidget {
  const FeltPills({
    required this.options,
    required this.value,
    required this.onChanged,
    super.key,
  });

  final Map<T, String> options;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final pills = [
      for (final MapEntry(:key, value: name) in options.entries)
        _Tab(
          name,
          isOn: key == value,
          onTap: () => key == value ? null : onChanged(key),
          height: 38,
          radius: Radii.pill,
          size: FontSizes.body,
          fill: const Color(0x1FFFFFFF),
        ),
    ];
    // Equal parts of a line would break large words in the middle.
    return isLargeText(context)
        ? Wrap(
            spacing: Space.x6,
            runSpacing: Space.x6,
            children: [for (final pill in pills) IntrinsicWidth(child: pill)],
          )
        : Row(
            spacing: Space.x6,
            children: [for (final pill in pills) Expanded(child: pill)],
          );
  }
}

/// `.seamo`: as many choices as there are on one line, which scrolls sideways
/// to the one that is on.
class ScrollPills<T> extends StatefulWidget {
  const ScrollPills({
    required this.options,
    required this.value,
    required this.onChanged,
    this.counts = const {},
    super.key,
  });

  final Map<T, String> options;
  final T value;
  final ValueChanged<T> onChanged;

  /// How much there is behind some of them, such as open rooms. None is not
  /// shown.
  final Map<T, int> counts;

  @override
  State<ScrollPills<T>> createState() => _ScrollPillsState<T>();
}

class _ScrollPillsState<T> extends State<ScrollPills<T>> {
  final _on = GlobalKey();

  @override
  void initState() {
    super.initState();
    _show();
  }

  @override
  void didUpdateWidget(ScrollPills<T> old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value) _show();
  }

  void _show() => WidgetsBinding.instance.addPostFrameCallback((_) {
    final on = _on.currentContext;
    if (on == null || !on.mounted) return;
    unawaited(
      Scrollable.of(on).position.ensureVisible(
        on.findRenderObject()!,
        alignment: .5,
        duration: Motion.of(on).fade,
      ),
    );
  });

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    clipBehavior: Clip.none,
    child: RepaintBoundary(
      child: Row(
        spacing: Space.x6,
        children: [
          for (final MapEntry(:key, value: name) in widget.options.entries)
            IntrinsicWidth(
              key: key == widget.value ? _on : null,
              child: _Tab(
                name,
                isOn: key == widget.value,
                onTap: () => key == widget.value ? null : widget.onChanged(key),
                height: 38,
                radius: Radii.pill,
                size: FontSizes.bodyL,
                side: Space.x14,
                count: widget.counts[key] ?? 0,
                fill: const Color(0x1FFFFFFF),
              ),
            ),
        ],
      ),
    ),
  );
}

class _Tab extends StatelessWidget {
  const _Tab(
    this.name, {
    required this.isOn,
    required this.onTap,
    required this.height,
    required this.radius,
    required this.size,
    this.side = Space.x6,
    this.count = 0,
    this.isAlert = false,
    this.fill,
  });

  final String name;
  final bool isOn;
  final VoidCallback onTap;
  final double height;
  final double radius;
  final double size;

  /// Left and right of [name].
  final double side;
  final int count;

  /// [count] is something to do, not something that goes on.
  final bool isAlert;
  final Color? fill;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return Semantics(
      selected: isOn,
      child: Pressable(
        label: count > 0 ? '$name, $count' : name,
        onTap: onTap,
        builder: (context, {required pressed}) => ConstrainedBox(
          constraints: const BoxConstraints(minHeight: HitTarget.button),
          child: Center(
            child: Container(
              width: double.infinity,
              constraints: BoxConstraints(minHeight: height),
              padding: EdgeInsets.symmetric(
                horizontal: side,
                vertical: Space.x4,
              ),
              decoration: BoxDecoration(
                color: isOn
                    ? c.accent
                    : pressed
                    ? const Color(0x2EFFFFFF)
                    : fill,
                borderRadius: BorderRadius.circular(radius),
              ),
              child: Center(
                heightFactor: 1,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: Space.x6,
                  children: [
                    Flexible(
                      child: Text(
                        name,
                        textAlign: TextAlign.center,
                        style: GameType.body(size, weight: GameFonts.extraBold)
                            .copyWith(
                              color: isOn ? c.accentInk : GameColors.onFelt,
                            ),
                      ),
                    ),
                    if (count > 0)
                      isAlert
                          ? CountBadge(count: count, size: 18)
                          : CountBadge.live(count: count),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
