import 'package:gn_core/gn_core.dart';
import 'package:gn_data/src/remote/backend.dart';
import 'package:gn_data/src/remote/json.dart';
import 'package:gn_domain/gn_domain.dart';

final class SupabaseVoiceServersRepository implements VoiceServersRepository {
  const SupabaseVoiceServersRepository(this._backend);

  final Backend _backend;

  /// The relay is asked for first, because it gets through mobile data and
  /// strict networks. Where there is none, or it is slow, the database's own
  /// list has to do.
  static const _relayWait = Duration(seconds: 6);

  @override
  Future<Result<List<VoiceServer>>> all() async {
    final relays = await _backend.guard(() async {
      final answer = await _backend.client.functions
          .invoke('voice-ice', body: const <String, Object?>{})
          .timeout(_relayWait);
      return _servers(answer.data);
    });
    if (relays.valueOrNull?.any((server) => server.isRelay) ?? false) {
      return relays;
    }
    return _backend.rpc('voice_ice', decode: _servers);
  }

  static List<VoiceServer> _servers(Object? json) => asList(
    json,
    (row) => VoiceServer(
      switch (row['urls']) {
        final List<Object?> urls => urls.whereType<String>().toList(),
        final String url => [url],
        _ => const [],
      },
      username: row.textOrNull('username'),
      credential: row.textOrNull('credential'),
    ),
  ).where((server) => server.urls.isNotEmpty).toList();
}
