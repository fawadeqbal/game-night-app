import 'dart:math' as math;

import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:material_ui/material_ui.dart';

/// `.fbars`: how often each face of a die came up, against an even share.
class FaceBars extends StatelessWidget {
  const FaceBars({required this.shares, required this.labels, super.key});

  /// For 1 to 6, together 1.
  final List<double> shares;

  /// The same as text, such as "16.7%".
  final List<String> labels;

  static const double _height = 110;
  static const double _widest = 44;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    // Room above the tallest, and the even share always in sight.
    final top = math.max(shares.reduce(math.max), 1 / 6) * 1.15;
    return Stack(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: Space.x8,
          children: [
            for (final (at, share) in shares.indexed)
              Expanded(
                child: MergeSemantics(
                  child: Column(
                    spacing: Space.x4,
                    children: [
                      _Label('${at + 1}: ${labels[at]}', labels[at], c.muted),
                      SizedBox(
                        height: _height,
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: Container(
                            height: math.max(3, _height * share / top),
                            constraints: const BoxConstraints(
                              maxWidth: _widest,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(8),
                                bottom: Radius.circular(3),
                              ),
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [c.accent, const Color(0xFF1F9B90)],
                              ),
                            ),
                          ),
                        ),
                      ),
                      ExcludeSemantics(
                        child: Text(
                          '${at + 1}',
                          style: GameType.display(FontSizes.h3)
                              .copyWith(color: c.ink, height: 1.5),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: Column(
              children: [
                const _Label('', ' ', Color(0x00000000)),
                const SizedBox(height: Space.x4),
                SizedBox(
                  height: _height,
                  width: double.infinity,
                  child: CustomPaint(painter: _EvenLine(1 - 1 / 6 / top)),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.spoken, this.text, this.color);

  final String spoken;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Text(
    text,
    semanticsLabel: spoken,
    maxLines: 1,
    softWrap: false,
    textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.15),
    style: GameType.body(
      FontSizes.small,
      weight: GameFonts.extraBold,
    ).copyWith(color: color),
  );
}

/// The dashed line at one in six.
class _EvenLine extends CustomPainter {
  const _EvenLine(this.at);

  /// From the top, 0 to 1.
  final double at;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = GameColors.gold
      ..strokeWidth = 2;
    final y = size.height * at - 1;
    for (var x = -4.0; x < size.width + 4; x += 10) {
      canvas.drawLine(
        Offset(x, y),
        Offset(math.min(x + 6, size.width + 4), y),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_EvenLine old) => old.at != at;
}
