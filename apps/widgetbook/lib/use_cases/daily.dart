import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_render/gn_game_render.dart';
import 'package:gn_widgetbook/use_cases/on_felt.dart';
import 'package:material_ui/material_ui.dart';

/// The shot of the day on Home: a new one, one that is under way, and solved.
Widget shotCardUseCase(BuildContext context) => OnFelt(
  children: [
    for (final (detail, action, stars) in [
      ('One shot for everyone, three tries', 'Play', null),
      ('You have 1 more try', 'Play', null),
      ('In 2 shots', 'Board', 2),
    ])
      ShotCard(
        picture: const CarromStrikerPicture(),
        title: 'Daily Shot',
        detail: detail,
        action: action,
        stars: stars,
        starsLabel: stars == null ? null : '$stars of 3 stars',
        isWaiting: stars == null,
        onPressed: () {},
      ),
  ],
);
