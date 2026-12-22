import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/color/oklab.dart';
import 'package:gn_design_system/src/tokens/motion.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/currency_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Which wallet chip: coins or gems, on the felt or on a light card.
enum AmountChipKind {
  /// `.coins` on the felt: dark see-through pill, white number.
  coins,

  /// `.coins.gems` on the felt.
  gems,

  /// `.coinsl .coins` (shop, rewards): gold pill.
  coinsOnLight,

  /// `.coinsl .gems`: ice-blue pill.
  gemsOnLight,
}

/// A coin or gem balance (`.coins` on the web): icon and a short number.
class AmountChip extends StatelessWidget {
  const AmountChip({
    required this.amount,
    this.kind = AmountChipKind.coins,
    this.isSmall = false,
    super.key,
  });

  final int amount;
  final AmountChipKind kind;

  /// In a game's row of chips, which sets its height.
  final bool isSmall;

  static const _onFelt = Color(0x47000000);
  static const _gemFill = Color(0xFFBFF0FF);
  static const _gemInk = Color(0xFF0B3C50);

  @override
  Widget build(BuildContext context) {
    final (fill, ink) = switch (kind) {
      AmountChipKind.coins ||
      AmountChipKind.gems => (_onFelt, GameColors.onFelt),
      AmountChipKind.coinsOnLight => (GameColors.gold, GameColors.goldInk),
      AmountChipKind.gemsOnLight => (_gemFill, _gemInk),
    };
    final gem =
        kind == AmountChipKind.gems || kind == AmountChipKind.gemsOnLight;
    return Semantics(
      label: '$amount ${gem ? 'gems' : 'coins'}',
      excludeSemantics: true,
      child: Container(
        padding: isSmall
            ? const EdgeInsets.fromLTRB(4, 0, 10, 0)
            : const EdgeInsets.fromLTRB(8, 6, 12, 6),
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(Radii.pill),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 5,
          children: [
            if (gem) const GemIcon() else const CoinIcon(),
            Text(
              formatShort(amount),
              style: GameType.display(
                isSmall ? FontSizes.body : FontSizes.titleL,
                letterSpacing: 0,
              ).copyWith(color: ink, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}

/// `.gq`: something about the game in its row of chips, with a small [picture]
/// of what it is about.
class GameChip extends StatelessWidget {
  const GameChip({
    required this.text,
    this.picture,
    this.isUrgent = false,
    super.key,
  });

  final String text;
  final Widget? picture;

  /// Something has to be done about it now.
  final bool isUrgent;

  static const _urgent = Color(0x8CC81E24);

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8),
    decoration: BoxDecoration(
      color: isUrgent ? _urgent : AmountChip._onFelt,
      borderRadius: BorderRadius.circular(Radii.pill),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 5,
      children: [
        ?picture,
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GameType.body(
              FontSizes.small,
              weight: GameFonts.black,
            ).copyWith(color: GameColors.onFelt),
          ),
        ),
      ],
    ),
  );
}

/// The XP bar (`.xp`): a rounded track with a filled share that grows.
class XpBar extends StatelessWidget {
  const XpBar({
    required this.progress,
    this.gold = false,
    this.height = 8,
    this.maxWidth = 220,
    super.key,
  }) : _isOnCard = false;

  /// On a light card, as wide as it can be (`.rkinfo .xp`).
  const XpBar.onCard({required this.progress, super.key})
    : gold = false,
      height = 10,
      maxWidth = double.infinity,
      _isOnCard = true;

  /// 0 to 1.
  final double progress;

  /// The gold fill used on the menu hero (`.mhero .xp i`).
  final bool gold;
  final double height;
  final double maxWidth;
  final bool _isOnCard;

  static const track = Color(0x2EFFFFFF);
  static const _goldTrack = Color(0x47000000);
  static const _mint = Color(0xFF8FF0E6);
  static const _white = Color(0xFFFFFFFF);
  static const grow = Duration(milliseconds: 800);

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final colors = gold
        ? [GameColors.gold, mixOklab(GameColors.gold, _white, .65)]
        : [c.accent, if (_isOnCard) c.accent else _mint];
    final radius = BorderRadius.circular(9);
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: SizedBox(
        height: height,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: _isOnCard
                ? c.line
                : gold
                ? _goldTrack
                : track,
            borderRadius: radius,
          ),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: progress.clamp(0, 1)),
              duration: Motion.of(context).isReduced ? Duration.zero : grow,
              builder: (context, share, _) => FractionallySizedBox(
                widthFactor: share,
                heightFactor: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: radius,
                    gradient: LinearGradient(colors: colors),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The player's level on gold, such as "Lv 24" (`.plv em`).
class LevelTag extends StatelessWidget {
  const LevelTag(this.label, {this.isSmall = false, super.key});

  final String label;
  final bool isSmall;

  @override
  Widget build(BuildContext context) => Container(
    padding: isSmall
        ? const EdgeInsets.symmetric(horizontal: 6, vertical: 2)
        : const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
    decoration: BoxDecoration(
      color: GameColors.gold,
      borderRadius: BorderRadius.circular(Radii.pill),
    ),
    child: Text(
      label,
      style: GameType.body(
        isSmall ? FontSizes.chip : FontSizes.small,
        weight: GameFonts.black,
        height: 1,
      ).copyWith(color: GameColors.goldInk),
    ),
  );
}

/// The red "something new" dot (`.tbtn.mnu .dot`): 10 px with a 2 px ring
/// of the felt so it stands off whatever it sits on.
class RedDot extends StatelessWidget {
  const RedDot({super.key});

  @override
  Widget build(BuildContext context) => Container(
    width: 14,
    height: 14,
    decoration: BoxDecoration(
      color: GameColors.redDot,
      shape: BoxShape.circle,
      border: Border.all(color: GameColors.of(context).felt, width: 2),
    ),
  );
}

/// A ring around an avatar (`box-shadow: 0 0 0 Npx colour`).
@immutable
final class AvatarRing {
  const AvatarRing(this.color, this.width);

  /// The winner's ring.
  static const gold = AvatarRing(GameColors.gold, 5);

  final Color color;
  final double width;
}

/// A player's avatar (`.av`): a coloured circle with their initial in
/// Lilita One, or their photo, with an optional ring.
class GameAvatar extends StatelessWidget {
  const GameAvatar({
    required this.name,
    required this.color,
    this.size = 36,
    this.ring,
    this.image,
    this.fontSize,
    this.isOnline = false,
    super.key,
  });

  final String name;
  final Color color;
  final double size;

  /// The initial's size; half of [size] unless set.
  final double? fontSize;
  final AvatarRing? ring;
  final ImageProvider? image;

  /// `.on::after`: a green dot in the corner.
  final bool isOnline;

  static const _online = Color(0xFF2FBF62);

  /// The web's avatar colours (`COLORS` in js/app.js), by seat.
  static const colors = [
    Color(0xFF2EC4B6), Color(0xFFFFC94D), Color(0xFFFF8FA3), //
    Color(0xFF8ECAE6), Color(0xFFB9E769), Color(0xFFF4A261),
    Color(0xFFCDB4DB), Color(0xFFFFD6A5), Color(0xFFA0E7E5),
    Color(0xFFFFADAD), Color(0xFFCAFFBF), Color(0xFFBDB2FF),
  ];

  @override
  Widget build(BuildContext context) {
    final initial = name.trim().isEmpty
        ? '?'
        : String.fromCharCode(name.trim().runes.first).toUpperCase();
    final face = Semantics(
      label: name,
      excludeSemantics: true,
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          boxShadow: ring == null
              ? null
              : [BoxShadow(color: ring!.color, spreadRadius: ring!.width)],
        ),
        // The letter shows until the photo is there, and when it can't be had.
        child: Stack(
          fit: StackFit.expand,
          children: [
            Center(
              child: Text(
                initial,
                // It fills a circle that keeps its size.
                textScaler: TextScaler.noScaling,
                style: GameType.display(
                  fontSize ?? size / 2,
                  letterSpacing: 0,
                ).copyWith(color: GameColors.pip, height: 1.5),
              ),
            ),
            if (image case final image?)
              ClipOval(
                child: Image(
                  image: image,
                  fit: BoxFit.cover,
                  gaplessPlayback: true,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
          ],
        ),
      ),
    );
    if (!isOnline) return face;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        face,
        PositionedDirectional(
          end: -2,
          bottom: -2,
          child: Container(
            width: size * .4,
            height: size * .4,
            decoration: BoxDecoration(
              color: _online,
              shape: BoxShape.circle,
              border: Border.all(color: GameColors.of(context).card, width: 2),
            ),
          ),
        ),
      ],
    );
  }
}
