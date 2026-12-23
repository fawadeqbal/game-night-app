import 'package:gn_core/gn_core.dart';
import 'package:gn_data/gn_data.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:test/test.dart';

import '../sample_answers.dart';
import 'fake_app.dart';

Map<String, Object?> _friend(String id, String relation) => {
  'friendship_id': 'f-$id',
  'user_id': id,
  'name': id,
  'relation': relation,
  'since': '2026-12-01T00:00:00Z',
  'games_together': 0,
};

Map<String, Object?> _note(int id, {bool read = false, String? href}) => {
  'id': id,
  'cat': 'games',
  'kind': 'turn',
  'title': 'Your turn',
  'at': '2026-12-22T10:00:00Z',
  'read': read,
  'href': href,
};

void main() {
  late FakeApp app;
  late LocalOutbox outbox;
  late SupabaseStoreRepository store;
  late SupabaseProgressRepository progress;
  late SupabaseFriendsRepository friends;
  late SupabaseNotificationsRepository inbox;
  late List<Map<String, Object?>> sent;
  late List<RefusedAction> refused;

  /// What the server says to an action, by name. It takes the others.
  late Map<String, Object?> says;

  setUp(() async {
    app = FakeApp();
    outbox = LocalOutbox(app.backend);
    store = SupabaseStoreRepository(app.backend);
    progress = SupabaseProgressRepository(app.backend);
    friends = SupabaseFriendsRepository(app.backend);
    inbox = SupabaseNotificationsRepository(app.backend);
    sent = [];
    refused = [];
    says = {};
    app.answers['act_once'] = (params) {
      final action = params['p_action']! as String;
      if (says.containsKey(action)) return says[action];
      sent.add(params);
      return true;
    };
    outbox.refused.listen(refused.add);
    await app.signIn('me');
    app.answers['my_progress'] = (_) => progressAnswer(coins: 40);
    await progress.mine().load();
  });
  tearDown(() async {
    await outbox.dispose();
    await app.dispose();
  });

  Future<String?> dice() async =>
      (await progress.mine().watch().first)?.value.equipped['dice'];

  test('a look is worn at once, and sent when there is a connection', () async {
    app.network.isOnline = false;
    await store.wear(const LookId('dice', 'ruby'));
    expect(await dice(), 'ruby');
    expect(await outbox.watchWaiting().first, 1);
    expect((await outbox.flush()).isOk, isFalse);
    expect(await outbox.watchWaiting().first, 1);

    app.network.isOnline = true;
    expect((await outbox.flush()).isOk, isTrue);
    expect(sent.single['p_params'], {'p_kind': 'dice', 'p_id': 'ruby'});
    expect(await outbox.watchWaiting().first, 0);
    expect(await dice(), 'ruby');
  });

  test('an action keeps its id when it is sent again', () async {
    final ids = <Object?>[];
    app.answers['act_once'] = (params) {
      ids.add(params['p_request_id']);
      // The answer gets lost the first time.
      return ids.length == 1 ? const Refusal('gone', code: '503') : false;
    };
    await store.wear(const LookId('dice', 'ruby'));
    expect((await outbox.flush()).isOk, isFalse);
    expect((await outbox.flush()).isOk, isTrue);
    expect(ids, hasLength(2));
    expect(ids.toSet(), hasLength(1));
  });

  test('actions are sent in the order they were made', () async {
    await friends.request('a', name: 'Ali');
    await friends.remove('a');
    await friends.request('a', name: 'Ali');
    await outbox.flush();
    expect(sent.map((s) => s['p_action']), [
      'friend_request',
      'friend_remove',
      'friend_request',
    ]);
  });

  test('a refused action is told, undone, and lets the next one by', () async {
    says['shop_equip'] = const Refusal("You haven't unlocked this yet");
    final outdated = <String>[];
    app.copies.outdated.listen(outdated.add);
    await store.wear(const LookId('dice', 'ruby'));
    await inbox.markRead([1]);
    await outbox.flush();
    await pumpEventQueue();
    expect(refused.single.action, 'shop_equip');
    expect(refused.single.failure, isA<RuleFailure>());
    expect(sent, hasLength(1));
    expect(outdated, contains('my_progress'));
  });

  test('one that keeps failing goes after three tries', () async {
    says['shop_equip'] = const Refusal('column does not exist', code: '42703');
    await store.wear(const LookId('dice', 'ruby'));
    expect((await outbox.flush()).isOk, isFalse);
    expect((await outbox.flush()).isOk, isFalse);
    expect(refused, isEmpty);
    expect((await outbox.flush()).isOk, isTrue);
    await pumpEventQueue();
    expect(refused, hasLength(1));
  });

  test('an answer from before the action does not take it back', () async {
    final early = app.copies.asking('my_progress', const {}, 'me');
    await store.wear(const LookId('dice', 'ruby'));
    await app.copies.keep(early, progressAnswer(coins: 40), 'me');
    expect(await dice(), 'ruby');
  });

  test('an answer from before the server knew does not take it off', () async {
    app.network.isOnline = false;
    await store.wear(const LookId('dice', 'ruby'));
    await outbox.flush();

    // The connection is back, and something else asks first.
    app.network.isOnline = true;
    await progress.mine().load();
    expect(await dice(), 'ruby');

    // One that left before the action, and comes after it.
    final slow = app.copies.asking('my_progress', const {}, 'me');
    await outbox.flush();
    await app.copies.keep(slow, progressAnswer(coins: 40), 'me');
    expect(await dice(), 'ruby');
  });

  test('others are told of a look once the server has it', () async {
    var told = 0;
    app.copies.restyled.listen((_) => told++);
    await store.wear(const LookId('dice', 'ruby'));
    await pumpEventQueue();
    expect(told, 0);
    await outbox.flush();
    await pumpEventQueue();
    expect(told, 1);

    says['shop_equip'] = const Refusal("You haven't unlocked this yet");
    await store.wear(const LookId('dice', 'gold'));
    await outbox.flush();
    await pumpEventQueue();
    expect(told, 1);
  });

  test('friends change at once', () async {
    app.answers['friends_list'] = (_) => [
      _friend('ali', 'received'),
      _friend('sara', 'received'),
      _friend('omar', 'friend'),
    ];
    await friends.all().load();
    await friends.request('ali', name: 'Ali');
    await friends.respond('f-sara', accept: false);
    await friends.remove('omar');
    await friends.request('zain', name: 'Zain');
    final people = (await friends.all().watch().first)!.value;
    expect(
      {for (final person in people) person.name: person.relation},
      {'ali': Relation.friend, 'Zain': Relation.sent},
    );
  });

  group('inbox', () {
    setUp(
      () => app.copies.inbox.saveNotifications([
        _note(1, href: '#/room/A'),
        _note(2),
        _note(3, read: true),
      ]),
    );

    Future<int?> unread() async =>
        (await inbox.watchUnread().first)[NotificationCategory.games];
    Future<List<int>> ids() async => [
      for (final n in await inbox.watch().first) n.id,
    ];

    test('reading all stops at the newest on this phone', () async {
      await inbox.markAllRead();
      expect(await unread(), 0);
      await outbox.flush();
      expect(sent.single['p_params'], {'p_upto': 2, 'p_cat': null});
    });

    test('arriving somewhere reads what leads there', () async {
      await inbox.markPathRead('/room/A');
      expect(await unread(), 1);
      await inbox.markPathRead('/nowhere');
      expect(await outbox.watchWaiting().first, 1);
    });

    test('clearing can be undone', () async {
      final cleared = await inbox.clearRead();
      expect(cleared, [3]);
      expect(await ids(), [2, 1]);
      await inbox.hide(cleared, hidden: false);
      expect(await ids(), [3, 2, 1]);
    });
  });

  test('the sync sends the outbox before it reads anything', () async {
    final sync = PlayerSync(app.backend, clock: app.clock);
    final engine = sync.engine(app.auth, app.network);
    app.network.isOnline = false;
    engine.start();
    await pumpEventQueue();
    await store.wear(const LookId('dice', 'ruby'));
    app.asked.clear();
    app.network.set(online: true);
    for (var n = 0; n < 100 && app.timesAsked('my_progress') == 0; n++) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
    expect(app.asked.first, 'act_once');
    expect(await outbox.watchWaiting().first, 0);
    await engine.stop();
  });
}
