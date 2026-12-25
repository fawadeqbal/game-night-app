import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:gn_core/gn_core.dart';
import 'package:gn_data/gn_data.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:supabase/supabase.dart'
    show PostgresChangeEvent, PostgresChangeFilter, PostgresChangeFilterType;
import 'package:test/test.dart';

import 'harness.dart';

/// The smallest JPEG there is.
final Uint8List _jpeg = base64Decode(
  '/9j/4AAQSkZJRgABAQEASABIAAD/2wBDAP//////////////////////////////////////'
  '////////////////////////////////////////////////wgALCAABAAEBAREA/8QAFBAB'
  'AAAAAAAAAAAAAAAAAAAAAP/aAAgBAQABPxA=',
);

void supportContracts() {
  late Player ali;
  late Player sara;

  /// Answers in the admin panel.
  late Player helper;
  late SupabaseSupportRepository support;

  setUpAll(() async {
    [ali, sara, helper] = await Future.wait([
      Player.join('Ali'),
      Player.join('Sara'),
      Player.join('Helper'),
    ]);
    support = SupabaseSupportRepository(ali.backend);
    await Stack.hire(helper.id, role: 'support');
  });
  tearDownAll(
    () => Future.wait([ali.dispose(), sara.dispose(), helper.dispose()]),
  );

  Future<void> answer(int id, String body, {bool isNote = false}) async =>
      (await helper.backend.run('admin_ticket_reply', {
        'p_id': id,
        'p_body': body,
        'p_note': isNote,
      })).value;

  Future<int> open(String subject, {List<String> pictures = const []}) async =>
      (await support.open(
        topic: SupportTopic.coins,
        subject: subject,
        body: 'I lost 500 coins',
        requestId: support.newRequestId(),
        pictures: pictures,
      )).value;

  test('a ticket from the first word to solved', () async {
    final id = await open('Lost coins');
    final request = support.newRequestId();
    for (var n = 0; n < 2; n++) {
      (await support.reply(id, body: 'In Snakes', requestId: request)).value;
    }
    var thread = (await support.thread(id)).value!;
    expect(thread.ticket.stage, SupportStage.open);
    expect(thread.messages.map((m) => m.body), [
      'I lost 500 coins',
      'In Snakes',
    ]);
    expect(thread.messages.last.requestId, request);

    await answer(id, 'Looks right to me', isNote: true);
    await answer(id, 'They are back');
    final listed = (await support.tickets().load()).value.single;
    expect(listed.isUnread, isTrue);
    expect(listed.stage, SupportStage.waiting);
    thread = (await support.thread(id)).value!;
    expect(thread.messages, hasLength(3), reason: 'no note');
    expect(thread.messages.last.isMine, isFalse);
    expect((await support.tickets().load()).value.single.isUnread, isFalse);

    (await support.solve(id)).value;
    thread = (await support.thread(id)).value!;
    expect(thread.ticket.stage, SupportStage.resolved);
    expect(thread.messages.last.event, SupportEvent.resolved);
  });

  test('nobody else gets at it', () async {
    final id = await open('Only mine');
    final hers = SupabaseSupportRepository(sara.backend);
    expect((await hers.thread(id)).value, isNull);
    expect((await hers.tickets().load()).value, isEmpty);
    final reply = await hers.reply(
      id,
      body: 'Hi',
      requestId: hers.newRequestId(),
    );
    expect(reply.failureOrNull, isA<RuleFailure>());
    for (final name in ['support_tickets', 'support_messages']) {
      final rows = await sara.backend.guard(
        () => sara.backend.client.from(name).select(),
      );
      expect(rows.isOk, isFalse, reason: name);
    }
    for (final name in ['admin_tickets_list', 'admin_ticket_staff']) {
      final list = await sara.backend.run(name);
      expect(list.failureOrNull, isA<RuleFailure>(), reason: name);
    }
  });

  test('pictures are for the player and the team', () async {
    final stray = (await support.addPicture(_jpeg)).value;
    final sent = (await support.addPicture(_jpeg)).value;
    final id = await open('With a picture', pictures: [sent]);
    expect((await support.picture(sent)).value, _jpeg);
    expect((await support.thread(id)).value!.messages.single.pictures, [sent]);
    final team = SupabaseSupportRepository(helper.backend);
    expect((await team.picture(sent)).value, _jpeg);
    final hers = SupabaseSupportRepository(sara.backend);
    expect((await hers.picture(sent)).isOk, isFalse);

    await support.dropPicture(stray);
    expect((await support.picture(stray)).isOk, isFalse);
    await support.dropPicture(sent);
    expect((await support.picture(sent)).isOk, isTrue, reason: 'it was sent');
  }, skip: Stack.hasStorage ? null : 'this stack has no file server');

  test('both sides hear at once, and only of what is theirs', () async {
    final id = await open('Live');
    final heard = <String>[];
    final hers = SupabaseSupportRepository(sara.backend);
    final channel = helper.backend.client.channel('support-staff')
      ..onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: 'support_live',
        filter: const PostgresChangeFilter(
          type: PostgresChangeFilterType.eq,
          column: 'side',
          value: 'staff',
        ),
        callback: (change) => heard.add('staff ${change.newRecord}'),
      )
      ..subscribe();
    final listening = [
      support.changes().listen((_) => heard.add('ali')),
      hers.changes().listen((_) => heard.add('sara')),
    ];
    Future<void> until(String who) async {
      for (var n = 0; n < 100; n++) {
        if (heard.any((line) => line.startsWith(who))) return;
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
      fail('$who heard nothing. Heard: $heard');
    }

    // They speak up when they connect. Wait for that to be over.
    await Future<void>.delayed(const Duration(seconds: 5));
    heard.clear();
    (await support.reply(
      id,
      body: 'Hello?',
      requestId: support.newRequestId(),
    )).value;
    await until('staff');
    // Which one and when, and nothing of what is in it.
    final row = heard.firstWhere((line) => line.startsWith('staff'));
    expect(row, contains('ticket_id: $id'));
    expect(row, contains('user_id: null'));

    await until('ali');
    heard.clear();
    await answer(id, 'Only for the team', isNote: true);
    await until('staff');
    await Future<void>.delayed(const Duration(seconds: 2));
    expect(heard, isNot(contains('ali')));
    await answer(id, 'Hello!');
    await until('ali');
    expect(heard, isNot(contains('sara')));
    await Future.wait([for (final l in listening) l.cancel()]);
    await helper.backend.client.removeChannel(channel);
  }, skip: Stack.hasRealtime ? null : 'this stack has no realtime server');
}
