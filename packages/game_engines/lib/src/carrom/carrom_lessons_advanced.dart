import 'package:gn_game_engines/src/carrom/carrom_physics.dart';
import 'package:gn_game_engines/src/carrom/carrom_training.dart';

/// The queen and her cover, clusters, and clearing the board.
const advancedLessons = <CarromLesson>[
  // The queen, then a white one to cover her.
  CarromLesson(
    stage: 3,
    place: 1,
    pieces: [
      (id: 0, x: 864, y: 463),
      (id: 1, x: 90, y: 372),
      (id: 2, x: 918, y: 476),
      (id: 4, x: 752, y: 106),
    ],
    par: 2,
    answer: [
      CarromShot(x: 728, y: 860, vx: 564.13, vy: -1593.06),
      CarromShot(x: 272, y: 860, vx: -428.81, vy: -1088.59),
    ],
  ),
  // She and her cover in one shot.
  CarromLesson(
    stage: 3,
    place: 2,
    pieces: [
      (id: 0, x: 881, y: 132),
      (id: 1, x: 853, y: 183),
      (id: 2, x: 70, y: 303),
    ],
    par: 1,
    answer: [CarromShot(x: 500, y: 860, vx: 777.74, vy: -1500.41)],
  ),
  // The queen out of a cluster.
  CarromLesson(
    stage: 3,
    place: 3,
    pieces: [
      (id: 0, x: 346, y: 345),
      (id: 1, x: 292, y: 332),
      (id: 3, x: 331, y: 292),
      (id: 2, x: 886, y: 441),
    ],
    par: 3,
    answer: [
      CarromShot(x: 380, y: 860, vx: -217.66, vy: -1675.92),
      CarromShot(x: 272, y: 860, vx: -411.65, vy: -1095.19),
      CarromShot(x: 272, y: 860, vx: -203.17, vy: -1152.23),
    ],
  ),
  // The white one looks easier, but it can't go first.
  CarromLesson(
    stage: 3,
    place: 4,
    pieces: [
      (id: 0, x: 750, y: 204),
      (id: 1, x: 148, y: 289),
      (id: 2, x: 194, y: 239),
      (id: 4, x: 62, y: 395),
    ],
    par: 2,
    answer: [
      CarromShot(x: 500, y: 860, vx: 530.65, vy: -1604.53),
      CarromShot(x: 380, y: 860, vx: -432.6, vy: -1087.09),
    ],
  ),
  // Three that touch: the first shot has to open them.
  CarromLesson(
    stage: 3,
    place: 5,
    pieces: [
      (id: 1, x: 507, y: 278),
      (id: 3, x: 452, y: 268),
      (id: 5, x: 488, y: 225),
    ],
    par: 3,
    answer: [
      CarromShot(x: 500, y: 860, vx: -47.19, vy: -1689.34),
      CarromShot(x: 500, y: 860, vx: -538.43, vy: -1038.74),
      CarromShot(x: 380, y: 860, vx: -472.15, vy: -1070.5),
    ],
  ),
  // The queen lies behind the baseline.
  CarromLesson(
    stage: 3,
    place: 6,
    pieces: [
      (id: 0, x: 60, y: 866),
      (id: 1, x: 820, y: 330),
      (id: 2, x: 700, y: 440),
    ],
    par: 2,
    answer: [
      CarromShot(x: 320, y: 860, vx: -371.91, vy: -2046.48),
      CarromShot(x: 620, y: 860, vx: 566.91, vy: -1592.08),
    ],
  ),
  // Three with black ones close by.
  CarromLesson(
    stage: 3,
    place: 7,
    pieces: [
      (id: 1, x: 859, y: 359),
      (id: 3, x: 150, y: 348),
      (id: 5, x: 245, y: 190),
      (id: 2, x: 306, y: 430),
      (id: 4, x: 291, y: 93),
    ],
    par: 3,
    answer: [
      CarromShot(x: 728, y: 860, vx: 283.05, vy: -1135.25),
      CarromShot(x: 380, y: 860, vx: -483.33, vy: -1065.5),
      CarromShot(x: 620, y: 860, vx: -782.97, vy: -1497.68),
    ],
  ),
  // Four in four shots.
  CarromLesson(
    stage: 3,
    place: 8,
    pieces: [
      (id: 1, x: 860, y: 275),
      (id: 3, x: 841, y: 446),
      (id: 5, x: 794, y: 80),
      (id: 8, x: 688, y: 384),
      (id: 2, x: 754, y: 316),
      (id: 4, x: 310, y: 223),
      (id: 6, x: 331, y: 520),
    ],
    par: 4,
    answer: [
      CarromShot(x: 500, y: 860, vx: 620.01, vy: -992.22),
      CarromShot(x: 620, y: 860, vx: 572.58, vy: -1020.32),
      CarromShot(x: 380, y: 860, vx: 730.22, vy: -1524.1),
      CarromShot(x: 500, y: 860, vx: 644.06, vy: -976.77),
    ],
  ),
  // The end of a board, with the queen.
  CarromLesson(
    stage: 3,
    place: 9,
    pieces: [
      (id: 0, x: 327, y: 97),
      (id: 1, x: 208, y: 256),
      (id: 3, x: 834, y: 430),
      (id: 5, x: 717, y: 346),
      (id: 2, x: 606, y: 266),
      (id: 4, x: 579, y: 514),
    ],
    par: 4,
    answer: [
      CarromShot(x: 728, y: 860, vx: 261.2, vy: -1140.47),
      CarromShot(x: 620, y: 860, vx: 220.59, vy: -1675.54),
      CarromShot(x: 728, y: 860, vx: -983.79, vy: -1374.14),
      CarromShot(x: 380, y: 860, vx: -403.12, vy: -1641.22),
    ],
  ),
  // The queen in the middle, four white ones and five shots.
  CarromLesson(
    stage: 3,
    place: 10,
    pieces: [
      (id: 0, x: 500, y: 500),
      (id: 1, x: 201, y: 82),
      (id: 3, x: 193, y: 284),
      (id: 5, x: 140, y: 63),
      (id: 8, x: 918, y: 129),
      (id: 2, x: 63, y: 349),
      (id: 4, x: 871, y: 353),
      (id: 6, x: 535, y: 171),
    ],
    par: 5,
    answer: [
      CarromShot(x: 500, y: 860, vx: 570.8, vy: -1021.32),
      CarromShot(x: 500, y: 860, vx: -785.58, vy: -1496.32),
      CarromShot(x: 380, y: 860, vx: 411.71, vy: -1639.08),
      CarromShot(x: 500, y: 860, vx: -714.22, vy: -1531.66),
      CarromShot(x: 728, y: 860, vx: -969.34, vy: -1384.37),
    ],
  ),
];
