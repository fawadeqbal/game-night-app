import 'package:fake_async/fake_async.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_voice/gn_voice.dart';
import 'package:test/test.dart';

import 'pretend_phones.dart';

void main() {
  late PretendRoom room;
  setUp(() => room = PretendRoom());

  void inTime(void Function(FakeAsync time) body) => fakeAsync(body);

  Iterable<String> peopleOf(VoiceCall call) =>
      call.state.people.map((person) => '${person.id} ${person.reach.name}');

  test('three phones all hear each other, and one hangs up', () {
    inTime((time) {
      final ali = room.join('ali');
      time.elapse(const Duration(seconds: 1));
      final sara = room.join('sara');
      final omar = room.join('omar');
      time.elapse(const Duration(seconds: 2));
      expect(peopleOf(ali), {'sara connected', 'omar connected'});
      expect(peopleOf(sara), {'ali connected', 'omar connected'});
      expect(ali.state.people.first.name, isNotEmpty);
      expect(ali.state.phase, VoicePhase.on);
      expect(room.phones['ali']!.isInCall, isTrue);
      // Only the lower id offers.
      expect(room.said.where((said) => said.startsWith('sara offer')), isEmpty);

      omar.leave();
      time.elapse(const Duration(seconds: 1));
      expect(peopleOf(ali), ['sara connected']);
      expect(omar.state.end, VoiceEnd.left);
      expect(room.phones['omar']!.isInCall, isFalse);
      expect(room.phones['omar']!.mic!.isClosed, isTrue);
      expect(room.phones['omar']!.links.every((link) => link.isClosed), isTrue);
    });
  });

  test('muting shows on the others, and turns the microphone off', () {
    inTime((time) {
      final ali = room.join('ali');
      final sara = room.join('sara');
      time.elapse(const Duration(seconds: 2));
      sara.setMuted(isMuted: true);
      time.elapse(const Duration(seconds: 1));
      expect(ali.state.people.single.isMuted, isTrue);
      expect(room.phones['sara']!.mic!.isOn, isFalse);
    });
  });

  test('a player muted here is never played, whatever the speaker does', () {
    inTime((time) {
      final ali = room.join('ali')..silence({'sara'});
      room
        ..join('sara')
        ..join('omar');
      time.elapse(const Duration(seconds: 2));
      List<bool> heard() => [
        for (final link in room.phones['ali']!.links) link.isHeard,
      ];
      expect(heard().where((isHeard) => isHeard), hasLength(1));
      ali.setDeaf(isDeaf: true);
      expect(heard(), [false, false]);
      ali
        ..setDeaf(isDeaf: false)
        ..silence(const {});
      expect(heard(), [true, true]);
    });
  });

  test('someone who vanished is let go after a while', () {
    inTime((time) {
      final ali = room.join('ali');
      room.join('sara');
      time.elapse(const Duration(seconds: 2));
      room.cutOff.add('sara');
      room.phones['ali']!.links.single.become(LinkState.disconnected);
      time.elapse(const Duration(seconds: 15));
      expect(peopleOf(ali), ['sara reconnecting']);
      time.elapse(const Duration(seconds: 15));
      expect(ali.state.people, isEmpty);
      // Back in the room, a ping is as good as a hello.
      room.cutOff.clear();
      time.elapse(const Duration(seconds: 30));
      expect(peopleOf(ali), ['sara connected']);
    });
  });

  test(
    'a connection that hangs is restarted, built again, and gets a relay',
    () {
      inTime((time) {
        final ali = room.join(
          'ali',
          servers: const [
            VoiceServer(['stun:one']),
          ],
        );
        room.phones['ali']!.isWalled = true;
        room.join('sara');
        time.elapse(const Duration(seconds: 70));
        expect(peopleOf(ali), ['sara reconnecting']);
        expect(room.phones['ali']!.links.length, greaterThan(1));
        expect(room.phones['ali']!.links.first.offers, greaterThan(1));
        room.phones['ali']!.isWalled = false;
        time.elapse(const Duration(seconds: 30));
        expect(peopleOf(ali), ['sara connected']);
      });
    },
  );

  test('the same player elsewhere ends it here', () {
    inTime((time) {
      final first = room.join('ali');
      time.elapse(const Duration(seconds: 1));
      final second = room.join('ali');
      time.elapse(const Duration(seconds: 1));
      expect(first.state.end, VoiceEnd.elsewhere);
      expect(second.state.phase, VoicePhase.on);
    });
  });

  test('the ninth finds it full', () {
    inTime((time) {
      final all = [for (var i = 0; i < 8; i++) room.join('player$i')];
      time.elapse(const Duration(seconds: 1));
      expect(all.map((call) => call.state.people.length), everyElement(7));
      final late = room.join('zoya');
      time.elapse(const Duration(seconds: 1));
      expect(late.state.end, VoiceEnd.full);
    });
  });

  test('without a microphone one listens, and can try again', () {
    inTime((time) {
      final ali = room.join('ali', mic: MicProblem.refused);
      final sara = room.join('sara');
      time.elapse(const Duration(seconds: 2));
      expect(ali.state.micProblem, MicProblem.refused);
      expect(peopleOf(ali), ['sara connected']);
      expect(sara.state.people.single.isMuted, isTrue);

      room.phones['ali']!.micProblem = null;
      ali.setMuted(isMuted: false);
      time.elapse(const Duration(seconds: 1));
      expect(ali.state.micProblem, isNull);
      expect(ali.state.isMuted, isFalse);
      expect(room.phones['ali']!.links.single.sent, isNotNull);
      expect(sara.state.people.single.isMuted, isFalse);

      // A phone call takes it away.
      room.phones['ali']!.mic!.taken.complete();
      time.elapse(const Duration(seconds: 1));
      expect(ali.state.micProblem, MicProblem.failed);
      expect(sara.state.people.single.isMuted, isTrue);
    });
  });

  test('shows who is talking, and not someone who is muted', () {
    inTime((time) {
      final ali = room.join('ali');
      final sara = room.join('sara');
      time.elapse(const Duration(seconds: 2));
      room.phones['ali']!.links.single.loudness = (mine: .2, theirs: .3);
      time.elapse(const Duration(milliseconds: 500));
      expect(ali.state.isTalking, isTrue);
      expect(ali.state.people.single.isTalking, isTrue);
      sara.setMuted(isMuted: true);
      room.phones['ali']!.links.single.loudness = (mine: 0, theirs: .3);
      time.elapse(const Duration(seconds: 1));
      expect(ali.state.isTalking, isFalse);
      expect(ali.state.people.single.isTalking, isFalse);
    });
  });

  test('nonsense is left out', () {
    inTime((time) {
      final ali = room.join('ali');
      time.elapse(const Duration(seconds: 1));
      ali
        ..receive(const {})
        ..receive(const {'t': 1, 'from': 'sara'})
        ..receive(const {'t': 'offer', 'from': 'aaa', 'sid': 's', 'd': 'x'})
        ..receive(const {'t': 'ice', 'from': 'sara', 'sid': 's', 'd': {}})
        ..receive(const {'t': 'hello', 'from': 'sara', 'at': 'noon'});
      time.elapse(const Duration(seconds: 1));
      expect(ali.state.people, isEmpty);
    });
  });
}
