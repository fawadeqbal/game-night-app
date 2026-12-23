import 'dart:math' as math;

import 'package:gn_design_system/src/board/page_backdrop.dart';
import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/icons/game_icon.dart';
import 'package:gn_design_system/src/theme/page_motion.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';
import 'package:gn_design_system/src/widgets/pull_to_refresh.dart';
import 'package:material_ui/material_ui.dart';

/// `.sbar`: the slim bar on every screen but home. Back arrow, title, and
/// what matters there, over a frosted strip of the felt.
class ScreenBar extends StatelessWidget {
  const ScreenBar({
    required this.title,
    required this.onBack,
    this.actions = const [],
    super.key,
  });

  final String title;
  final VoidCallback onBack;
  final List<Widget> actions;

  static const double height = 56;

  static const _line = Color(0x14FFFFFF);
  static const _pressed = Color(0x24FFFFFF);
  static const _titleShadow = Shadow(
    offset: Offset(0, 2),
    color: Color(0x2E000000),
  );

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final insets = MediaQuery.paddingOf(context);
    final startInset = Directionality.of(context) == TextDirection.ltr
        ? insets.left
        : insets.right;
    final endInset = insets.horizontal - startInset;
    double most(double a, double b, double c) => a > b
        ? (a > c ? a : c)
        : b > c
        ? b
        : c;
    return Container(
      constraints: BoxConstraints(minHeight: height + insets.top),
      padding: EdgeInsetsDirectional.fromSTEB(
        most(2, width * .04 - 14, startInset),
        insets.top + 4,
        most(12, width * .04, endInset),
        4,
      ),
      decoration: BoxDecoration(
        // The web frosts what scrolls under it. Blurring that anew in every
        // picture is the dearest thing on a screen, so nothing shows through.
        color: c.felt,
        border: const Border(bottom: BorderSide(color: _line)),
      ),
      child: Row(
        spacing: 2,
        children: [
          Pressable(
            label: MaterialLocalizations.of(context).backButtonTooltip,
            onTap: onBack,
            builder: (context, {required pressed}) => Container(
              width: 44,
              height: 44,
              // 44 px as on the web, in a 48 px target.
              margin: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: pressed ? _pressed : null,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Center(child: BackArrow()),
            ),
          ),
          Expanded(
            child: Semantics(
              header: true,
              child: _Title(
                title,
                style:
                    GameType.display(
                      (width * .06).clamp(22, 28),
                      letterSpacing: 0,
                    ).copyWith(
                      color: GameColors.onFelt,
                      height: 1.1,
                      shadows: const [_titleShadow],
                    ),
              ),
            ),
          ),
          ...actions,
        ],
      ),
    );
  }
}

/// One line of [text]. Where large text has too little room it gets smaller,
/// down to its usual size, before anything is cut.
class _Title extends StatelessWidget {
  const _Title(this.text, {required this.style});

  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final line = Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: style,
    );
    final size = style.fontSize!;
    final scale = MediaQuery.textScalerOf(context).scale(size) / size;
    if (scale <= 1) return line;
    return LayoutBuilder(
      builder: (context, room) => FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerStart,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: room.maxWidth * scale),
          child: line,
        ),
      ),
    );
  }
}

/// The web's back chevron. It points the other way in Urdu.
class BackArrow extends StatelessWidget {
  const BackArrow({this.size = 22, super.key});

  final double size;

  static const _chevron = GameIconData(stroke: 'M15 5l-7 7 7 7', width: 2.6);

  @override
  Widget build(BuildContext context) =>
      GameIcon(_chevron, size: size, color: GameColors.onFelt, flips: true);
}

/// Every screen but home and the games: the felt, a [ScreenBar], and content
/// that scrolls under it. Keeps clear of notches, gesture bars and the
/// keyboard.
class GamePage extends StatelessWidget {
  const GamePage({
    required this.title,
    required this.onBack,
    required this.child,
    this.actions = const [],
    this.centered = false,
    this.maxWidth = _widest,
    this.dock,
    this.leastHeight,
    this.onRefresh,
    super.key,
  });

  final String title;
  final VoidCallback onBack;
  final List<Widget> actions;
  final Widget child;

  /// In the middle of the screen while there is room (`.center`).
  final bool centered;

  /// How wide the content gets on tablets.
  final double maxWidth;

  /// Stays at the bottom, such as an `ActionDock`.
  final Widget? dock;

  /// Set when the content fills the screen instead of scrolling. A screen with
  /// less room than this scrolls after all.
  final double? leastHeight;

  /// Asks again for what is on the page when it is pulled down.
  final Future<void> Function()? onRefresh;

  static const double _widest = 1240;

  /// `.card.narrow` and `.card.mid`.
  static const double narrow = 480;
  static const double mid = 620;

  @override
  Widget build(BuildContext context) {
    final insets = MediaQuery.paddingOf(context);
    final side = (MediaQuery.sizeOf(context).width * .04).clamp(
      Space.x16,
      double.infinity,
    );
    final isFixed = leastHeight != null;
    final padding = EdgeInsets.fromLTRB(
      side > insets.left ? side : insets.left,
      insets.top + ScreenBar.height + Space.x12,
      side > insets.right ? side : insets.right,
      dock != null ? (isFixed ? Space.x12 : Space.x22) : insets.bottom + 72,
    );
    final content = LayoutBuilder(
      builder: (context, box) {
        final room = math.max(
          leastHeight ?? 0.0,
          box.maxHeight - padding.vertical,
        );
        // It goes on under the dock's round corners.
        final clip = dock == null ? Clip.hardEdge : Clip.none;
        final body = ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: centered || isFixed ? room : 0,
            maxHeight: isFixed ? room : double.infinity,
          ),
          child: Align(
            alignment: centered ? Alignment.center : Alignment.topCenter,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              // Scrolling then moves what is drawn already.
              child: RepaintBoundary(child: child),
            ),
          ),
        );
        return switch (onRefresh) {
          null => SingleChildScrollView(
            padding: padding,
            clipBehavior: clip,
            child: body,
          ),
          final onRefresh => PullToRefresh(
            onRefresh: onRefresh,
            top: insets.top + ScreenBar.height,
            clipBehavior: clip,
            sliver: SliverPadding(
              padding: padding,
              sliver: SliverToBoxAdapter(child: body),
            ),
          ),
        };
      },
    );
    return Scaffold(
      body: PageBackdrop(
        child: Stack(
          children: [
            Positioned.fill(
              child: PageArrival(
                child: dock == null
                    ? content
                    : Column(
                        children: [
                          Expanded(child: content),
                          Padding(
                            padding: EdgeInsets.only(
                              left: padding.left - Space.x2,
                              right: padding.right - Space.x2,
                            ),
                            child: ConstrainedBox(
                              constraints: BoxConstraints(maxWidth: maxWidth),
                              child: dock,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
            PositionedDirectional(
              top: 0,
              start: 0,
              end: 0,
              child: RepaintBoundary(
                child: ScreenBar(
                  title: title,
                  onBack: onBack,
                  actions: actions,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
