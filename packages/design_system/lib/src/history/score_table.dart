import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/color/oklab.dart';
import 'package:gn_design_system/src/history/score_card.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:material_ui/material_ui.dart';

/// `.matrix`: what everyone made of each round, side by side. It scrolls
/// sideways when it has to.
class ScoreTable extends StatelessWidget {
  const ScoreTable({
    required this.corner,
    required this.players,
    required this.rows,
    required this.totals,
    super.key,
  });

  /// What the rows are, such as "Roll".
  final String corner;
  final List<(Widget avatar, String name)> players;
  final List<(String name, List<(String, CardTone)> cells)> rows;
  final List<(String name, List<String> cells)> totals;

  static const double _column = 76;
  static const double _widestName = 110;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final side = TextStyle(color: c.muted);
    final body = GameType.body(
      FontSizes.bodyL,
      weight: GameFonts.extraBold,
    ).copyWith(color: c.ink);
    Widget cell(Widget child) => Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.x6,
        vertical: Space.x8,
      ),
      child: child,
    );
    Widget name(String text) => cell(Text(text, style: side));
    Widget center(Widget child) => cell(Center(child: child));
    final line = BoxDecoration(
      border: Border(bottom: BorderSide(color: c.line)),
    );
    return DefaultTextStyle.merge(
      style: body,
      child: LayoutBuilder(
        builder: (context, box) => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: RepaintBoundary(
            child: ConstrainedBox(
              constraints: BoxConstraints(minWidth: box.maxWidth),
              child: Table(
                defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                defaultColumnWidth: const MaxColumnWidth(
                  FixedColumnWidth(_column),
                  IntrinsicColumnWidth(flex: 1),
                ),
                columnWidths: const {0: IntrinsicColumnWidth()},
                children: [
                  TableRow(
                    decoration: line,
                    children: [
                      name(corner),
                      for (final (avatar, name) in players)
                        center(
                          Column(
                            spacing: Space.x4,
                            children: [
                              ExcludeSemantics(child: avatar),
                              ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: _widestName,
                                ),
                                child: Text(
                                  name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                  for (final (label, cells) in rows)
                    TableRow(
                      decoration: line,
                      children: [
                        name(label),
                        for (final (text, tone) in cells)
                          center(_Cell(text, tone)),
                      ],
                    ),
                  for (final (label, cells) in totals)
                    TableRow(
                      decoration: line,
                      children: [
                        name(label),
                        for (final text in cells)
                          center(
                            Text(text, style: GameType.display(FontSizes.h2)),
                          ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// `.leg`: what the colours in a [ScoreTable] mean.
class ToneLegend extends StatelessWidget {
  const ToneLegend(this.meanings, {super.key});

  final Map<CardTone, String> meanings;

  static const double _swatch = 20;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return Wrap(
      spacing: Space.x14,
      runSpacing: Space.x6,
      children: [
        for (final MapEntry(key: tone, value: meaning) in meanings.entries)
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: Space.x6,
            children: [
              Container(
                width: _swatch,
                height: _swatch,
                decoration: BoxDecoration(
                  color: _cellColor(c, tone),
                  borderRadius: BorderRadius.circular(Radii.buttonSmall / 2),
                ),
              ),
              Flexible(
                child: Text(
                  meaning,
                  style: GameType.body(
                    FontSizes.label,
                    weight: GameFonts.bold,
                  ).copyWith(color: c.muted),
                ),
              ),
            ],
          ),
      ],
    );
  }
}

Color _cellColor(GameColors c, CardTone tone) => switch (tone) {
  CardTone.plain => c.card,
  CardTone.good => mixOklab(GameColors.gold, c.card, .5),
  CardTone.bad => mixOklab(c.bad, c.card, .14),
};

class _Cell extends StatelessWidget {
  const _Cell(this.text, this.tone);

  final String text;
  final CardTone tone;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    if (tone == CardTone.plain) return Text(text);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.x10,
        vertical: Space.x2,
      ),
      decoration: BoxDecoration(
        color: _cellColor(c, tone),
        borderRadius: BorderRadius.circular(Radii.buttonSmall),
      ),
      child: Text(text),
    );
  }
}
