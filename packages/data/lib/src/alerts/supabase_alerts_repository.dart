import 'package:gn_core/gn_core.dart';
import 'package:gn_data/src/remote/backend.dart';
import 'package:gn_domain/gn_domain.dart';

/// The same list as the web app's (`0017_push.sql`).
final class SupabaseAlertsRepository implements AlertsRepository {
  const SupabaseAlertsRepository(this._backend);

  final Backend _backend;

  @override
  Future<Result<void>> save(AlertAddress address) => _call('push_subscribe', {
    'p_endpoint': address.endpoint,
    'p_p256dh': address.publicKey,
    'p_auth': address.secret,
  });

  @override
  Future<Result<void>> remove(AlertAddress address) =>
      _call('push_unsubscribe', {'p_endpoint': address.endpoint});

  Future<Result<void>> _call(String name, Map<String, Object?> params) =>
      _backend.guard(() => _backend.client.rpc<void>(name, params: params));
}
