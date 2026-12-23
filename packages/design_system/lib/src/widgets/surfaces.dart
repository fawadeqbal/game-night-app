import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/color/glow.dart';
import 'package:gn_design_system/src/tokens/breakpoints.dart';
import 'package:gn_design_system/src/tokens/motion.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';
import 'package:material_ui/material_ui.dart';

/// True on phones up to 400 px wide, where the web tightens cards, sheets
/// and the top bar (`@media(max-width:400px)`).
bool isPhone(BuildContext context) =>
    MediaQuery.sizeOf(context).width <= Breakpoints.compact;

/// The player reads with text so large that what stands side by side has to
/// go one under the other.
bool isLargeText(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(1) > 1.4;

/// `.card`: the light (or dark) panel everything sits on.
class GameCard extends StatelessWidget {
  const GameCard({required this.child, this.padding, super.key});

  final Widget child;

  /// Overrides the web's `clamp(18px, 3vw, 28px)` (18/16 on phones).
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final phone = isPhone(context);
    final width = MediaQuery.sizeOf(context).width;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(phone ? 20 : Radii.card),
        boxShadow: Shadows.card,
      ),
      child: Padding(
        padding:
            padding ??
            (phone
                ? const EdgeInsets.symmetric(
                    horizontal: Space.x16,
                    vertical: Space.x18,
                  )
                : EdgeInsets.all(Surfaces.cardPadding(width))),
        child: DefaultTextStyle.merge(
          style: GameType.body(FontSizes.base).copyWith(color: c.ink),
          child: child,
        ),
      ),
    );
  }
}

/// `.sheetm`: the bottom sheet used for every dialog and form.
class GameSheet extends StatelessWidget {
  const GameSheet({
    required this.child,
    this.title,
    this.onClose,
    this.dock,
    this.isMenu = false,
    super.key,
  });

  final String? title;
  final Widget child;

  /// Shows the round close button in the corner when set.
  final VoidCallback? onClose;

  /// A button that stays at the bottom while the rest scrolls.
  final Widget? dock;

  /// The menu's own sheet: a little wider, with light in the board's accent
  /// (`.menuov .sheetm`).
  final bool isMenu;

  static const double titleSize = 34;
  static const double _menuMaxWidth = 560;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final phone = isPhone(context);
    final height = MediaQuery.sizeOf(context).height;
    final padding =
        (phone
                ? const EdgeInsets.fromLTRB(16, 24, 16, 18)
                : Surfaces.sheetPadding)
            .copyWith(top: isMenu ? 18 : null);
    return SheetSurface(
      maxWidth: isMenu ? _menuMaxWidth : Surfaces.sheetMaxWidth,
      // All the screen has but the margins around it.
      maxHeight: height - 2 * Space.x10,
      child: Stack(
        children: [
          if (isMenu)
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(Radii.sheet),
                child: CustomPaint(painter: _MenuLight(c.accent)),
              ),
            ),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Stays, so that nothing scrolls under the close button.
              if (title case final title? when isMenu)
                Padding(
                  padding: padding.copyWith(bottom: 0),
                  child: _Title(title, isMenu: true),
                ),
              Flexible(
                child: SingleChildScrollView(
                  padding: padding.copyWith(
                    top: isMenu && title != null ? 0 : null,
                    bottom: dock == null ? null : 0,
                  ),
                  // Scrolling then moves what is drawn already.
                  child: RepaintBoundary(
                    child: DefaultTextStyle.merge(
                      style: GameType.body(FontSizes.base)
                          .copyWith(color: c.ink),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (title case final title? when !isMenu)
                            _Title(title, isMenu: false),
                          child,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              if (dock case final dock?)
                Padding(
                  padding: padding.copyWith(top: Space.x10),
                  child: dock,
                ),
            ],
          ),
          if (onClose != null)
            PositionedDirectional(
              top: Space.x10,
              end: Space.x10,
              child: SheetCloseButton(onTap: onClose!),
            ),
        ],
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title(this.title, {required this.isMenu});

  final String title;
  final bool isMenu;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsetsDirectional.only(
      end: 40,
      bottom: isMenu ? Space.x10 : Space.x6,
    ),
    child: ConstrainedBox(
      constraints: BoxConstraints(minHeight: isMenu ? HitTarget.link : 0),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        heightFactor: 1,
        child: Text(
          title,
          style: GameType.display(isMenu ? FontSizes.h1L : GameSheet.titleSize)
              .copyWith(color: GameColors.of(context).ink),
        ),
      ),
    ),
  );
}

