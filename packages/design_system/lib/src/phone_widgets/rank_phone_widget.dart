import 'package:gn_design_system/src/icons/game_icon.dart';
import 'package:gn_design_system/src/phone_widgets/phone_widget_frame.dart';
import 'package:gn_design_system/src/phone_widgets/phone_widget_parts.dart';
import 'package:gn_design_system/src/rank/tier.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:material_ui/material_ui.dart';

/// Where the player stands in the ranked season.
class RankPhoneWidget extends StatelessWidget {
  const RankPhoneWidget({
    required this.look,
    required this.tier,
    required this.left,
    required this.standing,
    required this.next,
    required this.share,
    required this.play,
    required this.size,
    this.isRounded = true,
    super.key,
  });

  final TierLook look;
  final String tier;

  /// Of the season, such as "9 days left".
  final String left;

  /// Points and place.
  final String standing;

  /// How many points to the next tier. Empty at the top.
  final String next;

  /// How far into the tier, 0 to 1.
  final double share;
  final String play;
  final PhoneWidgetSize size;
  final bool isRounded;

  @override
  Widget build(BuildContext context) => PhoneWidgetFrame(
    ground: PhoneWidgetGround.card,
    isRounded: isRounded,
    child: size == PhoneWidgetSize.small ? _small(context) : _wide(context),
  );

  List<Widget> _progress(BuildContext context) => [
    WidgetLine(standing, style: WidgetType.strong()),
    Padding(
      padding: const EdgeInsets.only(top: Space.x4, bottom: Space.x6),
      child: WidgetBar(share),
    ),
    WidgetLine(next, style: WidgetType.quiet(context)),
  ];

  Widget _small(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: Space.x6,
          children: [
            TierEmblem(look, size: 50, hasShadow: false),
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.topEnd,
                child: WidgetPill(left),
              ),
            ),
          ],
        ),
      ),
      WidgetLine(tier, style: WidgetType.title(FontSizes.h2)),
      SizedBox(height: TallScript.gap(context)),
      ..._progress(context),
    ],
  );

  Widget _wide(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: Space.x4,
    children: [
      Expanded(
        child: Row(
          spacing: Space.x14,
          children: [
            TierEmblem(look, size: 84, hasShadow: false),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    spacing: Space.x8,
                    children: [
                      Expanded(
                        child: WidgetLine(
                          tier,
                          style: WidgetType.title(FontSizes.h2L),
                        ),
                      ),
                      WidgetPill(left),
                    ],
                  ),
                  SizedBox(height: TallScript.gap(context, Space.x2)),
                  ..._progress(context),
                ],
              ),
            ),
          ],
        ),
      ),
      WidgetButton(play, icon: GameIcons.bolt),
    ],
  );
}
