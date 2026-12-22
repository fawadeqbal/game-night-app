import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/icons/game_icon.dart';
import 'package:gn_design_system/src/phone_widgets/phone_widget_frame.dart';
import 'package:gn_design_system/src/phone_widgets/phone_widget_parts.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/game_avatar.dart';
import 'package:material_ui/material_ui.dart';

/// A friend on a widget: their name, and the colour of their face.
typedef WidgetFriend = ({String name, Color color});

/// An invite to answer or a game to watch.
typedef WidgetFriendNews = ({
  WidgetFriend friend,
  String title,
  String detail,
  String action,
  String location,
  bool isGame,
});

/// What friends are up to, or a way to call them together.
class FriendsPhoneWidget extends StatelessWidget {
  const FriendsPhoneWidget({
    required this.title,
    required this.news,
    required this.friends,
    required this.quiet,
    required this.quietNote,
    required this.action,
    this.isRounded = true,
    super.key,
  });

  final String title;

  /// The first two show.
  final List<WidgetFriendNews> news;

  /// The first three show when there is no [news].
  final List<WidgetFriend> friends;
  final String quiet;
  final String quietNote;
  final String action;
  final bool isRounded;

  static const _most = 2;
  static const _faces = 3;
  static const double _face = 42;
  static const double _step = 31;

  @override
  Widget build(BuildContext context) => PhoneWidgetFrame(
    ground: PhoneWidgetGround.card,
    isRounded: isRounded,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.x8,
      children: [
        Row(
          children: [
            Expanded(child: WidgetLine(title, style: WidgetType.title())),
            GameIcon(
              GameIcons.friends,
              size: 21,
              color: GameColors.of(context).accentText,
            ),
          ],
        ),
        if (news.isEmpty) ...[
          Expanded(child: _quiet(context)),
          WidgetButton(action),
        ] else
          for (var i = 0; i < _most; i++)
            Expanded(
              child: i < news.length
                  ? PhoneWidgetLink(news[i].location, child: _News(news[i]))
                  : const SizedBox.shrink(),
            ),
      ],
    ),
  );

  Widget _quiet(BuildContext context) {
    final faces = friends.take(_faces).toList();
    return Row(
      spacing: Space.x12,
      children: [
        if (faces.isNotEmpty)
          SizedBox(
            width: _face + _step * (faces.length - 1),
            height: _face,
            child: Stack(
              children: [
                for (final (i, friend) in faces.indexed)
                  PositionedDirectional(
                    start: i * _step,
                    child: GameAvatar(
                      name: friend.name,
                      color: friend.color,
                      size: _face,
                    ),
                  ),
              ],
            ),
          ),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: TallScript.gap(context),
            children: [
              WidgetLine(quiet, style: WidgetType.strong()),
              WidgetLine(quietNote, style: WidgetType.quiet(context)),
            ],
          ),
        ),
      ],
    );
  }
}

class _News extends StatelessWidget {
  const _News(this.news);

  final WidgetFriendNews news;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: Space.x10),
    decoration: BoxDecoration(
      color: GameColors.of(context).soft,
      borderRadius: BorderRadius.circular(Radii.input),
    ),
    child: Row(
      spacing: Space.x10,
      children: [
        GameAvatar(name: news.friend.name, color: news.friend.color, size: 34),
        Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: TallScript.gap(context),
              children: [
                Text(news.title, style: WidgetType.strong()),
                Text(news.detail, style: WidgetType.quiet(context)),
              ],
            ),
          ),
        ),
        WidgetTag(news.action, isAccent: news.isGame),
      ],
    ),
  );
}