/// The card a sheet is on, whatever is in it.
class SheetSurface extends StatelessWidget {
  const SheetSurface({
    required this.child,
    required this.maxHeight,
    this.maxWidth = Surfaces.sheetMaxWidth,
    super.key,
  });

  final double maxWidth;
  final double maxHeight;
  final Widget child;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(maxWidth: maxWidth, maxHeight: maxHeight),
    // As wide as it may be (`width: min(520px, 100%)`).
    child: SizedBox(
      width: double.infinity,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: GameColors.of(context).card,
          borderRadius: BorderRadius.circular(Radii.sheet),
          boxShadow: Shadows.sheet,
        ),
        child: child,
      ),
    ),
  );
}

class _MenuLight extends CustomPainter {
  const _MenuLight(this.accent);

  final Color accent;

  @override
  void paint(Canvas canvas, Size size) => paintGlow(
    canvas,
    size,
    center: const Offset(1, 0),
    radius: const Size(1.2, .6),
    color: accent.withValues(alpha: .16),
    reach: .6,
  );

  @override
  bool shouldRepaint(_MenuLight old) => old.accent != accent;
}

/// The round × in a sheet's corner.
class SheetCloseButton extends StatelessWidget {
  const SheetCloseButton({
    required this.onTap,
    this.size = HitTarget.button,
    super.key,
  });

  final VoidCallback onTap;

  /// Of the circle. The tap box stays as large as it must be.
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return Pressable(
      label: MaterialLocalizations.of(context).closeButtonLabel,
      onTap: onTap,
      builder: (context, {required pressed}) => Container(
        width: size,
        height: size,
        margin: EdgeInsets.all((HitTarget.button - size) / 2),
        alignment: Alignment.center,
        decoration: BoxDecoration(color: c.line, shape: BoxShape.circle),
        child: Text(
          '×',
          style: GameType.body(
            size > 40 ? FontSizes.h1 : FontSizes.h2,
            weight: GameFonts.extraBold,
            height: 1,
          ).copyWith(color: c.ink),
        ),
      ),
    );
  }
}

/// `.overlay.chato`: what is under the sheet stays in view.
const _lightBarrier = Color(0x4D14060A);

/// Opens [builder] as a [GameSheet] over a dimmed backdrop, sliding up
/// 30 px and fading in over .25 s like the web (instant with reduced
/// motion). Tapping the backdrop closes it.
Future<T?> showGameSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool isLight = false,
}) {
  final motion = Motion.of(context);
  final shade = GameColors.of(context).shade;
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: isLight ? _lightBarrier : shade.withValues(alpha: .6),
    transitionDuration: motion.sheet,
    pageBuilder: (context, _, _) => SafeArea(
      child: Padding(
        // Above the keyboard.
        padding:
            const EdgeInsets.fromLTRB(
              Space.x12,
              Space.x8,
              Space.x12,
              Space.x12,
            ) +
            EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Material(
            type: MaterialType.transparency,
            child: builder(context),
          ),
        ),
      ),
    ),
    transitionBuilder: (context, animation, _, child) {
      final t = motion.sheetCurve.transform(animation.value);
      return Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, 30 * (1 - t)),
          child: child,
        ),
      );
    },
  );
}
