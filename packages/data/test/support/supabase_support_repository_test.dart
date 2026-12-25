import 'package:gn_core/gn_core.dart';
import 'package:gn_data/gn_data.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:test/test.dart';

import '../helpers.dart';

void main() {
  final ticket = {
    'id': 1001,
    'topic': 'coins',
    'subject': 'Lost coins',
    'status': 'waiting',
    'created_at': '2026-12-22T09:00:00Z',
    'last_at': '2026-12-22T09:05:00Z',
    'unread': true,
    'seen_at': null,
  };

  Map<String, Object?> message(int id, String kind, String body) => {
    'id': id,
    'mine': false,
    'kind': kind,
    'body': body,
    'files': <String>[],
    'at': '2026-12-22T09:05:00Z',
    'request': null,
  };

  test('a ticket about something newer than this app', () async {
    final support = SupabaseSupportRepository(
      fakeBackend(
        (request) async => json(request, [
          {...ticket, 'topic': 'billing', 'status': 'on_hold'},
        ]),
      ),
    );
    final row = (await support.tickets().load()).value.single;
    expect(row.topic, SupportTopic.other);
    expect(row.stage, SupportStage.inProgress);
    expect(row.isUnread, isTrue);
    expect(row.seenAt, isNull);
  });

  test('what happened stands between the messages', () async {
    final support = SupabaseSupportRepository(
      fakeBackend(
        (request) async => json(request, {
          ...ticket,
          'messages': [
            message(1, 'message', 'Which game?'),
            message(2, 'status', 'resolved'),
            message(3, 'status', 'something newer'),
          ],
        }),
      ),
    );
    final thread = (await support.thread(1001)).value!;
    expect(thread.messages.map((m) => m.id), [1, 2]);
    expect(thread.messages.first.body, 'Which game?');
    expect(thread.messages.last.event, SupportEvent.resolved);
    expect(thread.messages.last.body, isEmpty);
  });

  test('a ticket of someone else is not there', () async {
    final support = SupabaseSupportRepository(
      fakeBackend((request) async => json(request, null)),
    );
    expect((await support.thread(7)).value, isNull);
  });

  test('what is sent', () async {
    final sent = <Object?>[];
    final support = SupabaseSupportRepository(
      fakeBackend((request) async {
        sent
          ..add(request.url.pathSegments.last)
          ..add(bodyOf(request));
        return json(request, 1001);
      }),
    );
    final id = await support.open(
      topic: SupportTopic.bug,
      subject: 'Black board',
      body: 'After an update',
      requestId: 'r1',
    );
    expect(id.value, 1001);
    expect(sent, [
      'support_open',
      {
        'p_topic': 'bug',
        'p_subject': 'Black board',
        'p_body': 'After an update',
        'p_files': <Object?>[],
        'p_request': 'r1',
      },
    ]);
  });
}
