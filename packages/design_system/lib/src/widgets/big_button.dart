import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/color/oklab.dart';
import 'package:gn_design_system/src/icons/game_icon.dart';
import 'package:gn_design_system/src/tokens/breakpoints.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/inset_highlight.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';
import 'package:material_ui/material_ui.dart';

/// The home screen's big 3D buttons (`.mbtn` on the web).
enum BigButtonKind { play, quick, ranked, cpu, join, off, cup }

/// How big a [BigButton] is.
@immutable
final class BigButtonSize {
  const BigButtonSize({
    required this.height,
    required this.title,
    required this.icon,
    this.padding = const EdgeInsets.symmetric(
      horizontal: 20,
      vertical: Space.x14,
    ),
    this.gap = Space.x16,
    this.radius = 22,
  });

  /// At least.
  final double height;
  final double title;
  final double icon;
  final EdgeInsets padding;
  final double gap;
  final double radius;
}

/// How one [BigButtonKind] looks on the current board.
@immutable
final class BigButtonLook {
  const BigButtonLook({
    required this.top,
    required this.bottom,
    required this.ink,
    required this.shadows,
    required this.pressedShadows,
    required this.highlight,
    this.middle,
    this.border,
  });

  /// `.mbtn.<kind>` resolved against the board colours [c].
  factory BigButtonLook.of(BigButtonKind kind, GameColors c) {
    const white = Color(0xFFFFFFFF);
    const black = Color(0xFF000000);
    final drop = cssShadow(0, 12, 22, const Color(0x40000000));
    const shine = Color(0x80FFFFFF);
    BigButtonLook hued(Color hue, {double light = .7, double edge = .68}) {
      final edgeShadow = cssShadow(0, 6, 0, mixOklab(hue, black, edge));
      return BigButtonLook(
        top: mixOklab(hue, white, light),
        bottom: hue,
        ink: mixOklab(hue, black, .22),
        shadows: [drop, edgeShadow],
        pressedShadows: [drop, edgeShadow],
        highlight: shine,
      );
    }

    return switch (kind) {
      BigButtonKind.play => BigButtonLook(
        top: const Color(0xFFFFD977),
        middle: GameColors.gold,
        bottom: const Color(0xFFF6B632),
        ink: GameColors.goldInk,
        shadows: [
          cssShadow(0, 14, 26, const Color(0x4D000000)),
          cssShadow(0, 7, 0, GameColors.goldEdge),
        ],
        pressedShadows: [cssShadow(0, 3, 0, GameColors.goldEdge)],
        highlight: const Color(0x99FFFFFF),
      ),
      BigButtonKind.quick => hued(mixOklab(BigButton.quickHue, c.tint, .78)),
      BigButtonKind.ranked => hued(mixOklab(BigButton.rankedHue, c.tint, .78)),
      BigButtonKind.cpu => hued(mixOklab(BigButton.cpuHue, c.tint, .78)),
      BigButtonKind.join => hued(
        c.accent,
        light: .72,
        edge: .65,
      ).withInk(c.accentInk),
      BigButtonKind.off => () {
        final light = c.onLight;
        final edge = cssShadow(0, 6, 0, mixOklab(light.line, black, .78));
        return BigButtonLook(
          top: light.card,
          bottom: light.soft,
          ink: light.ink,
          shadows: [drop, edge],
          pressedShadows: [drop, edge],
          highlight: const Color(0x99FFFFFF),
        );
      }(),
      BigButtonKind.cup => () {
        final shadows = [
          cssShadow(0, 12, 22, const Color(0x4D000000)),
          cssShadow(0, 6, 0, mixOklab(c.trophy, black, .55)),
        ];
        return BigButtonLook(
          top: c.trophyHi,
          bottom: c.trophy,
          ink: GameColors.gold,
          shadows: shadows,
          pressedShadows: shadows,
          highlight: const Color(0x59FFD678),
          border: GameColors.goldEdge,
        );
      }(),
    };
  }

  final Color top;
  final Color? middle;
  final Color bottom;
  final Color ink;

  /// A 2 px edge all round.
  final Color? border;

  /// Bottom-most first (CSS lists them top-most first).
  final List<BoxShadow> shadows;
  final List<BoxShadow> pressedShadows;

  /// The 2 px inner shine along the top edge.
  final Color highlight;

  BigButtonLook withInk(Color ink) => BigButtonLook(
    top: top,
    middle: middle,
    bottom: bottom,
    ink: ink,
    shadows: shadows,
    pressedShadows: pressedShadows,
    highlight: highlight,
    border: border,
  );

  LinearGradient get gradient {
    final colors = [top, ?middle, bottom];
    final stops = middle == null ? const [0.0, 1.0] : const [0.0, .55, 1.0];
    if (colors.every((c) => c.a == 1)) {
      return LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: colors,
        stops: stops,
      );
    }
    // CSS blends gradient stops premultiplied; Flutter does not. Sample the
    // CSS blend so a fade to a see-through colour stays light, not murky.
    const steps = 16;
    final (c, s) = (<Color>[], <double>[]);
    for (var i = 0; i < colors.length - 1; i++) {
      for (var k = 0; k <= steps; k++) {
        final t = k / steps;
        c.add(premultipliedLerp(colors[i], colors[i + 1], t));
        s.add(stops[i] + (stops[i + 1] - stops[i]) * t);
      }
    }
    return LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: c,
      stops: s,
    );
  }
}

