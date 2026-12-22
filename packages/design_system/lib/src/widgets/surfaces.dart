import 'package:gn_design_system/src/color/game_colors.dart';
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
  const GameSheet({required this.child, this.title, this.onClose, super.key});

  final String? title;
  final Widget child;

  /// Shows the round close button in the corner when set.
  final VoidCallback? onClose;

  static const double titleSize = 34;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final phone = isPhone(context);
    final height = MediaQuery.sizeOf(context).height;
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: Surfaces.sheetMaxWidth,
        maxHeight: height * (phone ? .92 : Surfaces.sheetMaxHeight),
      ),
      // As wide as it may be (`width: min(520px, 100%)`).
      child: SizedBox(
        width: double.infinity,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: c.card,
            borderRadius: BorderRadius.circular(Radii.sheet),
            boxShadow: Shadows.sheet,
          ),
          child: Stack(
            children: [
              SingleChildScrollView(
                padding: phone
                    ? const EdgeInsets.fromLTRB(16, 24, 16, 18)
                    : Surfaces.sheetPadding,
                child: DefaultTextStyle.merge(
                  style: GameType.body(FontSizes.base).copyWith(color: c.ink),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (title != null)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(
                            end: 40,
                            bottom: Space.x6,
                          ),
                          child: Text(
                            title!,
                            style: GameType.display(titleSize)
                                .copyWith(color: c.ink),
                          ),
                        ),
                      child,
                    ],
                  ),
                ),
              ),
              if (onClose != null)
                PositionedDirectional(
                  top: Space.x10,
                  end: Space.x10,
                  child: _CloseButton(onTap: onClose!),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CloseButton extends StatelessWidget {
  const _CloseButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return Pressable(
      label: MaterialLocalizations.of(context).closeButtonLabel,
      onTap: onTap,
      builder: (context, {required pressed}) => Container(
        width: HitTarget.button,
        height: HitTarget.button,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: c.line, shape: BoxShape.circle),
        child: Text(
          '×',
          style: GameType.body(
            26,
            weight: GameFonts.extraBold,
            height: 1,
          ).copyWith(color: c.ink),
        ),
      ),
    );
  }
}

/// Opens [builder] as a [GameSheet] over a dimmed backdrop, sliding up
/// 30 px and fading in over .25 s like the web (instant with reduced
/// motion). Tapping the backdrop closes it.
Future<T?> showGameSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) {
  final motion = Motion.of(context);
  final shade = GameColors.of(context).shade;
  final phone = isPhone(context);
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: shade.withValues(alpha: .6),
    transitionDuration: motion.sheet,
    pageBuilder: (context, _, _) => SafeArea(
      child: Padding(
        // Above the keyboard.
        padding:
            EdgeInsets.all(phone ? Space.x10 : Space.x16) +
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
