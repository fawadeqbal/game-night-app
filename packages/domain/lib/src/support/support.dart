import 'dart:typed_data';

import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/src/kept.dart';

/// What a ticket is about.
enum SupportTopic { account, coins, game, bug, player, other }

/// How far the team is with a ticket.
enum SupportStage {
  open('open'),
  inProgress('in_progress'),

  /// For the player: the team has answered.
  waiting('waiting'),

  /// Writing to it opens it again.
  resolved('resolved'),

  /// Takes no more messages.
  closed('closed');

  const SupportStage(this.id);

  final String id;

  /// One this app doesn't know yet can still be written to.
  static SupportStage of(String id) =>
      values.where((stage) => stage.id == id).firstOrNull ?? inProgress;

  bool get isDone => this == resolved || this == closed;
}

/// Something a player asked the team.
final class SupportTicket {
  const SupportTicket({
    required this.id,
    required this.topic,
    required this.subject,
    required this.stage,
    required this.createdAt,
    required this.lastAt,
    this.isUnread = false,
    this.seenAt,
  });

  final int id;
  final SupportTopic topic;
  final String subject;
  final SupportStage stage;
  final DateTime createdAt;

  /// When someone wrote last.
  final DateTime lastAt;

  /// The team wrote something the player hasn't seen.
  final bool isUnread;

  /// When the team last looked at it.
  final DateTime? seenAt;
}

/// What happened to a ticket, between its messages.
enum SupportEvent { resolved, closed, reopened }

/// One line of a ticket: something written, or an [event].
final class SupportMessage {
  const SupportMessage({
    required this.id,
    required this.isMine,
    required this.at,
    this.body = '',
    this.pictures = const [],
    this.event,
    this.requestId,
  });

  final int id;

  /// By the player, or else by the team.
  final bool isMine;
  final DateTime at;
  final String body;

  /// Where they are stored, for [SupportRepository.picture].
  final List<String> pictures;
  final SupportEvent? event;

  /// What it was sent with, for the player's own.
  final String? requestId;
}

/// A ticket and what was written, oldest first.
final class SupportThread {
  const SupportThread(this.ticket, this.messages);

  final SupportTicket ticket;
  final List<SupportMessage> messages;
}

/// What the server takes.
abstract final class SupportRules {
  static const shortestSubject = 3;
  static const longestSubject = 80;
  static const longestMessage = 2000;
  static const mostPictures = 3;
}

/// Writing with the Game Night team.
abstract interface class SupportRepository {
  /// The player's tickets, the last written first and closed ones at the end.
  Kept<List<SupportTicket>> tickets();

  /// One of them, which counts as read then. Null when it isn't theirs.
  Future<Result<SupportThread?>> thread(int id);

  /// For [open] and [reply]: sent twice with the same one, a message is
  /// written once.
  String newRequestId();

  /// The number of the new ticket.
  Future<Result<int>> open({
    required SupportTopic topic,
    required String subject,
    required String body,
    required String requestId,
    List<String> pictures = const [],
  });

  Future<Result<void>> reply(
    int id, {
    required String body,
    required String requestId,
    List<String> pictures = const [],
  });

  /// The player is done with it.
  Future<Result<void>> solve(int id);

  /// Stores a [jpeg] for a message, and says where. Not for guests.
  Future<Result<String>> addPicture(Uint8List jpeg);

  /// Takes one away that was never sent.
  Future<void> dropPicture(String picture);
  Future<Result<Uint8List>> picture(String picture);

  /// Says when one of the player's tickets may have changed.
  Stream<void> changes();
}
