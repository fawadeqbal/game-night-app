import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/results/crown.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:material_ui/material_ui.dart';

/// One round of a [Bracket].
typedef BracketRound = ({String title, List<Widget> matches});

/// `.bracket`: every round of a knockout beside the next, joined by lines. It
/// opens at the round that is [now].
class Bracket extends StatefulWidget {
  const Bracket({
    required this.rounds,
    required this.championTitle,
    required this.champion,
    required this.now,
    super.key,
  });

  /// Each has half the matches of the one before.
  final List<BracketRound> rounds;
  final String championTitle;

  /// Null until there is one.
  final String? champion;

  /// From 0. Null when nothing is being played.
  final int? now;

  @override
  State<Bracket> createState() => _BracketState();
}

class _BracketState extends State<Bracket> {
  static const double _column = 218;
  static const double _gap = 28;
  static const double _last = 150;

  ScrollController? _scroll;

  @override
  void dispose() {
    _scroll?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final width = MediaQuery.textScalerOf(context)
        .scale(_column)
        .clamp(_column, _column * 1.4);
    final scroll = _scroll ??= ScrollController(
      initialScrollOffset: (widget.now ?? 0) * (width + _gap),
    );
    return SingleChildScrollView(
      controller: scroll,
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: Space.x16),
      child: RepaintBoundary(
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: _gap,
            children: [
              for (final (at, round) in widget.rounds.indexed)
                SizedBox(
                  width: width,
                  child: _Column(
                    title: round.title,
                    isNow: at == widget.now,
                    children: [
                      for (final (slot, match) in round.matches.indexed)
                        _slot(
                          c,
                          match,
                          comesFrom: at > 0,
                          turns: round.matches.length == 1
                              ? 0
                              : slot.isEven
                              ? 1
                              : -1,
                        ),
                    ],
                  ),
                ),
              SizedBox(
                width: _last,
                child: _Column(
                  title: widget.championTitle,
                  isNow: false,
                  children: [
                    _slot(c, _Champion(widget.champion), comesFrom: true),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _slot(
    GameColors c,
    Widget child, {
    required bool comesFrom,
    int? turns,
  }) => CustomPaint(
    painter: _LinesPainter(
      color: c.muted.withValues(alpha: .45),
      comesFrom: comesFrom,
      turns: turns,
      isRtl: Directionality.of(context) == TextDirection.rtl,
    ),
    child: Center(
      child: Padding(
        padding: const EdgeInsets.only(top: Space.x3, bottom: Space.x12),
        child: child,
      ),
    ),
  );
}

class _Column extends StatelessWidget {
  const _Column({
    required this.title,
    required this.isNow,
    required this.children,
  });

  final String title;
  final bool isNow;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: Space.x8,
            vertical: Space.x4,
          ),
          decoration: BoxDecoration(
            color: isNow ? GameColors.gold : c.soft,
            borderRadius: BorderRadius.circular(Radii.pill),
          ),
          child: Semantics(
            header: true,
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: GameType.display(
                FontSizes.titleL,
                letterSpacing: 0,
              ).copyWith(color: isNow ? GameColors.goldInk : c.muted),
            ),
          ),
        ),
        for (final child in children) Expanded(child: child),
      ],
    );
  }
}

/// The lines into and out of a match, halfway into the gaps beside it.
class _LinesPainter extends CustomPainter {
  const _LinesPainter({
    required this.color,
    required this.comesFrom,
    required this.turns,
    required this.isRtl,
  });

  final Color color;
  final bool comesFrom;

  /// To the other match of its pair: 1 is down, -1 up, and 0 straight on.
  /// Null when nothing comes after.
  final int? turns;
  final bool isRtl;

  static const double _half = 14;

  @override
  void paint(Canvas canvas, Size size) {
    if (isRtl) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    final middle = size.height / 2;
    final path = Path();
    if (comesFrom) {
      path
        ..moveTo(-_half, middle)
        ..lineTo(0, middle);
    }
    if (turns case final turns?) {
      path
        ..moveTo(size.width, middle)
        ..lineTo(size.width + _half, middle)
        ..lineTo(size.width + _half, middle + turns * middle);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(_LinesPainter old) =>
      old.color != color ||
      old.comesFrom != comesFrom ||
      old.turns != turns ||
      old.isRtl != isRtl;
}

/// `.bchamp`: the place of the champion.
class _Champion extends StatelessWidget {
  const _Champion(this.name);

  final String? name;

  static const _light = Color(0xFFFFE39A);

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final isKnown = name != null;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: Space.x8,
        vertical: Space.x12,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: isKnown
            ? const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [_light, GameColors.gold],
              )
            : null,
        border: isKnown ? null : Border.all(color: c.line, width: 2),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: Space.x4,
        children: [
          Opacity(
            opacity: isKnown ? 1 : .35,
            child: const CustomPaint(
              size: Size(56, 40),
              painter: CrownPainter(),
            ),
          ),
          Text(
            name ?? '?',
            textAlign: TextAlign.center,
            style: GameType.body(
              FontSizes.base,
              weight: GameFonts.black,
            ).copyWith(color: isKnown ? GameColors.goldInk : c.muted),
          ),
        ],
      ),
    );
  }
}
