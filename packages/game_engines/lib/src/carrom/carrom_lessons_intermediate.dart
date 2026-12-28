import 'package:gn_game_engines/src/carrom/carrom_physics.dart';
import 'package:gn_game_engines/src/carrom/carrom_training.dart';

/// Thin cuts, cushions, and two with one shot.
const intermediateLessons = <CarromLesson>[
  // Hit thin: the piece goes well to the side of where the striker does.
  CarromLesson(
    stage: 2,
    place: 1,
    pieces: [(id: 1, x: 770, y: 150)],
    par: 1,
    answer: [CarromShot(x: 380, y: 860, vx: 703.37, vy: -1392.43)],
  ),
  // The same to the left, and finer.
  CarromLesson(
    stage: 2,
    place: 2,
    pieces: [(id: 1, x: 360, y: 200)],
    par: 1,
    answer: [CarromShot(x: 680, y: 860, vx: -829.4, vy: -1907.48)],
  ),
  // Straight on and softly: pulled hard, the striker follows it in.
  CarromLesson(
    stage: 2,
    place: 3,
    pieces: [
      (id: 1, x: 910, y: 130),
      (id: 2, x: 860, y: 370),
      (id: 4, x: 620, y: 500),
    ],
    par: 1,
    answer: [CarromShot(x: 500, y: 860, vx: 570.8, vy: -1021.32)],
  ),
  // Black ones shut the straight way, so it goes by the cushion.
  CarromLesson(
    stage: 2,
    place: 4,
    pieces: [
      (id: 1, x: 50, y: 237),
      (id: 2, x: 116, y: 396),
      (id: 4, x: 179, y: 419),
    ],
    par: 1,
    answer: [CarromShot(x: 272, y: 860, vx: -934.58, vy: -1858.21)],
  ),
  // Behind the baseline a straight hit is a foul: up the board and back.
  CarromLesson(
    stage: 2,
    place: 5,
    pieces: [(id: 1, x: 60, y: 866)],
    par: 1,
    answer: [CarromShot(x: 320, y: 860, vx: -371.91, vy: -2046.48)],
  ),
  // One shot for both: the striker runs on from the first.
  CarromLesson(
    stage: 2,
    place: 6,
    pieces: [
      (id: 1, x: 690, y: 219),
      (id: 3, x: 582, y: 271),
      (id: 2, x: 346, y: 317),
      (id: 4, x: 824, y: 489),
    ],
    par: 1,
    answer: [CarromShot(x: 728, y: 860, vx: -276.02, vy: -1667.31)],
  ),
  // Two that lie close to the same pocket.
  CarromLesson(
    stage: 2,
    place: 7,
    pieces: [
      (id: 1, x: 245, y: 99),
      (id: 3, x: 244, y: 164),
      (id: 2, x: 704, y: 257),
      (id: 4, x: 649, y: 371),
    ],
    par: 2,
    answer: [
      CarromShot(x: 620, y: 860, vx: -767.24, vy: -1505.8),
      CarromShot(x: 620, y: 860, vx: -711.55, vy: -1532.9),
    ],
  ),
  // One behind, one ahead.
  CarromLesson(
    stage: 2,
    place: 8,
    pieces: [
      (id: 1, x: 940, y: 866),
      (id: 3, x: 240, y: 300),
      (id: 2, x: 150, y: 430),
    ],
    par: 2,
    answer: [
      CarromShot(x: 680, y: 860, vx: 371.91, vy: -2046.48),
      CarromShot(x: 500, y: 860, vx: -468.41, vy: -1072.14),
    ],
  ),
  // The front one, full on, and both white ones leave to their sides.
  CarromLesson(
    stage: 2,
    place: 9,
    pieces: [
      (id: 1, x: 472, y: 418),
      (id: 2, x: 430, y: 456),
      (id: 3, x: 392, y: 414),
      (id: 4, x: 434, y: 376),
    ],
    par: 1,
    answer: [CarromShot(x: 500, y: 860, vx: -313.78, vy: -1660.62)],
  ),
  // Three with black ones about.
  CarromLesson(
    stage: 2,
    place: 10,
    pieces: [
      (id: 1, x: 833, y: 139),
      (id: 3, x: 109, y: 376),
      (id: 5, x: 251, y: 254),
      (id: 2, x: 197, y: 95),
      (id: 4, x: 862, y: 457),
    ],
    par: 3,
    answer: [
      CarromShot(x: 500, y: 860, vx: 660.34, vy: -1555.65),
      CarromShot(x: 272, y: 860, vx: -382.84, vy: -1105.59),
      CarromShot(x: 500, y: 860, vx: -591.85, vy: -1582.98),
    ],
  ),
];
