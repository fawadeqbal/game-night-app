import 'package:gn_game_engines/src/carrom/carrom_lessons_advanced.dart';
import 'package:gn_game_engines/src/carrom/carrom_lessons_beginner.dart';
import 'package:gn_game_engines/src/carrom/carrom_lessons_intermediate.dart';
import 'package:gn_game_engines/src/carrom/carrom_training.dart';

/// The training's challenges, in order. Each has an [CarromLesson.answer] that
/// still works when it is aimed or pulled a little wrong, which a test checks.
///
/// A change here needs the same change in the server's list, in a migration of
/// ludo-game. White pieces have to go in and the queen too, black ones
/// have to stay.
abstract final class CarromLessons {
  /// Stars that open the next stage, so one hard challenge never blocks it.
  static const starsToOpen = 20;

  static List<CarromLesson> of(int stage) => [
    for (final lesson in all)
      if (lesson.stage == stage) lesson,
  ];

  static CarromLesson? byId(String id) =>
      all.where((lesson) => lesson.id == id).firstOrNull;

  static const all = <CarromLesson>[
    ...beginnerLessons,
    ...intermediateLessons,
    ...advancedLessons,
  ];
}