/// Blends [a] to [b] the way CSS gradients do, in premultiplied alpha.
Color premultipliedLerp(Color a, Color b, double t) {
  final alpha = a.a + (b.a - a.a) * t;
  if (alpha == 0) return const Color(0x00000000);
  double ch(double x, double y) => (x * a.a + (y * b.a - x * a.a) * t) / alpha;
  return Color.from(
    alpha: alpha,
    red: ch(a.r, b.r),
    green: ch(a.g, b.g),
    blue: ch(a.b, b.b),
  );
}

/// A big home button: icon, Lilita One title and an optional subtitle.
class BigButton extends StatelessWidget {
  const BigButton({
    required this.kind,
    required this.title,
    required this.onPressed,
    this.icon,
    this.subtitle,
    this.centered = false,
    this.size,
    this.isLocked = false,
    this.badge,
    super.key,
  });

  /// The web's sizes away from home when null.
  final BigButtonSize? size;

  /// Shows a small lock: it opens once the player has an account.
  final bool isLocked;

  /// Pinned to the top corner.
  final Widget? badge;

  /// Centre the content (the home screen's Play button).
  final bool centered;

  final BigButtonKind kind;
  final String title;
  final String? subtitle;
  final Widget? icon;
  final VoidCallback? onPressed;

  /// The web's button hues; each is mixed 78% with the board tint.
  static const quickHue = Color(0xFFF26B4A);
  static const rankedHue = Color(0xFF4A9BE0);
  static const cpuHue = Color(0xFF9D84F2);

  static const double pressDepth = 4;
  static const pressDuration = Duration(milliseconds: 80);

  @override
  Widget build(BuildContext context) {
    final look = BigButtonLook.of(kind, GameColors.of(context));
    final play = kind == BigButtonKind.play;
    final narrow = MediaQuery.sizeOf(context).width <= Breakpoints.small;
    final size =
        this.size ??
        BigButtonSize(
          height: play ? 92 : 76,
          title: play ? (narrow ? 34 : 40) : (narrow ? 26 : 30),
          icon: play ? 44 : 34,
        );
    final radius = size.radius;

    return Pressable(
      label: title,
      onTap: onPressed,
      builder: (context, {required pressed}) => DisabledLook(
        disabled: onPressed == null,
        child: PressShift(
          pressed: pressed,
          depth: pressDepth,
          duration: pressDuration,
          child: CustomPaint(
            painter: OutsideShadows(
              shadows: pressed ? look.pressedShadows : look.shadows,
              radius: radius,
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: look.gradient,
                border: look.border == null
                    ? null
                    : Border.all(color: look.border!, width: 2),
                borderRadius: BorderRadius.circular(radius),
              ),
              child: CustomPaint(
                foregroundPainter: InsetHighlight(
                  radius: radius,
                  color: look.highlight,
                  inset: look.border == null ? 0 : 2,
                ),
                child: Stack(
                  children: [
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: size.height,
                        minWidth: double.infinity,
                      ),
                      child: Padding(
                        padding: size.padding,
                        child: Row(
                          spacing: size.gap,
                          mainAxisAlignment: centered
                              ? MainAxisAlignment.center
                              : MainAxisAlignment.start,
                          children: [
                            if (icon != null)
                              IconTheme.merge(
                                data: IconThemeData(
                                  color: look.ink,
                                  size: size.icon,
                                ),
                                child: icon!,
                              ),
                            Flexible(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // A longer word in another language, or larger
                                  // text, still fits the button.
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      title,
                                      maxLines: 1,
                                      style: GameType.display(
                                        TallScript.fit(context, size.title),
                                        letterSpacing: .02,
                                      ).copyWith(color: look.ink),
                                    ),
                                  ),
                                  if (subtitle != null)
                                    Opacity(
                                      opacity: .8,
                                      child: Text(
                                        subtitle!,
                                        style: GameType.body(
                                          FontSizes.body,
                                          weight: GameFonts.extraBold,
                                        ).copyWith(color: look.ink),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (isLocked || badge != null)
                      PositionedDirectional(
                        top: Space.x6,
                        end: Space.x8,
                        child: badge ?? LockMark(color: look.ink),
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
}

/// `.lk::after`: this opens once the player has an account.
class LockMark extends StatelessWidget {
  const LockMark({required this.color, this.size = 16, super.key});

  final Color color;
  final double size;

  static const _lock = GameIconData(
    fill:
        'M7 10V7a5 5 0 0 1 10 0v3h1a1 1 0 0 1 1 1v9a1 1 0 0 1-1 1H6a1 1 0 0 1'
        '-1-1v-9a1 1 0 0 1 1-1zm2 0h6V7a3 3 0 0 0-6 0z',
  );

  @override
  Widget build(BuildContext context) => GameIcon(
    _lock,
    size: size,
    color: color.withValues(alpha: color.a * .85),
  );
}
