import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/color/oklab.dart';
import 'package:gn_design_system/src/game/die_face.dart';
import 'package:gn_design_system/src/history/history_parts.dart';
import 'package:gn_design_system/src/icons/game_icon.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';
import 'package:gn_design_system/src/widgets/surfaces.dart';
import 'package:material_ui/material_ui.dart';

/// How a line of a scorecard stands out.
enum CardTone { plain, good, bad }

/// `.rlist li`: a throw, a move or a shot on a scorecard.
class CardLine extends StatelessWidget {
  const CardLine({
    required this.steps,
    this.lead,
    this.face,
    this.value,
    this.note,
    this.tone = CardTone.plain,
    super.key,
  });

  /// What happened, with an arrow between one thing and the next.
  final List<String> steps;

  /// Its number.
  final String? lead;

  /// The face of the die, in place of [lead].
  final int? face;

  /// What it brought.
  final String? value;
  final String? note;
  final CardTone tone;

  static const double _lead = 32;
  static const double _face = 26;
  static const double _arrow = 14;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final small = GameType.body(
      FontSizes.label,
      weight: GameFonts.extraBold,
    ).copyWith(color: c.muted);
    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: Space.x10,
          vertical: Space.x8,
        ),
        decoration: BoxDecoration(
          color: switch (tone) {
            CardTone.plain => c.soft,
            CardTone.good => mixOklab(GameColors.gold, c.soft, .3),
            CardTone.bad => mixOklab(c.bad, c.soft, .14),
          },
          borderRadius: BorderRadius.circular(Radii.chip),
        ),
        child: Row(
          spacing: Space.x8,
          children: [
            if (face case final face?)
              SizedBox(
                width: _lead,
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Semantics(
                    label: '$face',
                    child: DieFace(value: face, size: _face),
                  ),
                ),
              )
            else if (lead case final lead?)
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: _lead),
                child: Text(lead, style: small),
              ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: Space.x6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      for (final (at, step) in steps.indexed) ...[
                        if (at > 0)
                          GameIcon(
                            GameIcons.chev,
                            size: _arrow,
                            color: c.muted,
                            flips: true,
                          ),
                        Text(
                          step,
                          style: GameType.body(
                            FontSizes.bodyL,
                            weight: GameFonts.black,
                          ).copyWith(color: c.ink),
                        ),
                      ],
                    ],
                  ),
                  if (note case final note?) Text(note, style: small),
                ],
              ),
            ),
            if (value case final value?)
              Text(
                value,
                style: GameType.display(FontSizes.h2).copyWith(color: c.ink),
              ),
          ],
        ),
      ),
    );
  }
}

/// `.stats`: what a player's game came to, three side by side.
class StatGrid extends StatelessWidget {
  const StatGrid(this.stats, {super.key});

  final List<Stat> stats;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final perRow = isLargeText(context) ? 2 : 3;
    Widget box(Stat stat) => MergeSemantics(
      child: Container(
        padding: const EdgeInsets.all(Space.x10),
        decoration: BoxDecoration(
          color: stat.isBest ? mixOklab(GameColors.gold, c.soft, .3) : c.soft,
          borderRadius: BorderRadius.circular(Radii.chip),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              stat.value,
              style: GameType.display(FontSizes.h2).copyWith(color: c.ink),
            ),
            Text(
              stat.label,
              style: GameType.body(
                FontSizes.small,
                weight: GameFonts.extraBold,
              ).copyWith(color: c.muted),
            ),
          ],
        ),
      ),
    );
    return Column(
      spacing: Space.x8,
      children: [
        for (var at = 0; at < stats.length; at += perRow)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Space.x8,
              children: [
                for (var i = at; i < at + perRow; i++)
                  Expanded(
                    child: i < stats.length
                        ? box(stats[i])
                        : const SizedBox.shrink(),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

/// A player to pick on a scorecard.
typedef CardPlayer<T> = ({T id, Widget avatar, String name, String score});

/// `.pctabs`: whose game to look at.
class PlayerTabs<T> extends StatelessWidget {
  const PlayerTabs({
    required this.players,
    required this.value,
    required this.onChanged,
    super.key,
  });

  final List<CardPlayer<T>> players;
  final T value;
  final ValueChanged<T> onChanged;

  static const double _height = 52;
  static const double _widest = 220;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      child: Row(
        spacing: Space.x8,
        children: [
          for (final player in players)
            Semantics(
              selected: player.id == value,
              child: Pressable(
                label: '${player.name}, ${player.score}',
                onTap: () => onChanged(player.id),
                builder: (context, {required pressed}) {
                  final isOn = player.id == value;
                  final ink = isOn ? c.ink : GameColors.onFelt;
                  return Container(
                    constraints: const BoxConstraints(
                      minHeight: _height,
                      maxWidth: _widest,
                    ),
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      Space.x8,
                      Space.x6,
                      Space.x16,
                      Space.x6,
                    ),
                    decoration: BoxDecoration(
                      color: isOn ? c.card : c.shade.withValues(alpha: .45),
                      borderRadius: BorderRadius.circular(Radii.pill),
                      border: Border.all(
                        color: isOn ? GameColors.gold : const Color(0x24FFFFFF),
                        width: 2,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: Space.x8,
                      children: [
                        player.avatar,
                        Flexible(
                          child: Text(
                            player.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GameType.body(
                              FontSizes.bodyL,
                              weight: GameFonts.black,
                            ).copyWith(color: ink),
                          ),
                        ),
                        Text(
                          player.score,
                          style: GameType.display(FontSizes.h2)
                              .copyWith(color: ink),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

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
