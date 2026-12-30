import 'dart:math' as math;

import 'package:gn_design_system/src/tokens/breakpoints.dart';
import 'package:material_ui/material_ui.dart';

/// The game frame's fixed row heights and sizes (`.gs.gf` in
/// css/frame.css), which step with the screen height so the board keeps
/// all the room that is left.
@immutable
final class FrameMetrics {
  const FrameMetrics._({
    required this.bar,
    required this.chips,
    required this.players,
    required this.room,
    required this.hud,
    required this.barButton,
    required this.ring,
    required this.nameSize,
    required this.lineSize,
    required this.rowGap,
    required this.pad,
    required this.titleSize,
    required this.subtitleSize,
    required this.roll,
    required this.rollFont,
    required this.rollIcon,
    required this.hudButton,
  });

  /// The metrics for the screen [context] is on. The rows that hold text
  /// grow with the player's text size, and the board gives up the room.
  factory FrameMetrics.of(BuildContext context) {
    final m = FrameMetrics._forSize(MediaQuery.sizeOf(context));
    final scale = MediaQuery.textScalerOf(context).scale(100) / 100;
    if (scale <= 1) return m;
    return FrameMetrics._(
      bar: m.bar * (1 + (scale - 1) * .8),
      chips: m.chips * scale,
      players: m.players * (1 + (scale - 1) * .7),
      room: m.room * scale,
      hud: m.hud,
      barButton: m.barButton,
      ring: m.ring,
      nameSize: m.nameSize,
      lineSize: m.lineSize,
      rowGap: m.rowGap,
      pad: m.pad,
      titleSize: m.titleSize,
      subtitleSize: m.subtitleSize,
      roll: m.roll,
      rollFont: m.rollFont,
      rollIcon: m.rollIcon,
      hudButton: m.hudButton,
    );
  }

  factory FrameMetrics._forSize(Size size) {
    final pad = size.width <= Breakpoints.small ? 10.0 : 12.0;
    final h = size.height;
    if (h <= Breakpoints.frameTiny) {
      return FrameMetrics._(
        // 44 on the web, too low for a 48 px tap box.
        bar: 48,
        chips: 24,
        players: 44,
        room: 34,
        hud: 58,
        barButton: 38,
        ring: 36,
        nameSize: 13,
        lineSize: 11,
        rowGap: 6,
        pad: pad,
        titleSize: 17,
        subtitleSize: 11,
        roll: const Size(150, 48),
        rollFont: 24,
        rollIcon: 27,
        hudButton: 36,
      );
    }
    if (h <= Breakpoints.frameShort) {
      return FrameMetrics._(
        bar: 48,
        chips: 26,
        players: 50,
        room: 38,
        hud: 64,
        barButton: 40,
        ring: 40,
        nameSize: 14,
        lineSize: 12,
        rowGap: 6,
        pad: pad,
        titleSize: 19,
        subtitleSize: 11.5,
        roll: const Size(164, 54),
        rollFont: 26,
        rollIcon: 30,
        hudButton: 40,
      );
    }
    if (h >= Breakpoints.frameTall) {
      return FrameMetrics._(
        bar: 56,
        chips: 30,
        players: 62,
        room: 44,
        hud: 74,
        barButton: 42,
        ring: 48,
        nameSize: 15,
        lineSize: 12,
        rowGap: 8,
        pad: pad,
        titleSize: 19,
        subtitleSize: 11.5,
        roll: const Size(188, 62),
        rollFont: 30,
        rollIcon: 34,
        hudButton: 40,
      );
    }
    return FrameMetrics._(
      bar: 52,
      chips: 28,
      players: 56,
      room: 40,
      hud: 70,
      barButton: 42,
      ring: 44,
      nameSize: 14,
      lineSize: 12,
      rowGap: 8,
      pad: pad,
      titleSize: 19,
      subtitleSize: 11.5,
      roll: const Size(174, 58),
      rollFont: 28,
      rollIcon: 32,
      hudButton: 40,
    );
  }

  /// How high the board can be on this screen, between the rows and the
  /// bottom bar.
  double boardHeight(MediaQueryData media) =>
      media.size.height -
      media.padding.top -
      bar -
      (2 + chips + rowGap) -
      (players + rowGap) -
      (room + rowGap) -
      underBoard -
      hud -
      hudBottom(media);

  /// The space between the board and the bottom bar.
  static const double underBoard = 8;

  /// What the bottom bar keeps free under its buttons.
  static double hudBottom(MediaQueryData media) =>
      math.max(10, media.padding.bottom);

  /// Row heights: the bar, the chips row, the players, the room strip and
  /// the bottom bar (before the safe area).
  final double bar;
  final double chips;
  final double players;
  final double room;
  final double hud;

  /// The bar's square buttons.
  final double barButton;

  /// A player card's ring, name and second line, with two players.
  final double ring;
  final double nameSize;
  final double lineSize;

  /// The space under the chips, players and room rows.
  final double rowGap;

  /// Space at the frame's sides.
  final double pad;

  final double titleSize;
  final double subtitleSize;

  /// How far something in the middle of the bottom bar may reach over what the
  /// bar keeps free, at the top and at the bottom.
  static const double hudOver = 5;

  /// How high what is in the middle can be with that.
  double get hudCenter => hud - 8 + 2 * hudOver;

  /// How high the Roll button is with a clock round it and its own edge under
  /// it. The three of them fill the bar.
  double get timedRoll => hudCenter - 19;

  /// The wide Roll button and its text and icon.
  final Size roll;
  final double rollFont;
  final double rollIcon;

  /// The bottom bar's buttons.
  final double hudButton;
}
