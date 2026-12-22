import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/icons/game_icon.dart';
import 'package:gn_design_system/src/phone_widgets/daily_phone_widget.dart';
import 'package:gn_design_system/src/phone_widgets/phone_widget_frame.dart';
import 'package:gn_design_system/src/phone_widgets/phone_widget_parts.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/currency_icons.dart';
import 'package:gn_design_system/src/widgets/game_avatar.dart';
import 'package:material_ui/material_ui.dart';

/// Today's challenges in words.
@immutable
final class GoalsWidgetWords {
  const GoalsWidgetWords({
    required this.title,
    required this.count,
    required this.goals,
    this.note = '',
  });

  final String title;

  /// How many are done, such as "1/3".
  final String count;

  /// How far each is, in words and from 0 to 1.
  final List<({String name, String state, double share})> goals;

  /// Instead of [goals], when the day has new ones the phone doesn't know.
  final String note;
}

/// Today's challenges and how far each is.
class GoalsPhoneWidget extends StatelessWidget {
  const GoalsPhoneWidget(this.words, {this.isRounded = true, super.key});

  final GoalsWidgetWords words;
  final bool isRounded;

  @override
  Widget build(BuildContext context) => PhoneWidgetFrame(
    ground: PhoneWidgetGround.card,
    isRounded: isRounded,
    child: _Goals(words),
  );
}

class _Goals extends StatelessWidget {
  const _Goals(this.words);

  final GoalsWidgetWords words;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        spacing: Space.x8,
        children: [
          Expanded(child: WidgetLine(words.title, style: WidgetType.title())),
          if (words.goals.isNotEmpty) WidgetPill(words.count),
        ],
      ),
      if (words.goals.isEmpty)
        Expanded(
          child: Row(
            spacing: Space.x12,
            children: [
              GameIcon(
                GameIcons.ecoicGoals,
                size: 44,
                color: GameColors.of(context).accentText,
              ),
              Expanded(
                child: Text(
                  words.note,
                  maxLines: 3,
                  style: WidgetType.strong(FontSizes.base),
                ),
              ),
            ],
          ),
        )
      else
        for (final goal in words.goals) Expanded(child: _Goal(goal)),
    ],
  );
}

class _Goal extends StatelessWidget {
  const _Goal(this.goal);

  final ({String name, String state, double share}) goal;

  @override
  Widget build(BuildContext context) {
    final isDone = goal.share >= 1;
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.x4,
      children: [
        Flexible(
          child: Row(
            spacing: Space.x8,
            children: [
              Expanded(
                child: WidgetLine(
                  goal.name,
                  style: WidgetType.strong(FontSizes.label),
                ),
              ),
              if (isDone)
                GameIcon(
                  GameIcons.resultCheck,
                  size: 14,
                  color: GameColors.of(context).accentText,
                ),
              Text(
                goal.state,
                style: isDone
                    ? WidgetType.strong(FontSizes.dock)
                    : WidgetType.quiet(context),
              ),
            ],
          ),
        ),
        WidgetBar(goal.share),
      ],
    );
  }
}

/// The big one: who they are, the streak, the challenges and Play.
class AllPhoneWidget extends StatelessWidget {
  const AllPhoneWidget({
    required this.name,
    required this.color,
    required this.level,
    required this.coins,
    required this.daily,
    required this.goals,
    required this.play,
    required this.dailyLocation,
    required this.playLocation,
    this.isRounded = true,
    super.key,
  });

  final String name;

  /// Of the face beside it.
  final Color color;
  final String level;
  final String coins;
  final DailyWidgetWords daily;
  final GoalsWidgetWords goals;
  final String play;
  final String dailyLocation;
  final String playLocation;
  final bool isRounded;

  static const _shade = Color(0x3D000000);

  @override
  Widget build(BuildContext context) => PhoneWidgetFrame(
    ground: PhoneWidgetGround.felt,
    isRounded: isRounded,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.x10,
      children: [
        Row(
          spacing: Space.x10,
          children: [
            GameAvatar(name: name, color: color, size: 38),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: TallScript.gap(context),
                children: [
                  WidgetLine(name, style: WidgetType.title()),
                  Text(level, style: WidgetType.quiet(context, onFelt: true)),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: Space.x10,
                vertical: Space.x6,
              ),
              decoration: BoxDecoration(
                color: _shade,
                borderRadius: BorderRadius.circular(Radii.chip),
              ),
              child: Row(
                spacing: Space.x6,
                children: [
                  const CoinIcon(size: 17),
                  Text(
                    coins,
                    style: GameType.body(
                      FontSizes.body,
                      weight: GameFonts.black,
                      height: 1.25,
                    ).copyWith(color: GameColors.onFelt),
                  ),
                ],
              ),
            ),
          ],
        ),
        PhoneWidgetLink(
          dailyLocation,
          child: _Panel(
            child: SizedBox(
              height: TallScript.of(context) ? 56 : 44,
              child: DailyLine(daily, isLow: true),
            ),
          ),
        ),
        Expanded(
          child: PhoneWidgetLink(
            dailyLocation,
            child: _Panel(child: _Goals(goals)),
          ),
        ),
        PhoneWidgetLink(
          playLocation,
          child: WidgetButton(play, icon: GameIcons.play, isBig: true),
        ),
      ],
    ),
  );
}

/// A card on the felt.
class _Panel extends StatelessWidget {
  const _Panel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.x12,
        vertical: Space.x10,
      ),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(Radii.hero),
      ),
      child: DefaultTextStyle(
        style: TextStyle(color: c.ink),
        child: child,
      ),
    );
  }
}
