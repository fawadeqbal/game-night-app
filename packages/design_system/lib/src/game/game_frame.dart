import 'dart:math' as math;

import 'package:gn_design_system/src/board/page_backdrop.dart';
import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/game/frame_metrics.dart';
import 'package:gn_design_system/src/game/sideways.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/inset_highlight.dart';
import 'package:material_ui/material_ui.dart';

/// One frame for every game screen (`.gs.gf` in css/frame.css). From the
/// top: the [bar], a row of [chips], the [players], the [room] strip, the
/// [board] with everything left, and the [hud]. Every row but the board
/// has a fixed height, so the board keeps its size for the whole match.
///
/// A game with something beside its board lies [Sideways] with the phone.
class GameFrame extends StatelessWidget {
  const GameFrame({
    required this.bar,
    required this.board,
    required this.hud,
    this.chips,
    this.players,
    this.room,
    this.beside = 0,
    this.background = const PageBackdrop(),
    super.key,
  });

  final Widget bar;
  final Widget? chips;
  final Widget? players;
  final Widget? room;
  final Widget board;

  /// How wide what stands at each side of the board is. For that the board
  /// takes the padding at the sides too.
  final double beside;
  final Widget hud;

  /// Behind everything; some games bring their own.
  final Widget background;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final m = FrameMetrics.of(context);
    final pad = media.padding;
    final side = beside > 0 ? 0.0 : m.pad;
    final sideways = beside > 0 ? Sideways.of(context, beside: beside) : null;
    Widget row(double height, Widget child, {double top = 0}) => Padding(
      padding: EdgeInsets.fromLTRB(m.pad, top, m.pad, m.rowGap),
      child: SizedBox(height: height, child: child),
    );
    return Stack(
      children: [
        Positioned.fill(child: background),
        Positioned.fill(
          child: DefaultTextStyle.merge(
            style: GameType.body(16).copyWith(color: GameColors.onFelt),
            child: Padding(
              padding: EdgeInsets.only(
                top: pad.top,
                left: pad.left,
                right: pad.right,
              ),
              child: sideways != null
                  ? _lying(sideways, m, pad.bottom)
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        bar,
                        if (chips != null) row(m.chips, chips!, top: 2),
                        if (players != null) row(m.players, players!),
                        if (room != null) row(m.room, room!),
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(
                              side,
                              0,
                              side,
                              FrameMetrics.underBoard,
                            ),
                            child: board,
                          ),
                        ),
                        hud,
                      ],
                    ),
            ),
          ),
        ),
      ],
    );
  }

  /// Everything in its place while the phone lies on its side.
  Widget _lying(Sideways sideways, FrameMetrics m, double bottom) {
    const gap = Sideways.gap;
    Widget row(double height, Widget child) => Padding(
      padding: EdgeInsets.only(bottom: m.rowGap),
      child: SizedBox(height: height, child: child),
    );
    return Stack(
      children: [
        Positioned(
          left: m.pad,
          top: gap,
          bottom: bottom + gap,
          width: sideways.panel,
          child: FramePanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                row(m.bar, bar),
                if (chips != null) row(m.chips, chips!),
                if (players != null)
                  Expanded(
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: players,
                    ),
                  ),
              ],
            ),
          ),
        ),
        Positioned(
          right: m.pad,
          top: gap,
          bottom: bottom + gap,
          width: sideways.panel,
          child: FramePanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (room != null) row(m.room, room!),
                const Spacer(),
                SizedBox(height: Sideways.hud, child: hud),
              ],
            ),
          ),
        ),
        // On to the right edge, because the board brings its line along.
        Positioned(
          left: sideways.cellLeft,
          right: 0,
          top: gap,
          bottom: bottom + gap,
          child: board,
        ),
      ],
    );
  }
}

/// The bottom bar (`.gs.gf .hud`): what you have on the [left], the one
/// thing to do in the [center], scores and game buttons on the [right].
/// In a [FramePanel] it is a card, with the center under the other two.
class GameHud extends StatelessWidget {
  const GameHud({this.left, this.center, this.right, super.key})
    : _whole = null;

  /// With one thing from side to side.
  const GameHud.whole(Widget this._whole, {super.key})
    : left = null,
      center = null,
      right = null;

  final Widget? left;
  final Widget? center;
  final Widget? right;
  final Widget? _whole;

