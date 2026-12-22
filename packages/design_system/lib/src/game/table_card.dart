import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/color/oklab.dart';
import 'package:gn_design_system/src/game/table_card_parts.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';
import 'package:material_ui/material_ui.dart';

/// A number on a [TableCard]: a small caps label over a big value.
@immutable
final class TableNumber {
  const TableNumber(this.label, this.value);

  final String label;

  /// Usually a [Text]; a row with a coin for amounts.
  final Widget value;
}

/// One table you swipe through (`.tsl`): its name, its art, the entry and
/// prize, and a status line, in the table's own two colours.
class TableCard extends StatelessWidget {
  const TableCard({
    required this.name,
    required this.light,
    required this.dark,
    required this.art,
    required this.numbers,
    this.tagline,
    this.emblem,
    this.status,
    this.current = false,
    this.grand = false,
    this.locked = false,
    this.ribbon,
    super.key,
  }) : isGame = false;

  /// A game to pick (`.gsl`) instead of a table.
  const TableCard.game({
    required this.name,
    required this.light,
    required this.dark,
    required this.art,
    required this.numbers,
    this.tagline,
    this.current = false,
    this.ribbon,
    super.key,
  }) : isGame = true,
       emblem = null,
       status = null,
       grand = false,
       locked = false;

  /// How tall a card [width] wide is, so what is under it can sit close.
  static double heightFor(
    double width,
    TextScaler text, {
    bool isGame = false,
    bool hasStatus = false,
  }) {
    final art = (width - (isGame ? 8 : 12)) / 1.6;
    final around = isGame ? 128 : 136;
    // The part of it that is words.
    const words = 72;
    return art +
        around +
        text.scale(words * 1.0) -
        words +
        (hasStatus ? 26 : 0);
  }

  final bool isGame;
  final String name;
  final String? tagline;

  /// The table's two colours (`--t1`, `--t2`).
  final Color light;
  final Color dark;

  /// A small square badge left of the name.
  final Widget? emblem;

  /// The picture, 6 px wider than the card's content on each side.
  final Widget art;

  /// Two numbers, such as the entry and the prize.
  final (TableNumber, TableNumber) numbers;

  /// A line under the numbers (players waiting, what unlocks it).
  final Widget? status;

  /// The one in the middle: a gold ring.
  final bool current;

  /// The grandest tables: a gold rim inside.
  final bool grand;

  /// Not yet open: the art and numbers fade and a lock shows.
  final bool locked;

  /// A corner ribbon such as "Popular".
  final String? ribbon;

  double get _edge => isGame ? 4 : 6;

  static const double radius = 24;
  static const ink = Color(0xFF0D0A10);
  static const deep = Color(0xFF07050A);
  static const grandRim = Color(0xFFFFD36A);
  static const clear = Color(0x00000000);

  @override
  Widget build(BuildContext context) {
    final (rim, rimWidth) = grand
        ? (grandRim, 2.0)
        : (mixOklab(light, clear, current ? .5 : .45), 1.5);
    // `filter: saturate(.35) brightness(.72)` on a locked table.
    final dim = ColorFilter.matrix([
      for (final (i, v) in DisabledLook.saturate(.35).indexed)
        i < 15 && i % 5 < 3 ? v * .72 : v,
    ]);
    Widget faded(Widget w) =>
        locked ? ColorFiltered(colorFilter: dim, child: w) : w;
    Widget inset(Widget w) => Padding(
      padding: EdgeInsets.symmetric(horizontal: 12 - _edge),
      child: w,
    );
    return CustomPaint(
      painter: OutsideShadows(
        radius: radius,
        shadows: current
            ? [
                cssShadow(0, 14, 26, const Color(0x73000000)),
                cssShadow(0, 0, 0, GameColors.gold, spread: 2.5),
              ]
            : [cssShadow(0, 12, 26, const Color(0x66000000))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: CustomPaint(
          painter: TableBackdrop(light: light, dark: dark),
          child: CustomPaint(
            painter: TableRim(rim, rimWidth),
            child: Stack(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(_edge, 14, _edge, 12),
                  child: DefaultTextStyle.merge(
                    style: const TextStyle(color: GameColors.onFelt),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 8,
                      children: [
                        inset(_Header(card: this)),
                        faded(
                          Stack(
                            children: [
                              art,
                              if (locked)
                                const Positioned(
                                  right: 10,
                                  top: 2,
                                  child: TableLock(),
                                ),
                            ],
                          ),
                        ),
                        inset(faded(_Numbers(numbers, size: isGame ? 19 : 21))),
                        if (status != null)
                          inset(
                            SizedBox(
                              height: 18,
                              child: Center(
                                child: DefaultTextStyle.merge(
                                  style: GameType.body(
                                    12,
                                    weight: GameFonts.black,
                                  ).copyWith(color: GameColors.onFelt),
                                  child: status!,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                if (ribbon != null) TableRibbon(ribbon!),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.card});

  final TableCard card;

  static const emblemEdge = Color(0x2EFFFFFF);
  static const emblemTint = Color(0x14FFFFFF);
  static const nameShadow = Shadow(
    offset: Offset(0, 2),
    color: Color(0x59000000),
  );

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: card.isGame ? 40 : 44),
      child: Row(
        spacing: 10,
        children: [
          if (card.emblem != null)
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: mixOklab(card.light, emblemTint, .3),
                border: Border.all(
                  color: emblemEdge,
                  width: 1.5,
                  strokeAlign: BorderSide.strokeAlignInside,
                ),
              ),
              child: card.emblem,
            ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              spacing: TallScript.gap(context),
              children: [
                Text(
                  card.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  // clamp(20px, 5.8vw, 23px), letter spacing .2px
                  style:
                      GameType.display(
                        (width * .058).clamp(20.0, 23.0),
                        letterSpacing: 0,
                      ).copyWith(
                        height: 1.1,
                        letterSpacing: .2,
                        color: GameColors.onFelt,
                        shadows: const [nameShadow],
                      ),
                ),
                if (card.tagline != null)
                  Text(
                    card.tagline!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style:
                        GameType.body(
                          12.5,
                          weight: GameFonts.extraBold,
                          height: 1.1,
                        ).copyWith(
                          color: mixOklab(card.light, GameColors.onFelt, .45),
                        ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// `.tsnums`: two numbers either side of a thin line.
class _Numbers extends StatelessWidget {
  const _Numbers(this.numbers, {required this.size});

  final (TableNumber, TableNumber) numbers;
  final double size;

  static const fill = Color(0x57000000);
  static const edge = Color(0x14FFFFFF);
  static const divider = Color(0x2EFFFFFF);

  @override
  Widget build(BuildContext context) {
    Widget one(TableNumber n) => Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Opacity(
            opacity: .72,
            child: Text(
              n.label.toUpperCase(),
              style: GameType.body(
                10.5,
                weight: GameFonts.black,
                height: 1.05,
              ).copyWith(letterSpacing: 1.1, color: GameColors.onFelt),
            ),
          ),
          DefaultTextStyle.merge(
            style: GameType.display(
              size,
              letterSpacing: 0,
            ).copyWith(height: 1.05, color: GameColors.onFelt),
            child: FittedBox(fit: BoxFit.scaleDown, child: n.value),
          ),
        ],
      ),
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(14),
      ),
      // An inset ring on the web, so it takes no room.
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: edge),
      ),
      child: Row(
        children: [
          one(numbers.$1),
          Container(width: 1, height: 28, color: divider),
          one(numbers.$2),
        ],
      ),
    );
  }
}
