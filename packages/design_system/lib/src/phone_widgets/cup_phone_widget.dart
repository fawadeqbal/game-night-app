import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/icons/game_icon.dart';
import 'package:gn_design_system/src/phone_widgets/phone_widget_frame.dart';
import 'package:gn_design_system/src/phone_widgets/phone_widget_parts.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:material_ui/material_ui.dart';

/// The next cup, and how long until it starts.
class CupPhoneWidget extends StatelessWidget {
  const CupPhoneWidget({
    required this.name,
    required this.lead,
    required this.when,
    required this.size,
    this.big = '',
    this.until,
    this.detail = '',
    this.champion = '',
    this.action,
    this.isRounded = true,
    super.key,
  });

  final String name;

  /// Over the big words, such as "Starts in".
  final String lead;

  /// The big words: a day, or that a match is ready.
  final String big;

  /// Instead of [big]: the phone counts down to this.
  final DateTime? until;

  /// Under them, such as "Today, 8:00 PM".
  final String when;

  /// Under the name where there is room.
  final String detail;
  final String champion;
  final String? action;
  final PhoneWidgetSize size;
  final bool isRounded;

  static const double _tile = 74;
  static const double _clock = 34;

  @override
  Widget build(BuildContext context) => PhoneWidgetFrame(
    ground: PhoneWidgetGround.wood,
    isRounded: isRounded,
    child: size == PhoneWidgetSize.small ? _small(context) : _wide(context),
  );

  Widget _words() {
    final style = WidgetType.title(FontSizes.h1L)
        .copyWith(color: GameColors.onFelt);
    return switch (until) {
      final until? => PhoneWidgetClock(
        until,
        child: const SizedBox(height: _clock, width: double.infinity),
      ),
      null => WidgetLine(big, style: style),
    };
  }

  Widget _small(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        spacing: Space.x8,
        children: [
          const GameIcon(GameIcons.trophy, size: 24, color: GameColors.gold),
          Expanded(
            child: WidgetLine(
              name,
              style: WidgetType.title(FontSizes.title)
                  .copyWith(color: GameColors.gold),
            ),
          ),
        ],
      ),
      Expanded(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: TallScript.gap(context),
          children: [
            if (lead.isNotEmpty)
              WidgetLine(lead, style: WidgetType.quiet(context, onFelt: true)),
            _words(),
            if (action != null)
              WidgetLine(when, style: WidgetType.quiet(context, onFelt: true)),
          ],
        ),
      ),
      if (action case final action?)
        WidgetButton(action)
      else
        WidgetLine(
          when,
          style: WidgetType.strong(FontSizes.dock)
              .copyWith(color: GameColors.onFelt),
        ),
    ],
  );

  Widget _wide(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(
        child: Row(
          spacing: Space.x14,
          children: [
            Container(
              width: _tile,
              height: _tile,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: GameColors.gold.withValues(alpha: .14),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const GameIcon(
                GameIcons.trophy,
                size: 46,
                color: GameColors.gold,
              ),
            ),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: TallScript.gap(context, Space.x2),
                children: [
                  WidgetLine(
                    name,
                    style: WidgetType.title(FontSizes.h3)
                        .copyWith(color: GameColors.gold),
                  ),
                  WidgetLine(
                    detail,
                    style: WidgetType.quiet(context, onFelt: true),
                  ),
                  _words(),
                ],
              ),
            ),
          ],
        ),
      ),
      Row(
        spacing: Space.x8,
        children: [
          Expanded(
            child: WidgetLine(
              champion,
              style: WidgetType.quiet(context, onFelt: true),
            ),
          ),
          if (action case final action?) WidgetButton(action, isSnug: true),
        ],
      ),
    ],
  );
}
