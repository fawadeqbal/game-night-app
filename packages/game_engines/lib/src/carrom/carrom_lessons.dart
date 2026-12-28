import 'package:gn_game_engines/src/carrom/carrom_physics.dart';
import 'package:gn_game_engines/src/carrom/carrom_training.dart';

/// The training's challenges, in order. Each has an [CarromLesson.answer] that
/// still works when it is aimed or pulled a little wrong, which a test checks.
///
/// A change here needs the same change in the server's list, in a migration of
/// ludo-game. White pieces have to go in, black ones have to stay.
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
    // A piece that hangs at the pocket: any touch will do.
    CarromLesson(
      stage: 1,
      place: 1,
      pieces: [(id: 1, x: 57, y: 128)],
      par: 1,
      answer: [CarromShot(x: 272, y: 860, vx: -360.51, vy: -1249.01)],
    ),
    // The black one is in the way from the middle, so the striker has to slide.
    CarromLesson(
      stage: 1,
      place: 2,
      pieces: [(id: 1, x: 943, y: 128), (id: 2, x: 690, y: 620)],
      par: 1,
      answer: [CarromShot(x: 728, y: 860, vx: 360.51, vy: -1249.01)],
    ),
    // A long, straight line to the far pocket.
    CarromLesson(
      stage: 1,
      place: 3,
      pieces: [(id: 1, x: 686, y: 528)],
      par: 1,
      answer: [CarromShot(x: 500, y: 860, vx: 632.24, vy: -1135.9)],
    ),
    // Straight and hard, the striker follows the piece into the pocket.
    CarromLesson(
      stage: 1,
      place: 4,
      pieces: [(id: 1, x: 901, y: 145)],
      par: 1,
      answer: [CarromShot(x: 620, y: 860, vx: 411.65, vy: -1095.19)],
    ),
    // Along the cushion, which takes some power.
    CarromLesson(
      stage: 1,
      place: 5,
      pieces: [(id: 1, x: 820, y: 45)],
      par: 1,
      answer: [CarromShot(x: 380, y: 860, vx: 681.41, vy: -1403.31)],
    ),
    // The first cut, toward the right.
    CarromLesson(
      stage: 1,
      place: 6,
      pieces: [(id: 1, x: 860, y: 360)],
      par: 1,
      answer: [CarromShot(x: 620, y: 860, vx: 573.96, vy: -1166.44)],
    ),
    // A cut the other way, a little finer.
    CarromLesson(
      stage: 1,
      place: 7,
      pieces: [(id: 1, x: 300, y: 330)],
      par: 1,
      answer: [CarromShot(x: 500, y: 860, vx: -412.5, vy: -1232.82)],
    ),
    // Between the black piece and the pocket.
    CarromLesson(
      stage: 1,
      place: 8,
      pieces: [(id: 1, x: 150, y: 190), (id: 2, x: 205, y: 120)],
      par: 1,
      answer: [CarromShot(x: 500, y: 860, vx: -588.17, vy: -1159.34)],
    ),
    // Two pieces, one after the other.
    CarromLesson(
      stage: 1,
      place: 9,
      pieces: [(id: 1, x: 923, y: 105), (id: 3, x: 240, y: 330)],
      par: 2,
      answer: [
        CarromShot(x: 728, y: 860, vx: 281.37, vy: -1269.18),
        CarromShot(x: 500, y: 860, vx: -553.51, vy: -1176.28),
      ],
    ),
    // All of it: three pieces, with a black one in the middle.
    CarromLesson(
      stage: 1,
      place: 10,
      pieces: [
        (id: 1, x: 77, y: 105),
        (id: 3, x: 840, y: 300),
        (id: 5, x: 560, y: 420),
        (id: 2, x: 500, y: 330),
      ],
      par: 3,
      answer: [
        CarromShot(x: 272, y: 860, vx: -281.37, vy: -1269.18),
        CarromShot(x: 500, y: 860, vx: 817.42, vy: -1328.69),
        CarromShot(x: 440, y: 860, vx: 250.28, vy: -1275.68),
      ],
    ),
  ];
}
