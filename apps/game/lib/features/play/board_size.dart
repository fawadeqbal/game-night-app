import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:gn_design_system/gn_design_system.dart';

/// How big a square board can be on this screen, with a line of text under it.
abstract final class BoardSize {
  /// Between the board and the line under it.
  static const double gap = 8;
  static const double _smallest = 200;

  /// What the line under the board takes.
  static double lineOf(BuildContext context) =>
      StatusPill.heightIn(context) + gap;

  static double of(BuildContext context, {double largest = double.infinity}) {
    final media = MediaQuery.of(context);
    final metrics = FrameMetrics.of(context);
    final height = metrics.boardHeight(media) - lineOf(context);
    final width = media.size.width - 2 * metrics.pad - media.padding.horizontal;
    final least = math.min(math.min(width, height), largest);
    return math.max(_smallest, least).floorToDouble();
  }
}
