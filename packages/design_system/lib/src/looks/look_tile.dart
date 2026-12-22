import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';
import 'package:material_ui/material_ui.dart';

/// `.item`: something in the locker: a picture to tap, its name, and what can
/// be done with it.
class LookTile extends StatelessWidget {
  const LookTile({
    required this.picture,
    required this.name,
    required this.note,
    required this.actions,
    this.tryLabel,
    this.onTry,
    this.isInUse = false,
    this.isPopular = false,
    super.key,
  });

  final Widget picture;
  final String name;

  /// How to get it, or what it does.
  final String note;
  final List<Widget> actions;

  /// Read out for the picture.
  final String? tryLabel;
  final VoidCallback? onTry;

  /// Shows a ring around it.
  final bool isInUse;

  /// `.pack.tagd`: a gold ring.
  final bool isPopular;

  static const double _radius = 18;
  static const double _picture = 64;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final stage = SizedBox(
      height: _picture,
      width: double.infinity,
      child: Center(child: picture),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(_radius),
        boxShadow: Shadows.soft,
      ),
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(_radius),
          border: switch ((isInUse, isPopular)) {
            (true, _) => Border.all(color: c.accent, width: 3),
            (_, true) => Border.all(color: GameColors.gold, width: 3),
            _ => null,
          },
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Space.x12,
            vertical: Space.x14,
          ),
          child: Column(
            spacing: Space.x6,
            children: [
              if (onTry == null)
                ExcludeSemantics(child: stage)
              else
                Pressable(
                  label: tryLabel ?? name,
                  onTap: onTry,
                  builder: (context, {required pressed}) =>
                      Transform.scale(scale: pressed ? .97 : 1, child: stage),
                ),
              Text(
                name,
                textAlign: TextAlign.center,
                style: GameType.body(
                  FontSizes.base,
                  weight: GameFonts.extraBold,
                ).copyWith(color: c.ink),
              ),
              Expanded(
                child: Text(
                  note,
                  textAlign: TextAlign.center,
                  style: GameType.body(
                    FontSizes.small,
                    weight: GameFonts.extraBold,
                  ).copyWith(color: c.muted),
                ),
              ),
              ...actions,
            ],
          ),
        ),
      ),
    );
  }
}

/// `.item .pill`, `.lock`: in place of a button, how things stand.
class LookState extends StatelessWidget {
  const LookState(this.label, {super.key}) : icon = null;

  /// Can't be had yet.
  const LookState.locked(this.label, {required Widget this.icon, super.key});

  final String label;

  /// In place of the words, which are read out.
  final Widget? icon;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: SizedBox(
        height: HitTarget.button,
        child: Center(
          child: switch (icon) {
            final icon? => IconTheme.merge(
              data: IconThemeData(color: c.muted, size: 24),
              child: icon,
            ),
            null => Text(
              label,
              textAlign: TextAlign.center,
              style: GameType.body(
                FontSizes.body,
                weight: GameFonts.black,
              ).copyWith(color: c.accentText),
            ),
          },
        ),
      ),
    );
  }
}
