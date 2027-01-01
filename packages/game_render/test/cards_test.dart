import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/gn_game_render.dart';

void main() {
  group('a hand', () {
    for (final width in [292.0, 335.0, 366.0, 388.0]) {
      test('of up to 30 cards fits on $width, every corner in sight', () {
        for (var count = 1; count <= 30; count++) {
          final layout = HandLayout(count, width, keep: 13);
          final height = layout.card * cardHeight;
          final seen = <Offset>{};
          for (var at = 0; at < count; at++) {
            final spot = layout.at(at);
            expect(seen.add(spot), isTrue, reason: 'two in one place');
            expect(spot.dx, greaterThanOrEqualTo(-.01));
            expect(spot.dx + layout.card, lessThanOrEqualTo(width + .01));
            expect(spot.dy, greaterThanOrEqualTo(HandLayout.rise - .01));
            expect(spot.dy + height, lessThanOrEqualTo(layout.height + .01));
            // What is left of a card under its neighbour can still be tapped.
            if (at > 0 && layout.at(at - 1).dy == spot.dy) {
              expect(
                spot.dx - layout.at(at - 1).dx,
                greaterThan(24),
                reason: '$count cards on $width',
              );
            }
          }
        }
      });
    }

    test('keeps its height while cards are played', () {
      expect(
        HandLayout(3, 366, keep: 13).height,
        HandLayout(13, 366, keep: 13).height,
      );
    });
  });

  group('round the table', () {
    const seat = Size(80, 82);
    for (final size in const [Size(296, 250), Size(335, 300), Size(366, 440)]) {
      for (var players = 3; players <= 6; players++) {
        test('$players seats at $size lie apart and on the table', () {
          final spots = CardSpots(size, players: players, seat: seat);
          final boxes = [
            for (var place = 1; place < players; place++)
              Rect.fromCenter(
                center: spots.seatAt(place),
                width: seat.width,
                height: seat.height,
              ),
          ];
          for (final (at, box) in boxes.indexed) {
            expect(box.left, greaterThanOrEqualTo(-.01));
            expect(box.right, lessThanOrEqualTo(size.width + .01));
            expect(box.top, greaterThanOrEqualTo(-.01));
            expect(box.bottom, lessThanOrEqualTo(size.height + .01));
            for (final other in boxes.skip(at + 1)) {
              expect(box.deflate(1).overlaps(other), isFalse);
            }
          }
          // The next player is on the right.
          expect(spots.seatAt(1).dx, greaterThan(size.width / 2));
          expect(spots.seatAt(0).dy, greaterThan(size.height));
        });
      }
    }
  });

  group('the film of a trick', () {
    test('a card lands, and the next one can be played soon', () {
      const film = TrickFilm();
      expect(film.at(Duration.zero).fly, 0);
      expect(film.at(film.landing), (fly: 1.0, sweep: 0.0));
      expect(film.total, lessThan(const Duration(milliseconds: 500)));
    });

    test('a full one stays to be seen, and then goes', () {
      const film = TrickFilm(isFull: true);
      expect(film.at(const Duration(milliseconds: 900)).sweep, 0);
      expect(film.at(film.end).sweep, 1);
      expect(film.total, film.end);
    });

    test('the end of a hand can be read', () {
      const film = TrickFilm(isFull: true, isHandOver: true);
      expect(film.total - film.end, greaterThan(const Duration(seconds: 3)));
    });
  });

  group('the film of a pile', () {
    test('nobody sees a card before it is turned over', () {
      const play = PileFilm(BluffPlayed(count: 2, rank: 13));
      expect(play.at(play.total).flip, 0);
      final call = PileFilm(
        BluffCalled(
          of: 0,
          shown: [PlayingCard.of('AS')],
          isLie: true,
          to: 0,
          pile: 4,
        ),
      );
      expect(call.at(Duration.zero).flip, 0);
      expect(call.at(call.landing), (fly: 1.0, flip: 1.0, sweep: 0.0));
      expect(call.at(call.end).sweep, 1);
      expect(
        call.end - call.landing,
        greaterThan(const Duration(seconds: 2)),
        reason: 'time to see what they were',
      );
    });
  });
}
