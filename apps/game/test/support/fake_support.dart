import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/gn_domain.dart';

import 'fake_kept.dart';

SupportTicket sampleTicket({
  int id = 1001,
  SupportTopic topic = SupportTopic.coins,
  String subject = 'Coins missing after a game',
  SupportStage stage = SupportStage.inProgress,
  bool isUnread = false,
  DateTime? lastAt,
  DateTime? seenAt,
}) => SupportTicket(
  id: id,
  topic: topic,
  subject: subject,
  stage: stage,
  isUnread: isUnread,
  createdAt: DateTime(2026, 12, 22, 11, 40),
  lastAt: lastAt ?? DateTime(2026, 12, 22, 11, 55),
  seenAt: seenAt,
);

/// The team, which answers when a test says so.
final class FakeSupport extends Fake implements SupportRepository {
  FakeSupport() {
    kept.answer = const Ok([]);
  }

  final kept = FakeKept<List<SupportTicket>>();
  final threads = <int, SupportThread>{};

  /// What was asked, in order, and why the next ask fails.
  final asked = <String>[];
  Failure? failure;

  /// Holds a message back until it is done.
  Completer<void>? wait;

  /// The ids that messages were sent with.
  final requests = <String>[];
  Uint8List image = Uint8List(0);

  final _news = StreamController<void>.broadcast();
  int _ids = 0;

  /// The team, or another phone, wrote [message] to the ticket [id].
  void arrives(int id, SupportMessage message, {SupportStage? stage}) {
    final SupportThread(:ticket, :messages) = threads[id]!;
    threads[id] = SupportThread(
      sampleTicket(
        id: id,
        topic: ticket.topic,
        subject: ticket.subject,
        stage: stage ?? ticket.stage,
        seenAt: ticket.seenAt,
      ),
      [...messages, message],
    );
    _news.add(null);
  }

  Future<Result<T>> _do<T>(String what, T Function() answer) async {
    asked.add(what);
    await wait?.future;
    final failure = this.failure;
    this.failure = null;
    return failure == null ? Ok(answer()) : Err(failure);
  }

  @override
  Kept<List<SupportTicket>> tickets() => kept;

  @override
  Future<Result<SupportThread?>> thread(int id) async => Ok(threads[id]);

  @override
  String newRequestId() => 'request ${_ids++}';

  @override
  Future<Result<int>> open({
    required SupportTopic topic,
    required String subject,
    required String body,
    required String requestId,
    List<String> pictures = const [],
  }) => _do('open ${topic.name}: $subject: $body $pictures', () {
    requests.add(requestId);
    threads[1002] = SupportThread(
      sampleTicket(
        id: 1002,
        topic: topic,
        subject: subject,
        stage: SupportStage.open,
      ),
      [_mine(1, body, requestId, pictures)],
    );
    return 1002;
  });

  @override
  Future<Result<void>> reply(
    int id, {
    required String body,
    required String requestId,
    List<String> pictures = const [],
  }) {
    requests.add(requestId);
    return _do(
      'reply $id: $body $pictures',
      () => arrives(id, _mine(100 + _ids, body, requestId, pictures)),
    );
  }

  SupportMessage _mine(
    int id,
    String body,
    String requestId,
    List<String> pictures,
  ) => SupportMessage(
    id: id,
    isMine: true,
    at: DateTime(2026, 12, 22, 12),
    body: body,
    pictures: pictures,
    requestId: requestId,
  );

  @override
  Future<Result<void>> solve(int id) => _do(
    'solve $id',
    () => arrives(
      id,
      SupportMessage(
        id: 900,
        isMine: true,
        at: DateTime(2026, 12, 22, 12),
        event: SupportEvent.resolved,
      ),
      stage: SupportStage.resolved,
    ),
  );

  @override
  Future<Result<String>> addPicture(Uint8List jpeg) =>
      _do('picture', () => 'ali/${_ids++}.jpg');

  @override
  Future<void> dropPicture(String picture) async => asked.add('drop $picture');

  @override
  Future<Result<Uint8List>> picture(String picture) async => Ok(image);

  @override
  Stream<void> changes() => _news.stream;
}
