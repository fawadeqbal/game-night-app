import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/economy/gift_box.dart';
import 'package:gn_design_system/src/economy/offer_row.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';
import 'package:material_ui/material_ui.dart';

/// `.bxo`, `.boxc`: a lucky box to buy or open, in its own colours.
class BoxTile extends StatelessWidget {
  const BoxTile({
    required this.kind,
    required this.name,
    required this.insideLabel,
    required this.insideSpoken,
    required this.onInside,
    required this.action,
    this.count,
    this.note,
    super.key,
  });

  final GiftBoxKind kind;
  final String name;

  /// Such as "×5".
  final String? count;
  final String? note;

  /// "What's inside", and the same with [name] to read out.
  final String insideLabel;
  final String insideSpoken;
  final VoidCallback onInside;

  /// To buy or open it.
  final Widget action;

  static const double _radius = 20;
  static const double _box = 64;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(_radius),
      gradient: LinearGradient(
        begin: const Alignment(-.34, -1),
        end: const Alignment(.34, 1),
        colors: kind.card,
      ),
      boxShadow: Shadows.soft,
    ),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(
        Space.x12,
        Space.x14,
        Space.x12,
        Space.x4,
      ),
      child: Column(
        spacing: Space.x4,
        children: [
          ExcludeSemantics(
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                GiftBox(size: _box, kind: kind),
                if (count case final count?)
                  PositionedDirectional(
                    end: -8,
                    bottom: -2,
                    child: CountTag(count),
                  ),
              ],
            ),
          ),
          Text(
            name,
            textAlign: TextAlign.center,
            style: GameType.display(
              FontSizes.h3,
              letterSpacing: 0,
            ).copyWith(color: GameColors.onFelt),
          ),
          Expanded(
            child: Text(
              note ?? '',
              textAlign: TextAlign.center,
              style: GameType.body(
                FontSizes.label,
                weight: GameFonts.extraBold,
              ).copyWith(color: GameColors.onFelt),
            ),
          ),
          SizedBox(width: double.infinity, child: action),
          Pressable(
            label: insideSpoken,
            onTap: onInside,
            builder: (context, {required pressed}) => ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: HitTarget.button,
                minWidth: HitTarget.button,
              ),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: Text(
                  insideLabel,
                  textAlign: TextAlign.center,
                  style:
                      GameType.body(
                        FontSizes.small,
                        weight: GameFonts.extraBold,
                      ).copyWith(
                        color: GameColors.onFelt,
                        decoration: TextDecoration.underline,
                        decorationColor: GameColors.onFelt,
                      ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
