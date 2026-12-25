import 'dart:typed_data';

import 'package:gn_core/gn_core.dart';
import 'package:gn_data/src/remote/backend.dart';
import 'package:gn_data/src/remote/json.dart';
import 'package:gn_data/src/remote/table_changes.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:supabase/supabase.dart' show FileOptions, StorageFileApi;
import 'package:uuid/uuid.dart';

final class SupabaseSupportRepository implements SupportRepository {
  const SupabaseSupportRepository(this._backend);

  /// Private: only the player and the team can open what is in it.
  static const bucket = 'support';

  final Backend _backend;

  StorageFileApi get _pictures => _backend.client.storage.from(bucket);

  @override
  Kept<List<SupportTicket>> tickets() =>
      _backend.kept('support_list', decode: (json) => asList(json, _ticket));

  @override
  Future<Result<SupportThread?>> thread(int id) => _backend.rpc(
    'support_ticket',
    params: {'p_id': id},
    decode: (json) => json == null ? null : _thread(asJson(json)),
  );

  @override
  String newRequestId() => const Uuid().v4();

  @override
  Future<Result<int>> open({
    required SupportTopic topic,
    required String subject,
    required String body,
    required String requestId,
    List<String> pictures = const [],
  }) => _backend.rpc(
    'support_open',
    params: {
      'p_topic': topic.name,
      'p_subject': subject,
      'p_body': body,
      'p_files': pictures,
      'p_request': requestId,
    },
    decode: (json) => json! as int,
  );

  @override
  Future<Result<void>> reply(
    int id, {
    required String body,
    required String requestId,
    List<String> pictures = const [],
  }) => _backend.run('support_reply', {
    'p_id': id,
    'p_body': body,
    'p_files': pictures,
    'p_request': requestId,
  });

  @override
  Future<Result<void>> solve(int id) =>
      _backend.run('support_solved', {'p_id': id});

  @override
  Future<Result<String>> addPicture(Uint8List jpeg) =>
      _backend.guard(() async {
        final path = '${_backend.playerId!}/${const Uuid().v4()}.jpg';
        await _pictures.uploadBinary(
          path,
          jpeg,
          fileOptions: const FileOptions(contentType: 'image/jpeg'),
        );
        return path;
      });

  /// If that fails, it only takes space.
  @override
  Future<void> dropPicture(String picture) =>
      _backend.guard(() => _pictures.remove([picture]));

  @override
  Future<Result<Uint8List>> picture(String picture) =>
      _backend.guard(() => _pictures.download(picture));

  /// The tickets themselves are closed. This only says that one changed.
  @override
  Stream<void> changes() =>
      _backend.myChanges(const [(table: 'support_live', column: 'user_id')]);
}

SupportTicket _ticket(Json row) => SupportTicket(
  id: row.integer('id'),
  topic:
      SupportTopic.values.asNameMap()[row['topic']] ?? SupportTopic.other,
  subject: row.text('subject'),
  stage: SupportStage.of(row.text('status')),
  createdAt: row.time('created_at'),
  lastAt: row.time('last_at'),
  isUnread: row.flag('unread'),
  seenAt: row.timeOrNull('seen_at'),
);

SupportThread _thread(Json json) => SupportThread(
  _ticket(json),
  asList(
    json['messages'],
    _message,
    // What a newer server writes between the messages is left out.
    where: (row) => row['kind'] == 'message' || _event(row) != null,
  ),
);

SupportEvent? _event(Json row) => row['kind'] == 'status'
    ? SupportEvent.values.asNameMap()[row['body']]
    : null;

SupportMessage _message(Json row) => SupportMessage(
  id: row.integer('id'),
  isMine: row.flag('mine'),
  at: row.time('at'),
  body: row['kind'] == 'message' ? row.text('body') : '',
  pictures: asValues(row['files']),
  event: _event(row),
  requestId: row.textOrNull('request'),
);
