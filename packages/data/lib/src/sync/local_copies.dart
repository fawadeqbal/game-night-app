import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_data/src/local/document_store.dart';
import 'package:gn_data/src/local/game_store.dart';
import 'package:gn_data/src/local/inbox_store.dart';
import 'package:gn_data/src/local/local_database.dart';
import 'package:gn_data/src/remote/json.dart';
import 'package:gn_data/src/sync/answer_rules.dart';
import 'package:uuid/uuid.dart';

/// The name a copy is kept under: the question, with what was asked.
String copyName(String name, [Map<String, Object?> params = const {}]) =>
    params.isEmpty ? name : '$name ${jsonEncode(params)}';

/// A question on its way to the server.
typedef Asked = ({
  int order,
  String name,
  Map<String, Object?> params,
  String? player,
});

/// Puts what the server answers into the database, whoever asked for it. The
/// screens watch the database, so an answer to one shows up in all.
final class LocalCopies {
  LocalCopies(this.database, {this._clock = const SystemClock()})
    : documents = DocumentStore(database, clock: _clock),
      games = GameStore(database, clock: _clock),
      inbox = InboxStore(database);

  /// The name of the job that sends the outbox.
  static const outboxJob = 'outbox';

  final Clock _clock;
  final LocalDatabase database;
  final DocumentStore documents;
  final GameStore games;
  final InboxStore inbox;

  final _outdated = StreamController<String>.broadcast();
  final _restyled = StreamController<void>.broadcast();
  final _newest = <String, int>{};
  var _order = 0;

  /// Names of copies that no longer match the server, for the sync to renew.
  Stream<String> get outdated => _outdated.stream;

  /// The server has a new look or photo of the player, so others can see it.
  Stream<void> get restyled => _restyled.stream;

  /// Says that the server has a new look or photo of the player.
  void restyle() => _restyled.add(null);

  /// Notes that a question is being asked, by [player].
  Asked asking(String name, Map<String, Object?> params, String? player) =>
      (order: ++_order, name: name, params: params, player: player);

  /// Keeps [answer] as the copy of what was asked.
  Future<void> keep(Asked asked, Object? answer, String? player) => write(
    asked.player,
    player,
    () => _keep(copyName(asked.name, asked.params), asked, answer),
  );

  /// Takes in the answer to any other question: some hold a new copy of
  /// something, and some change what the server would say now.
  Future<void> answered(Asked asked, Object? answer, String? player) =>
      write(asked.player, player, () async {
        if (progressIn(asked.name, answer) case final progress?) {
          await _keep('my_progress', asked, progress);
        }
        switch (asked.name) {
          case 'referral_redeem':
            await _keep('referral_info', asked, answer);
          case 'training_save':
            await _keep('my_training', asked, answer);
          case 'daily_shot_save' || 'daily_shot_remind':
            await _keep('daily_shot', asked, answer);
          case 'game_card' when answer != null:
            await keepReplay(asJson(answer), asked.player);
        }
        outdates[asked.name]?.forEach(_outdated.add);
      });

  /// Keeps a game with its moves, when [player] played in it.
  Future<void> keepReplay(Json game, String? player) async {
    final played = asList(
      game['players'],
      (row) => row['user_id'],
    ).contains(player);
    if (played && game['moves'] != null) await games.saveReplay(game);
  }

  /// Says that [names] changed on the server.
  void changed(Iterable<String> names) => names.forEach(_outdated.add);

  /// Takes in that the server did an [action] from the outbox, or refused it.
  /// An answer that is on its way may be from before it.
  void settled(String action, {required bool isDone}) {
    final names = touches(action);
    for (final name in names) {
      _newest[name] = ++_order;
    }
    changed(names);
    if (isDone && changesLooks.contains(action)) restyle();
  }

  /// Runs [save] unless someone else, or nobody, is signed in by now. What the
  /// last player asked for must not land in the next one's database.
  Future<void> write(
    String? asker,
    String? player,
    Future<void> Function() save,
  ) async {
    if (asker == null || asker != player) return;
    try {
      await save();
    } on Object {
      // A full disk, or an answer in a form this version doesn't know. The
      // player still has the answer itself; only the copy is missing.
    }
  }

  /// Changes the copy [name] on this phone, ahead of the server. An answer
  /// that is on its way from before this is not taken for newer. Does nothing
  /// when there is no copy yet.
  Future<void> edit(String name, Object? Function(Object? body) change) async {
    _newest[name] = ++_order;
    final saved = await documents.read(name);
    if (saved != null) {
      await documents.save(name, change(saved.body), at: saved.savedAt);
    }
  }

  /// [edit] for a copy that is a list.
  Future<void> editRows(String name, List<Json> Function(List<Json>) change) =>
      edit(name, (body) => change(asList(body, (row) => row)));

  Future<void> removeRow(String name, String key, Object value) => editRows(
    name,
    (rows) => [
      for (final row in rows)
        if (row[key] != value) row,
    ],
  );

  /// Shows an action now with [show], and puts it in the outbox. Both happen
  /// or neither does.
  Future<void> queue(
    String action,
    Json params, {
    required Future<void> Function() show,
  }) async {
    await database.transaction(() async {
      await show();
      await database
          .into(database.outbox)
          .insert(
            OutboxCompanion.insert(
              requestId: const Uuid().v4(),
              action: action,
              params: params,
              createdAt: _clock.now().toUtc(),
            ),
          );
    });
    changed(const {outboxJob});
  }

  Future<void> _keep(String name, Asked asked, Object? answer) async {
    // Two answers that crossed on the way: there is no telling which one the
    // server made last, so ask once more.
    if ((_newest[name] ?? 0) > asked.order) {
      _outdated.add(name);
      return;
    }
    _newest[name] = asked.order;
    await documents.save(
      name,
      name == 'my_progress' ? await _withWaitingLooks(answer) : answer,
    );
  }

  /// The server doesn't know yet what the player put on while the connection
  /// was bad, and its answer must not take that off again.
  Future<Object?> _withWaitingLooks(Object? progress) async {
    final waiting =
        await (database.select(database.outbox)
              ..where((entry) => entry.action.equals('shop_equip'))
              ..orderBy([(entry) => OrderingTerm.asc(entry.id)]))
            .get();
    return waiting.isEmpty
        ? progress
        : waiting.fold<Json>(
            asJson(progress),
            (worn, entry) =>
                wearing(worn, entry.params['p_kind'], entry.params['p_id']),
          );
  }

  Future<void> dispose() => Future.wait([_outdated.close(), _restyled.close()]);
}
