import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:gn_core/gn_core.dart';
import 'package:gn_data/gn_data.dart';
import 'package:gn_domain/gn_domain.dart' show RefusedAction;
import 'package:http/http.dart' as http;
import 'package:test/test.dart';

/// The local Supabase from `tool/local_supabase.sh`, whose addresses come from
/// `supabase status -o env`.
abstract final class Stack {
  static String _env(String name) =>
      Platform.environment[name] ??
      (throw StateError(
        '$name is not set. Run tool/contract_tests.sh, which starts from '
        'tool/local_supabase.sh.',
      ));

  static final String url = _env('API_URL');
  static final String anonKey = _env('ANON_KEY');
  static final String _serviceKey = _env('SERVICE_ROLE_KEY');

  /// Off for a stack without a realtime server.
  static final bool hasRealtime = Platform.environment['REALTIME'] != 'off';

  /// Off for a stack without a file server.
  static final bool hasStorage = Platform.environment['STORAGE'] != 'off';

  /// Every database function called so far, by name.
  static final called = <String>{};

  /// Does what only the server's side may: making users and giving coins.
  static Future<String> admin(
    String method,
    String path, [
    Map<String, Object?>? body,
  ]) async {
    final request = http.Request(method, Uri.parse('$url$path'))
      ..headers.addAll({
        'apikey': _serviceKey,
        'authorization': 'Bearer $_serviceKey',
        'content-type': 'application/json',
      });
    if (body != null) request.body = jsonEncode(body);
    final answer = await http.Response.fromStream(await request.send());
    if (answer.statusCode >= 300) {
      throw StateError('$method $path: ${answer.statusCode} ${answer.body}');
    }
    return answer.body;
  }

  /// Lets the player [userId] into the admin panel, in the built-in [role].
  static Future<void> hire(String userId, {required String role}) async {
    final roles = jsonDecode(
      await admin('GET', '/rest/v1/admin_roles?key=eq.$role'),
    ) as List;
    await admin('POST', '/rest/v1/admin_staff', {
      'user_id': userId,
      'role_id': (roles.single as Map)['id'],
    });
  }
}

/// Notes which functions are called, then sends the request as it is.
final class _Recorder extends http.BaseClient {
  final _inner = http.Client();

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    final path = request.url.pathSegments;
    if (path.length > 1 && path[path.length - 2] == 'rpc') {
      Stack.called.add(path.last);
    }
    return _inner.send(request);
  }

  @override
  void close() => _inner.close();
}

/// A signed-in player on their own phone.
final class Player {
  Player._(this.id, this.name, this.backend);

  final String id;
  final String name;
  final Backend backend;

  late final outbox = LocalOutbox(backend);
  late final rooms = SupabaseRoomsRepository(backend);
  late final ongoing = SupabaseOngoingRepository(backend);
  late final channels = SupabaseRoomChannels(backend, rooms);
  late final moves = SupabaseGameMoves(backend);
  late final matchmaking = SupabaseMatchmakingRepository(backend);
  late final profiles = SupabaseProfileRepository(backend);
  late final progress = SupabaseProgressRepository(backend);
  late final training = SupabaseTrainingRepository(backend);
  late final dailyShot = SupabaseDailyShotRepository(backend);
  late final history = SupabaseHistoryRepository(backend);
  late final store = SupabaseStoreRepository(backend);
  late final rewards = SupabaseRewardsRepository(backend);
  late final config = SupabaseConfigRepository(backend);
  late final friends = SupabaseFriendsRepository(backend);
  late final online = SupabaseOnlineRepository(backend, const SystemClock());
  late final inbox = SupabaseNotificationsRepository(backend);
  late final clubs = SupabaseClubsRepository(backend);
  late final tournaments = SupabaseTournamentsRepository(backend);
  late final weeklyCups = SupabaseWeeklyCupsRepository(backend);
  late final seasons = SupabaseSeasonsRepository(backend);

  static final _random = Random();

  /// Letters, so names pass the server's rules, and new on every run, so a
  /// stack can be used again.
  static String unique(int length) => String.fromCharCodes([
    for (var i = 0; i < length; i++) 65 + _random.nextInt(26),
  ]);

  static Future<Player> join(String firstName) async {
    final name = '$firstName ${unique(6)}';
    final email = '${unique(16).toLowerCase()}@example.com';
    final password = unique(20);
    await Stack.admin('POST', '/auth/v1/admin/users', {
      'email': email,
      'password': password,
      'email_confirm': true,
      'user_metadata': {'name': name},
    });
    final copies = LocalCopies(LocalDatabase.inMemory());
    final backend = Backend.connect(
      BackendConfig(url: Stack.url, anonKey: Stack.anonKey),
      copies: copies,
      httpClient: _Recorder(),
    );
    final session = await backend.client.auth.signInWithPassword(
      email: email,
      password: password,
    );
    final player = Player._(session.user!.id, name, backend);
    // The first visit makes the profile and the wallet.
    (await player.profiles.mine().load()).value;
    (await player.progress.mine().load()).value;
    return player;
  }

  Future<void> give({int coins = 0, int gems = 0}) => Stack.admin(
    'PATCH',
    '/rest/v1/player_progress?user_id=eq.$id',
    {'coins': coins, 'gems': gems},
  );

  /// Sends what waits in the outbox, all of which the server must accept.
  Future<void> sendActions() async {
    final refused = <RefusedAction>[];
    final listening = outbox.refused.listen(refused.add);
    (await outbox.flush()).value;
    await pumpEventQueue();
    await listening.cancel();
    expect(refused.map((r) => '${r.action}: ${r.failure}'), isEmpty);
  }

  /// Friends with [other], from asking to accepting.
  Future<void> befriend(Player other) async {
    await friends.request(other.id, name: other.name);
    await sendActions();
    final asked = (await other.friends.all().load()).value.firstWhere(
      (person) => person.userId == id,
    );
    await other.friends.respond(asked.friendshipId!, accept: true);
    await other.sendActions();
  }

  Future<void> dispose() async {
    await outbox.dispose();
    await backend.dispose();
    await backend.copies!.dispose();
    await backend.copies!.database.close();
  }
}

extension ExpectOk<T> on Result<T> {
  /// The value, or a test failure that says what the server said.
  T get value => fold(
    (value) => value,
    (failure) => throw StateError('${failure.runtimeType}: ${failure.message}'),
  );

  Failure get failure =>
      fold((value) => throw StateError('worked: $value'), (f) => f);
}
