import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/icons/game_icon.dart';
import 'package:gn_design_system/src/phone_widgets/phone_widget_frame.dart';
import 'package:gn_design_system/src/phone_widgets/phone_widget_parts.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/currency_icons.dart';
import 'package:material_ui/material_ui.dart';

/// The words and numbers of the daily reward.
@immutable
final class DailyWidgetWords {
  const DailyWidgetWords({
    required this.streak,
    required this.streakLabel,
    required this.title,
    required this.detail,
    required this.done,
    required this.days,
    this.claim,
    this.claimShort,
    this.hasCoins = false,
    this.isFrozen = false,
  });

  final int streak;

  /// Beside the number, such as "day streak".
  final String streakLabel;

  /// Both in one, such as "4-day streak".
  final String title;

  /// Today's reward, or when the next one comes.
  final String detail;

  /// Days of this week's seven that were taken.
  final int done;

  /// What is under each of the seven.
  final List<String> days;

  /// The button, such as "Claim day 5". Null once it was taken.
  final String? claim;
  final String? claimShort;

  /// [detail] is an amount of coins.
  final bool hasCoins;

  /// A streak freeze keeps the streak.
  final bool isFrozen;
}

/// The streak, and the reward for coming back today.
class DailyPhoneWidget extends StatelessWidget {
  const DailyPhoneWidget(
    this.words, {
    required this.size,
    this.isRounded = true,
    super.key,
  });

  final DailyWidgetWords words;
  final PhoneWidgetSize size;
  final bool isRounded;

  @override
  Widget build(BuildContext context) => PhoneWidgetFrame(
    ground: PhoneWidgetGround.card,
    isRounded: isRounded,
    child: size == PhoneWidgetSize.small ? _small(context) : _wide(),
  );

  Widget _small(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        spacing: Space.x6,
        children: [
          StreakMark(size: 36, isFrozen: words.isFrozen),
          Text('${words.streak}', style: WidgetType.title(FontSizes.h1L + 4)),
          Expanded(
            child: Text(
              words.streakLabel,
              maxLines: 2,
              style: WidgetType.quiet(context).copyWith(height: 1.1),
            ),
          ),
        ],
      ),
      Expanded(
        child: Row(
          spacing: Space.x6,
          children: [
            if (words.hasCoins) const CoinIcon(size: 18),
            Expanded(
              child: words.hasCoins
                  ? WidgetLine(words.detail, style: WidgetType.strong())
                  : Text(
                      words.detail,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: WidgetType.strong(FontSizes.dock),
                    ),
            ),
          ],
        ),
      ),
      if (words.claim case final claim?)
        WidgetButton(claim)
      else
        Row(
          spacing: Space.x4,
          children: [
            for (var day = 0; day < words.days.length; day++)
              Expanded(child: WidgetBar(day < words.done ? 1 : 0)),
          ],
        ),
    ],
  );

  Widget _wide() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(child: DailyLine(words)),
      Row(
        spacing: Space.x4,
        children: [
          for (final (day, label) in words.days.indexed)
            Expanded(
              child: _Day(
                label,
                isDone: day < words.done,
                isNext: words.claim != null && day == words.done,
                isLast: day == words.days.length - 1,
              ),
            ),
        ],
      ),
    ],
  );
}

/// The streak and its button in one row.
class DailyLine extends StatelessWidget {
  const DailyLine(this.words, {this.isLow = false, super.key});

  final DailyWidgetWords words;

  /// Has room for only two lines.
  final bool isLow;

  @override
  Widget build(BuildContext context) => Row(
    spacing: Space.x10,
    children: [
      StreakMark(size: 38, isFrozen: words.isFrozen),
      Expanded(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: TallScript.gap(context, Space.x3),
          children: [
            WidgetLine(words.title, style: WidgetType.title()),
            Row(
              spacing: Space.x4,
              children: [
                if (words.hasCoins) const CoinIcon(size: 14),
                Expanded(
                  child: isLow
                      ? WidgetLine(
                          words.detail,
                          style: WidgetType.quiet(context),
                        )
                      : Text(
                          words.detail,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: WidgetType.quiet(context),
                        ),
                ),
              ],
            ),
          ],
        ),
      ),
      if (words.claimShort case final claim?) WidgetButton(claim, isSnug: true),
    ],
  );
}

class _Day extends StatelessWidget {
  const _Day(
    this.label, {
    required this.isDone,
    required this.isNext,
    required this.isLast,
  });

  final String label;
  final bool isDone;
  final bool isNext;

  /// The day with the big reward.
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final ink = isDone
        ? GameColors.goldInk
        : isNext
        ? c.ink
        : c.muted;
    return Container(
      height: 46,
      padding: const EdgeInsets.symmetric(horizontal: Space.x3),
      decoration: BoxDecoration(
        color: isDone ? GameColors.gold : c.soft,
        borderRadius: BorderRadius.circular(Radii.chip),
        border: isNext ? Border.all(color: c.accent, width: 2) : null,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: Space.x3,
        children: [
          if (isDone)
            GameIcon(GameIcons.resultCheck, size: 15, color: ink)
          else if (isLast)
            const GameIcon(GameIcons.gift, size: 16, color: GameColors.goldEdge)
          else
            const CoinIcon(size: 15),
          FittedBox(
            child: Text(
              label,
              style: GameType.body(
                FontSizes.caption,
                weight: GameFonts.black,
                height: 1.1,
              ).copyWith(color: ink),
            ),
          ),
        ],
      ),
    );
  }
}
