import 'package:flutter/widgets.dart';
import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/game/table_card_parts.dart';
import 'package:gn_design_system/src/game/table_scene.dart';
import 'package:gn_design_system/src/tokens/typography.dart';

/// A number on a [TableCard], and what it says.
@immutable
final class TableNumber {
  const TableNumber(this.label, this.value);

  final String label;

  /// Usually a [Text]; a row with a coin for amounts.
  final Widget value;
}

/// One table or game you swipe through: its picture with its name above, what
/// it is about in the middle and the smaller facts in a pill at the bottom.
///
/// All of its picture is one image, and nothing on it is blurred or see-through
/// as a whole, so it costs little to move.
class TableCard extends StatelessWidget {
  /// A coin table, with its [prize] on the table and the [entry] under it.
  TableCard({
    required this.name,
    required this.scene,
    required this.light,
    required this.dark,
    required TableNumber entry,
    required TableNumber this.prize,
    this.tagline,
    this.status,
    this.current = false,
    this.grand = false,
    this.locked = false,
    this.ribbon,
    super.key,
  }) : facts = [entry];

  /// A game to pick, with two [numbers] about it.
  TableCard.game({
    required this.name,
    required this.scene,
    required this.light,
    required this.dark,
    required (TableNumber, TableNumber) numbers,
    this.tagline,
    this.current = false,
    this.ribbon,
    super.key,
  }) : facts = [numbers.$1, numbers.$2],
       prize = null,
       status = null,
       grand = false,
       locked = false;

  /// It is laid out at this size and then made as wide as there is room for.
  static const size = Size(346, 410);

  static double heightFor(double width) => width / size.aspectRatio;

  final String name;
  final String? tagline;
  final TableScene scene;

  /// The table's two colours, until its picture is there.
  final Color light;
  final Color dark;

  /// In the pill at the bottom.
  final List<TableNumber> facts;

  /// Large in the middle.
  final TableNumber? prize;

  /// A line at the bottom (players waiting, what unlocks it).
  final Widget? status;

  /// The one in the middle: a gold ring.
  final bool current;

  /// The grandest tables: a gold rim, wherever they are.
  final bool grand;

  /// Not yet open: the picture is dark and a lock shows.
  final bool locked;

  /// A corner ribbon such as "Popular".
  final String? ribbon;

  static const double radius = 28;
  static const ink = Color(0xFF0D0A10);
  static const deep = Color(0xFF07050A);
  static const grandRim = Color(0xFFFFD36A);
  static const clear = Color(0x00000000);

  /// Larger letters than these leave no room for the picture.
  static const double _mostText = 1.3;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: size.aspectRatio,
    child: FittedBox(
      child: SizedBox.fromSize(
        size: size,
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: _mostText,
          child: CustomPaint(
            painter: ScenePainter(
              scene.art,
              light: light,
              dark: dark,
              isDimmed: locked,
            ),
            foregroundPainter: current
                ? const CardRim(GameColors.gold, 3)
                : grand
                ? const CardRim(grandRim, 2)
                : const CardRim(CardRim.plain, 1.5),
            child: DefaultTextStyle.merge(
              style: const TextStyle(color: GameColors.onFelt),
              child: Stack(
                children: [
                  Positioned(
                    left: 16,
                    right: 16,
                    top: 14,
                    child: CardName(name, tagline: tagline),
                  ),
                  if (prize case final prize?)
                    Positioned(
                      left: 94,
                      right: 94,
                      top: 156,
                      height: 116,
                      child: CardPrize(prize),
                    ),
                  Positioned(
                    left: 14,
                    right: 14,
                    bottom: status == null ? 22 : 35,
                    child: Center(child: CardFacts(facts)),
                  ),
                  if (status case final status?)
                    Positioned(
                      left: 14,
                      right: 14,
                      bottom: 10,
                      height: 20,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: DefaultTextStyle.merge(
                          style: GameType.body(
                            FontSizes.label,
                            weight: GameFonts.black,
                          ).copyWith(color: GameColors.onFelt),
                          // A row with a flexible text needs a width.
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: size.width * 1.5,
                            ),
                            child: status,
                          ),
                        ),
                      ),
                    ),
                  if (locked)
                    const Positioned(right: 14, top: 74, child: TableLock()),
                  if (ribbon case final ribbon?)
                    Positioned.fill(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(radius),
                        child: Stack(children: [TableRibbon(ribbon)]),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
