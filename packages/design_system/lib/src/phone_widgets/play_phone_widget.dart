import 'package:gn_design_system/src/brand/brand_mark.dart';
import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/color/glow.dart';
import 'package:gn_design_system/src/game/game_art.dart';
import 'package:gn_design_system/src/icons/game_icon.dart';
import 'package:gn_design_system/src/phone_widgets/phone_widget_frame.dart';
import 'package:gn_design_system/src/phone_widgets/phone_widget_parts.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:material_ui/material_ui.dart';

/// Straight into a game: a Play button, or every game by its picture.
class PlayPhoneWidget extends StatelessWidget {
  const PlayPhoneWidget.small({
    required this.play,
    required this.location,
    this.isRounded = true,
    super.key,
  }) : title = '',
       games = const [];

  const PlayPhoneWidget.wide({
    required this.title,
    required this.play,
    required this.location,
    required this.games,
    this.isRounded = true,
    super.key,
  });

  final String title;

  /// The button, and where it leads.
  final String play;
  final String location;
  final List<({GameLook look, String name, String location})> games;
  final bool isRounded;

  @override
  Widget build(BuildContext context) => PhoneWidgetFrame(
    ground: PhoneWidgetGround.felt,
    isRounded: isRounded,
    child: games.isEmpty ? _small() : _wide(),
  );

  Widget _small() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: Space.x6,
    children: [
      const Expanded(
        child: CustomPaint(
          painter: _LampPainter(),
          child: Center(child: GameArt(GameLook.doubleSix)),
        ),
      ),
      WidgetButton(play, icon: GameIcons.play, isBig: true),
    ],
  );

  Widget _wide() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: Space.x10,
    children: [
      Row(
        spacing: Space.x8,
        children: [
          const BrandMark(size: 34),
          Expanded(child: WidgetLine(title, style: WidgetType.title())),
          PhoneWidgetLink(
            location,
            child: WidgetButton(play, icon: GameIcons.bolt, isSnug: true),
          ),
        ],
      ),
      Expanded(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Space.x8,
          children: [
            for (final game in games)
              Expanded(
                child: PhoneWidgetLink(
                  game.location,
                  child: _Game(game.look, game.name),
                ),
              ),
          ],
        ),
      ),
    ],
  );
}

class _Game extends StatelessWidget {
  const _Game(this.look, this.name);

  final GameLook look;
  final String name;

  static const _fill = Color(0x3D000000);

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: _fill,
      borderRadius: BorderRadius.circular(Radii.input),
    ),
    child: Padding(
      padding: const EdgeInsets.all(Space.x4),
      child: Column(
        children: [
          Expanded(child: Center(child: GameArt(look))),
          WidgetLine(
            name,
            style: WidgetType.strong(FontSizes.small)
                .copyWith(color: GameColors.onFelt),
          ),
          const SizedBox(height: Space.x2),
        ],
      ),
    ),
  );
}

/// The warm light behind the dice, as at home.
class _LampPainter extends CustomPainter {
  const _LampPainter();

  @override
  void paint(Canvas canvas, Size size) => paintGlow(
    canvas,
    size,
    center: const Offset(.5, .5),
    radius: const Size(.6, .7),
    color: const Color(0x47FFDC96),
    reach: .8,
  );

  @override
  bool shouldRepaint(_LampPainter old) => false;
}

/// A few words and one thing to do: a game that waits, or signing in.
class NewsPhoneWidget extends StatelessWidget {
  const NewsPhoneWidget({
    required this.title,
    required this.detail,
    required this.action,
    required this.size,
    this.look,
    this.isRounded = true,
    super.key,
  });

  final String title;
  final String detail;

  /// Null leaves the button out.
  final String? action;
  final PhoneWidgetSize size;

  /// The game it is about. Without one it is about Game Night.
  final GameLook? look;
  final bool isRounded;

  @override
  Widget build(BuildContext context) {
    final isSmall = size == PhoneWidgetSize.small;
    final picture = switch (look) {
      final look? => GameArt(look, width: isSmall ? 64 : 104),
      null => BrandMark(size: isSmall ? 46 : 80),
    };
    final words = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: TallScript.gap(context, Space.x2),
      children: [
        WidgetLine(
          title,
          style: WidgetType.title(isSmall ? FontSizes.title : FontSizes.h2),
        ),
        Text(
          detail,
          maxLines: isSmall ? 2 : 3,
          overflow: TextOverflow.ellipsis,
          style: WidgetType.quiet(context, onFelt: true),
        ),
      ],
    );
    return PhoneWidgetFrame(
      ground: PhoneWidgetGround.felt,
      isRounded: isRounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x4,
        children: [
          Expanded(
            child: isSmall
                ? FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: SizedBox(
                      width: 140,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: Space.x2,
                        children: [picture, words],
                      ),
                    ),
                  )
                : Row(
                    spacing: Space.x14,
                    children: [
                      picture,
                      Expanded(child: words),
                    ],
                  ),
          ),
          if (action case final action?) WidgetButton(action),
        ],
      ),
    );
  }
}
