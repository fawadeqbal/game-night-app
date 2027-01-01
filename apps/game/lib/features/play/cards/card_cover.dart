import 'package:flutter/widgets.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_render/gn_game_render.dart';

/// In place of a hand on a phone that goes round, until the right player has
/// the phone.
class CardCover extends StatelessWidget {
  const CardCover({required this.name, required this.onShow, super.key});

  final String name;
  final VoidCallback onShow;

  static const _backs = 7;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    return LayoutBuilder(
      builder: (context, box) {
        final layout = HandLayout(_backs, box.maxWidth);
        return Stack(
          alignment: Alignment.center,
          children: [
            // As wide as the hand it covers.
            SizedBox(width: box.maxWidth),
            Positioned.fill(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: SizedBox(
                  height: layout.height,
                  child: Stack(
                    children: [
                      for (var at = 0; at < _backs; at++)
                        Positioned(
                          left: layout.at(at).dx,
                          top: layout.at(at).dy,
                          child: CardView(null, width: layout.card),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Container(
                padding: const EdgeInsets.all(Space.x12),
                decoration: BoxDecoration(
                  color: CardColors.panel,
                  borderRadius: BorderRadius.circular(Radii.card),
                  border: Border.all(color: CardColors.panelEdge),
                  boxShadow: Shadows.raised,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: Space.x8,
                  children: [
                    Text(
                      words.crdPassTo(name),
                      style: GameType.display(FontSizes.titleL)
                          .copyWith(color: GameColors.onFelt, height: 1.2),
                    ),
                    GameButton(
                      label: words.crdShow,
                      compact: true,
                      onPressed: onShow,
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
