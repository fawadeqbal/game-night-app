import 'package:meta/meta.dart';

/// What another phone said about voice, as far as it makes sense.
@immutable
final class VoiceMessage {
  const VoiceMessage._({
    required this.what,
    required this.from,
    required this.since,
    this.to,
    this.toSession,
    this.session,
    this.name,
    this.isMuted,
    this.number,
    this.data,
  });

  /// Null for one without the least it needs.
  static VoiceMessage? of(Map<String, Object?> message) {
    final what = message['t'];
    final from = message['from'];
    if (what is! String || from is! String) return null;
    String? text(String key) => switch (message[key]) {
      final String text when text.isNotEmpty => text,
      _ => null,
    };
    int? number(String key) => switch (message[key]) {
      final num number => number.toInt(),
      _ => null,
    };
    final name = text('name');
    return VoiceMessage._(
      what: what,
      from: from,
      to: text('to'),
      toSession: text('toSid'),
      session: text('sid'),
      since: number('at') ?? 0,
      name: name != null && name.length > _longestName
          ? name.substring(0, _longestName)
          : name,
      isMuted: message['muted'] is bool ? message['muted']! as bool : null,
      number: number('cg'),
      data: switch (message['d']) {
        final Map<Object?, Object?> data => data.cast<String, Object?>(),
        _ => null,
      },
    );
  }

  static const _longestName = 24;

  final String what;
  final String from;

  /// Null when it is for everyone.
  final String? to;
  final String? toSession;

  /// Whoever sent it gets another each time they join.
  final String? session;

  /// When they joined, in milliseconds.
  final int since;
  final String? name;
  final bool? isMuted;

  /// The connection it is about.
  final int? number;

  /// A description or a way to reach them, as WebRTC writes it.
  final Map<String, Object?>? data;

  bool isFor(String id, String session) =>
      (to == null || to == id) && (toSession == null || toSession == session);
}