  static const double radius = 22;
  static const shine = Color(0x1AFFFFFF);
  static final lift = cssShadow(0, -8, 22, const Color(0x40000000));

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final m = FrameMetrics.of(context);
    final bottom = FrameMetrics.hudBottom(media);
    final c = GameColors.of(context);
    if (FramePanel.isRound(context)) return _card(c);
    return DecoratedBox(
      decoration: BoxDecoration(
        // color-mix(in srgb, shade 70%, transparent)
        color: c.shade.withValues(alpha: c.shade.a * .7),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(radius)),
        boxShadow: [lift],
      ),
      child: Container(
        height: m.hud + bottom,
        padding: EdgeInsets.fromLTRB(
          math.max(m.pad, media.padding.left),
          8,
          math.max(m.pad, media.padding.right),
          bottom,
        ),
        // Under what is in the bar: a die that stands out of it would have the
        // line across its face, and look like glass.
        decoration: const InsetShine(
          radius: radius,
          color: shine,
          topOnly: true,
        ),
        child:
            _whole ??
            CustomMultiChildLayout(
              delegate: _HudPlaces(
                Directionality.of(context),
                // The button's tap box reaches past what is drawn.
                overhang: (HitTarget.button - m.hudButton) / 2,
              ),
              children: [
                LayoutId(
                  id: _HudPlace.left,
                  child: FittedBox(fit: BoxFit.scaleDown, child: left),
                ),
                LayoutId(
                  id: _HudPlace.center,
                  child: center ?? const SizedBox.shrink(),
                ),
                LayoutId(
                  id: _HudPlace.right,
                  child: right ?? const SizedBox.shrink(),
                ),
              ],
            ),
      ),
    );
  }

  Widget _card(GameColors c) => Container(
    padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
    decoration: BoxDecoration(
      color: c.shade.withValues(alpha: c.shade.a * .7),
      borderRadius: BorderRadius.circular(radius),
    ),
    foregroundDecoration: const InsetShine(
      radius: radius,
      color: shine,
      topOnly: true,
    ),
    child:
        _whole ??
        Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            SizedBox(
              height: HitTarget.button,
              child: Row(
                children: [
                  if (left case final left?)
                    Flexible(
                      child: FittedBox(fit: BoxFit.scaleDown, child: left),
                    ),
                  const Spacer(),
                  ?right,
                ],
              ),
            ),
            Flexible(child: center ?? const SizedBox.shrink()),
          ],
        ),
  );
}

enum _HudPlace { left, center, right }

/// The center stays in the middle, and what is on the left gets smaller when
/// it is too wide. Only buttons on the right can push the center aside.
class _HudPlaces extends MultiChildLayoutDelegate {
  _HudPlaces(this.direction, {required this.overhang});

  final TextDirection direction;

  /// How far what is on the right reaches past the edge.
  final double overhang;

  static const double _gap = 8;
  static const double _leastLeft = 48;

  @override
  void performLayout(Size size) {
    final Size(:width, :height) = size;
    Size lay(_HudPlace id, double most, {double over = 0}) => layoutChild(
      id,
      BoxConstraints.loose(Size(math.max(0, most), height + 2 * over)),
    );
    void put(_HudPlace id, Size child, double at) => positionChild(
      id,
      Offset(
        direction == TextDirection.ltr ? at : width - at - child.width,
        (height - child.height) / 2,
      ),
    );
    final right = lay(_HudPlace.right, width);
    final rightAt = width + overhang - right.width;
    final end = right.width > 0 ? rightAt - _gap : width;
    final center = lay(
      _HudPlace.center,
      end - _leastLeft - _gap,
      over: FrameMetrics.hudOver,
    );
    final at = math.min((width - center.width) / 2, end - center.width);
    final left = lay(_HudPlace.left, at - _gap);
    put(_HudPlace.left, left, 0);
    put(_HudPlace.center, center, at);
    put(_HudPlace.right, right, rightAt);
  }

  @override
  bool shouldRelayout(_HudPlaces old) =>
      old.direction != direction || old.overhang != overhang;
}

/// Buttons across the whole of a [GameHud]: beside each other, the main one
/// twice as wide, or in a [FramePanel] under each other.
class HudActions extends StatelessWidget {
  const HudActions(this.actions, {super.key});

  final List<({Widget button, bool isMain})> actions;

  @override
  Widget build(BuildContext context) {
    final isNarrow = FramePanel.isRound(context);
    return Flex(
      direction: isNarrow ? Axis.vertical : Axis.horizontal,
      crossAxisAlignment: isNarrow
          ? CrossAxisAlignment.stretch
          : CrossAxisAlignment.center,
      spacing: isNarrow ? Space.x6 : Space.x10,
      children: [
        for (final (:button, :isMain) in actions)
          Expanded(flex: isMain && !isNarrow ? 2 : 1, child: button),
      ],
    );
  }
}
