import 'dart:math';

import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:test/test.dart';

ArcheryFlight _fly(
  int distance, {
  int seed = 1,
  ArcheryWind wind = const ArcheryWind(0),
  int x = 0,
  int y = 0,
  int held = 1500,
  int pull = 1000,
  int hands = ArcheryShot.lively,
}) => ArcheryFlight.of(
  ArcheryShot(x: x, y: y, held: held, pull: pull, hands: hands),
  target: ArcheryTarget.at(distance),
  wind: wind,
  seed: seed,
);

void main() {
  test('arrows land where they do on the server', () {
    (int?, int?) at(ArcheryFlight flight) => (flight.x, flight.z);
    // The same ones stand in tests/sql/archery.sql of the server.
    expect(at(_fly(10)), (72, 29));
    expect(
      at(
        _fly(
          35,
          seed: 20270102,
          wind: const ArcheryWind(50, -10),
          x: -3000,
          y: 1200,
          held: 2750,
        ),
      ),
      (346, 216),
    );
    expect(
      at(
        _fly(
          50,
          seed: 2147482999,
          wind: const ArcheryWind(-32, 10),
          x: 2500,
          y: -800,
          held: 1180,
          pull: 960,
        ),
      ),
      (-66, -3087),
    );
    expect(
      at(
        _fly(
          90,
          seed: 987654321,
          wind: const ArcheryWind(32, 3),
          x: -6000,
          y: 2100,
          held: 8999,
        ),
      ),
      (-9, 640),
    );
    final short = _fly(
      70,
      seed: 7,
      wind: const ArcheryWind(11, -7),
      held: 1000,
      pull: 350,
    );
    expect(at(short), (null, null));
    expect([short.points, short.isStopped], [0, false]);
  });

  test('calm hands land where they do on the server', () {
    (int?, int?) at(ArcheryFlight flight) => (flight.x, flight.z);
    const hands = ArcheryShot.calm;
    expect(
      at(
        _fly(
          35,
          seed: 20270102,
          wind: const ArcheryWind(30, -10),
          x: -3000,
          y: 1200,
          held: 2750,
          hands: hands,
        ),
      ),
      (-243, 313),
    );
    expect(
      at(
        _fly(
          50,
          seed: 2147482999,
          wind: const ArcheryWind(-18, 10),
          x: 2500,
          y: -800,
          held: 480,
          hands: hands,
        ),
      ),
      (395, -310),
    );
    expect(
      at(
        _fly(
          90,
          seed: 987654321,
          wind: const ArcheryWind(18, 3),
          x: -6000,
          y: 2100,
          held: 8999,
          hands: hands,
        ),
      ),
      (-2389, 1715),
    );
  });

  test('with calm hands the middle is a ten at every distance', () {
    for (final target in ArcheryTarget.all) {
      for (var seed = 1; seed < 60; seed++) {
        for (final held in const [0, 550, 1500, 3000, 4500]) {
          final flight = _fly(
            target.distance,
            seed: seed,
            held: held,
            hands: ArcheryShot.calm,
          );
          expect(flight.points, 10, reason: '${target.distance} m, $held ms');
        }
      }
    }
  });

  test('the wind never takes a well aimed arrow off the face', () {
    for (final target in ArcheryTarget.all) {
      final isFar = target.distance >= 40;
      final most = ArcheryEngine.strongest(isFar: isFar);
      final flight = _fly(target.distance, wind: ArcheryWind(most));
      expect(flight.points, greaterThanOrEqualTo(4), reason: '$target');
    }
  });

  test('in still air the ring shows where the arrow lands', () {
    for (final target in ArcheryTarget.all) {
      for (var seed = 1; seed < 40; seed++) {
        final (swayX, swayY) = ArcherySway(seed).at(2000);
        final flight = _fly(
          target.distance,
          seed: seed,
          held: 2000,
          x: -swayX,
          y: -swayY,
        );
        expect(
          ArcheryTarget.distanceOf(flight.x!, flight.z!),
          lessThan(20),
          reason: '${target.distance} m',
        );
        expect(flight.points, 10);
      }
    }
  });

  test('wind moves it to where it blows, and more the further it flies', () {
    var before = 0;
    for (final distance in ArcheryTarget.far) {
      final calm = _fly(distance);
      final right = _fly(distance, wind: const ArcheryWind(30));
      final left = _fly(distance, wind: const ArcheryWind(-30));
      final drift = right.x! - calm.x!;
      expect(drift, greaterThan(before));
      expect(calm.x! - left.x!, closeTo(drift, 3));
      before = drift;
    }
    expect(before, inInclusiveRange(4000, 6500));
  });

  test('the hands are calm at first and tire', () {
    double most(int from, int to) {
      var most = 0.0;
      for (var seed = 1; seed < 60; seed++) {
        for (var ms = from; ms < to; ms += 50) {
          final (x, y) = ArcherySway(seed).at(ms);
          most = max(most, sqrt(x * x + y * y));
        }
      }
      return most;
    }

    final calm = most(ArcherySway.full, ArcherySway.steady);
    expect(calm, lessThan(1900));
    expect(most(8000, ArcherySway.longest), greaterThan(calm * 2));
  });

  test('points from the middle out, and the line counts for more', () {
    final near = ArcheryTarget.at(20);
    expect(near.points(0, 0), 10);
    expect([near.isInnerTen(0, 177), near.isInnerTen(0, 178)], [true, false]);
    expect([near.points(327, 0), near.points(-328, 0)], [10, 9]);
    expect([near.points(0, -3027), near.points(0, -3028)], [1, 0]);
    expect(ArcheryTarget.at(70).points(0, 3027), 6);
  });

  test('what nobody can do with a bow is no shot', () {
    bool can({int x = 0, int held = 1500, int pull = 1000}) =>
        ArcheryShot(x: x, y: 0, held: held, pull: pull).isPossible;
    expect(can(), isTrue);
    expect(can(x: 60001), isFalse);
    expect(
      [can(held: -1), can(held: 9000), can(held: 9001)],
      [false, true, false],
    );
    expect(
      [can(pull: 349), can(pull: 350), can(pull: 1001)],
      [false, true, false],
    );
  });
}
