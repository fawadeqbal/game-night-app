import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/home/invite_banner.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/surfaces.dart';
import 'package:material_ui/material_ui.dart';

/// What an [OfferRow] stands on.
enum OfferLook {
  /// `.act`, `.sti`, `.sitem`.
  card,

  /// `.gift.ready`: something free.
  gold,

  /// `.bundle`: the best offers, in the colours of the board.
  hero,
}

/// Something to buy or collect: a picture, what it is, and a button. Every
/// offer, activity and waiting reward is one of these.
class OfferRow extends StatelessWidget {
  const OfferRow({
    required this.emoji,
    required this.title,
    required this.action,
    this.count,
    this.detail,
    this.child,
    this.look = OfferLook.card,
    this.isReady = false,
    this.actionWidth,
    super.key,
  });

  final String emoji;

  /// Such as "×2", on the picture.
  final String? count;
  final String title;
  final String? detail;

  /// Under the words, such as `RewardChips`.
  final Widget? child;

  /// Null when there is nothing to do.
  final Widget? action;
  final OfferLook look;

  /// `.act.can`: a gold ring, when there is something to collect.
  final bool isReady;

  /// Of [action], when it isn't a button.
  final double? actionWidth;

  static const double _radius = 20;
  static const double _picture = 48;
  static const double _button = 104;

  /// Between the two ends of the web's gradient.
  static const _gold = Color(0xFFFFD87A);

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final (ink, quiet) = switch (look) {
      OfferLook.card => (c.ink, c.muted),
      OfferLook.gold => (GameColors.goldInk, GameColors.goldInk),
      OfferLook.hero => (GameColors.onFelt, GameColors.onFelt),
    };
    final isLarge = isLargeText(context);
    final row = Row(
      spacing: Space.x12,
      children: [
        _Picture(emoji, count: count, isPlain: look != OfferLook.card),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: TallScript.gap(context, Space.x4),
            children: [
              Text(
                title,
                style:
                    (look == OfferLook.card
                            ? GameType.body(
                                FontSizes.base,
                                weight: GameFonts.black,
                              )
                            : GameType.display(
                                FontSizes.titleL,
                                letterSpacing: 0,
                              ))
                        .copyWith(color: ink),
              ),
              if (detail case final detail?)
                Text(
                  detail,
                  style: GameType.body(
                    FontSizes.small,
                    weight: GameFonts.extraBold,
                  ).copyWith(color: quiet),
                ),
              ?child,
            ],
          ),
        ),
        if (!isLarge && action != null)
          SizedBox(width: actionWidth ?? _button, child: action),
      ],
    );
    final content = Padding(
      padding: EdgeInsets.fromLTRB(
        Space.x12,
        look == OfferLook.hero ? Space.x18 : Space.x12,
        Space.x12,
        Space.x12,
      ),
      child: isLarge && action != null
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Space.x10,
              children: [row, action!],
            )
          : row,
    );
    final radius = BorderRadius.circular(_radius);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: switch (look) {
          OfferLook.card => c.card,
          OfferLook.gold => _gold,
          OfferLook.hero => null,
        },
        borderRadius: radius,
        border: isReady
            ? Border.all(
                color: GameColors.gold,
                width: 3,
                strokeAlign: BorderSide.strokeAlignOutside,
              )
            : null,
        boxShadow: Shadows.soft,
      ),
      child: look == OfferLook.hero
          ? HeroGradient(radius: _radius, child: content)
          : content,
    );
  }
}

class _Picture extends StatelessWidget {
  const _Picture(this.emoji, {required this.isPlain, this.count});

  final String emoji;
  final String? count;

  /// Without a square behind it, on a coloured card.
  final bool isPlain;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return ExcludeSemantics(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: OfferRow._picture,
            height: OfferRow._picture,
            alignment: Alignment.center,
            decoration: isPlain
                ? null
                : BoxDecoration(
                    color: c.soft,
                    borderRadius: BorderRadius.circular(Space.x14),
                  ),
            child: Text(
              emoji,
              textScaler: TextScaler.noScaling,
              style: TextStyle(fontSize: isPlain ? 36 : 26),
            ),
          ),
          if (count case final count?)
            PositionedDirectional(end: -6, bottom: -4, child: CountTag(count)),
        ],
      ),
    );
  }
}

/// `.qty`: how many there are, on the corner of a picture.
class CountTag extends StatelessWidget {
  const CountTag(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
    decoration: BoxDecoration(
      color: GameColors.gold,
      borderRadius: BorderRadius.circular(Space.x18),
    ),
    child: Text(
      text,
      textScaler: TextScaler.noScaling,
      style: GameType.body(
        FontSizes.label,
        weight: GameFonts.black,
      ).copyWith(color: GameColors.goldInk),
    ),
  );
}
