import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import 'package:fake_async/fake_async.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_data/gn_data.dart';
import 'package:gn_data/src/nearby/close/close_parcels.dart';
import 'package:gn_data/src/nearby/close/close_sense.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:test/test.dart';

final class _Clock implements Clock {
  _Clock(this._time);

  final FakeAsync _time;

  @override
  DateTime now() => DateTime(2026, 12, 22).add(_time.elapsed);
}

/// Phones and how strongly each comes in at the others.
final class _Air {
  _Air(this.time);

  final FakeAsync time;
  final radios = <_Radio>[];

  /// How strong [of] is at [at], when that isn't [everywhere].
  final strengths = <(_Radio of, _Radio at), int>{};
  int everywhere = -45;

  _Radio phone() {
    final radio = _Radio(this);
    radios.add(radio);
    return radio;
  }

  void pass(Duration duration) {
    const step = Duration(milliseconds: 200);
    for (var gone = Duration.zero; gone < duration; gone += step) {
      for (final of in radios) {
        for (final at in radios) {
          final code = of.code;
          if (of == at || code == null || at.code == null) continue;
          at.events_.add(CloseSeen(code, strengths[(of, at)] ?? everywhere));
        }
      }
      time.elapse(step);
    }
  }
}

final class _Radio implements CloseRadio {
  _Radio(this._air);

  final _Air _air;
  // ignore: close_sinks, as long as the test
  final events_ = StreamController<CloseEvent>.broadcast();
  final codes = <String>[];
  NearbyAccess allowed = NearbyAccess.ready;
  String? code;
  int failures = 0;
  int handed = 0;

  @override
  Future<NearbyAccess> access() async => allowed;
  @override
  Future<NearbyAccess> askAccess() async => allowed = NearbyAccess.ready;
  @override
  Stream<CloseEvent> get events => events_.stream;

  @override
  Future<void> start(String code) async => codes.add(this.code = code);
  @override
  Future<void> stop() async => code = null;

  @override
  Future<void> say(String code, Uint8List bytes) async {
    expect(bytes.length, lessThanOrEqualTo(CloseRadio.mostBytes));
    await Future<void>.delayed(const Duration(milliseconds: 30));
    if (failures > 0) {
      failures--;
      throw StateError('not sent');
    }
    handed++;
    _air.radios
        .singleWhere((radio) => radio.code == code)
        .events_
        .add(CloseHeard(bytes));
  }
}

const _ali = CloseCard(userId: 'ali', name: 'Ali');
const _sara = CloseCard(userId: 'sara', name: 'سارہ');
const _second = Duration(seconds: 1);

/// A phone with the app open, and what it shows.
final class _Phone {
  _Phone(_Air air, CloseCard card) : radio = air.phone() {
    finder = BluetoothFinder(
      radio,
      clock: _Clock(air.time),
      chance: Random(Object.hashAll(card.userId.codeUnits)),
    );
    listening = finder.around(card).listen((result) {
      switch (result) {
        case Ok(:final value):
          phones = value;
        case Err(:final failure):
          problem = failure;
      }
    });
    finder.notes.listen((note) => heard.add((note.$1.card.name, note.$2)));
    finder.bumps.listen((phone) => bumped.add(phone.card.userId));
  }

  final _Radio radio;
  late final BluetoothFinder finder;
  // ignore: cancel_subscriptions, some tests do
  late final StreamSubscription<Object?> listening;
  List<ClosePhone>? phones;
  Failure? problem;
  final heard = <(String, NearbyNote)>[];
  final bumped = <String>[];

  void knock() => radio.events_.add(const CloseKnocked());

  Iterable<String> get names => phones!.map((phone) => phone.card.name);
}

