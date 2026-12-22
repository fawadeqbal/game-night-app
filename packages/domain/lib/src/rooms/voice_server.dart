import 'package:gn_core/gn_core.dart';
import 'package:meta/meta.dart';

/// Helps two phones reach each other for voice: by finding out their own
/// addresses, or by passing the sound on when nothing else works.
@immutable
final class VoiceServer {
  const VoiceServer(this.urls, {this.username, this.credential});

  final List<String> urls;

  /// For one that passes the sound on, for a few hours.
  final String? username;
  final String? credential;

  bool get isRelay => username != null;
}

// ignore: one_member_abstracts, a repository like the others.
abstract interface class VoiceServersRepository {
  Future<Result<List<VoiceServer>>> all();
}