void main() {
  void inAir(void Function(_Air air) body) =>
      fakeAsync((time) => body(_Air(time)));

  test('two phones held together see each other within three seconds', () {
    inAir((air) {
      final ali = _Phone(air, _ali);
      final sara = _Phone(air, _sara);
      air.pass(_second * 3);
      expect(ali.phones!.single.card, _sara);
      expect(sara.phones!.single.card, _ali);
    });
  });

  test('phones across the room show and hand over nothing', () {
    inAir((air) {
      air.everywhere = -80;
      final ali = _Phone(air, _ali);
      final sara = _Phone(air, _sara);
      air.pass(_second * 10);
      expect(ali.phones, isEmpty);
      expect(ali.radio.handed + sara.radio.handed, 0);
    });
  });

  test('both see each other when only one comes in well', () {
    inAir((air) {
      final ali = _Phone(air, _ali);
      final sara = _Phone(air, _sara);
      air.strengths[(ali.radio, sara.radio)] = -62;
      air.pass(_second * 3);
      expect(ali.names, [_sara.name]);
      expect(sara.names, [_ali.name]);
    });
  });

  test('only the one next to you, in a full room', () {
    inAir((air) {
      final ali = _Phone(air, _ali);
      final sara = _Phone(air, _sara);
      final omar = _Phone(air, const CloseCard(userId: 'omar', name: 'Omar'));
      for (final far in [ali, sara]) {
        air.strengths[(omar.radio, far.radio)] = -78;
        air.strengths[(far.radio, omar.radio)] = -78;
      }
      air.pass(_second * 3);
      expect(ali.names, [_sara.name]);
      expect(omar.phones, isEmpty);
    });
  });

  test('a phone that is taken away goes, and comes back', () {
    inAir((air) {
      final ali = _Phone(air, _ali);
      final sara = _Phone(air, _sara);
      air
        ..pass(_second * 3)
        ..everywhere = -90
        ..pass(_second * 3);
      expect(ali.phones, isEmpty);
      air
        ..everywhere = -45
        ..pass(_second * 3);
      expect(ali.names, [_sara.name]);
      unawaited(sara.listening.cancel());
      air.pass(_second * 6);
      expect(ali.phones, isEmpty);
      expect(sara.radio.code, isNull);
    });
  });

  test('a card that does not arrive is handed over again', () {
    inAir((air) {
      final ali = _Phone(air, _ali);
      final sara = _Phone(air, _sara);
      ali.radio.failures = 2;
      air.pass(_second * 4);
      expect(sara.names, [_ali.name]);
    });
  });

  test('notes of any length arrive whole and in order', () {
    inAir((air) {
      final ali = _Phone(air, _ali);
      final sara = _Phone(air, _sara);
      air.pass(_second * 3);
      final long = 'آ' * 300;
      unawaited(ali.finder.tell(ali.phones!.single, {'say': long}));
      unawaited(ali.finder.tell(ali.phones!.single, {'say': 'two'}));
      air.pass(_second * 2);
      expect(sara.heard.map((note) => note.$1), [_ali.name, _ali.name]);
      expect(sara.heard.map((note) => note.$2['say']), [long, 'two']);
    });
  });

  test('two pairs that bump in one room each get the right partner', () {
    inAir((air) {
      final [ali, sara, omar, zoya] = [
        for (final id in ['ali', 'sara', 'omar', 'zoya'])
          _Phone(air, CloseCard(userId: id, name: id)),
      ];
      air.pass(_second * 3);
      expect(ali.phones, hasLength(3));
      ali.knock();
      air.time.elapse(const Duration(milliseconds: 60));
      sara.knock();
      air.time.elapse(const Duration(milliseconds: 500));
      omar.knock();
      zoya.knock();
      air.pass(_second);
      expect(ali.bumped, ['sara']);
      expect(sara.bumped, ['ali']);
      expect(omar.bumped, ['zoya']);
      expect(zoya.bumped, ['omar']);
      // And again later.
      air.pass(_second * 2);
      sara.knock();
      ali.knock();
      air.pass(_second);
      expect(ali.bumped, ['sara', 'sara']);
    });
  });

  test('one knock alone is no bump', () {
    inAir((air) {
      final ali = _Phone(air, _ali);
      final sara = _Phone(air, _sara);
      air.pass(_second * 3);
      ali.knock();
      air.pass(_second);
      sara.knock();
      air.pass(_second);
      expect(ali.bumped + sara.bumped, isEmpty);
    });
  });

  test('says when a note did not arrive', () {
    inAir((air) {
      final ali = _Phone(air, _ali);
      _Phone(air, _sara);
      air.pass(_second * 3);
      ali.radio.failures = 1;
      bool? hasArrived;
      unawaited(
        ali.finder
            .tell(ali.phones!.single, {'say': 'hi'})
            .then((answer) => hasArrived = answer),
      );
      air.pass(_second);
      expect(hasArrived, isFalse);
    });
  });

  test('shows another code every ten minutes, but not in the middle', () {
    inAir((air) {
      final ali = _Phone(air, _ali);
      air.pass(const Duration(minutes: 11));
      expect(ali.radio.codes, hasLength(2));
      _Phone(air, _sara);
      air.pass(const Duration(minutes: 11));
      expect(ali.radio.codes, hasLength(2));
    });
  });

  test('says when it may not look', () {
    inAir((air) {
      final radio = air.phone()..allowed = NearbyAccess.refused;
      Object? answer;
      BluetoothFinder(radio).around(_ali).listen((result) => answer = result);
      air.pass(_second);
      expect(answer, isA<Err<List<ClosePhone>>>());
      expect(radio.codes, isEmpty);
    });
  });

  test('one strong moment is not close, and a weak one changes nothing', () {
    final start = DateTime(2026);
    var at = start;
    final sense = CloseSense();
    void see(int strength) {
      at = at.add(const Duration(milliseconds: 200));
      sense.see(strength, at);
    }

    see(-80);
    see(-40);
    see(-80);
    expect(sense.isClose(at), isFalse);
    for (var i = 0; i < 8; i++) {
      see(-45);
    }
    expect(sense.isClose(at), isTrue);
    see(-90);
    expect(sense.isClose(at), isTrue);
    expect(sense.isClose(at.add(const Duration(seconds: 5))), isFalse);
  });

  group('a mailbox', () {
    final pieces = CloseParcels.cut('ABCDEFGH', 7, {'say': 'a' * 400});

    test('waits for the last piece', () {
      final mail = CloseMailbox();
      expect(pieces, hasLength(3));
      expect(mail.take(pieces[0]), ('ABCDEFGH', null));
      expect(mail.take(pieces[1]), ('ABCDEFGH', null));
      expect(mail.take(pieces[2])!.$2, {'say': 'a' * 400});
    });

    test('drops a note with a hole in it', () {
      final mail = CloseMailbox()..take(pieces[0]);
      expect(mail.take(pieces[2])!.$2, isNull);
      expect(mail.take(pieces[1])!.$2, isNull);
    });

    test('takes nothing that is not ours', () {
      final mail = CloseMailbox();
      expect(mail.take(Uint8List(3)), isNull);
      expect(mail.take(Uint8List(40)), isNull);
      final broken = Uint8List.fromList([...pieces.last]);
      broken[9] = 9;
      expect(mail.take(broken), isNull);
    });
  });
}
