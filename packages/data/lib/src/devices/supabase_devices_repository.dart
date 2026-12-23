import 'package:gn_core/gn_core.dart';
import 'package:gn_data/src/remote/backend.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:uuid/uuid.dart';

final class SupabaseDevicesRepository implements DevicesRepository {
  SupabaseDevicesRepository(this._backend, this._settings, this._facts);

  final Backend _backend;
  final LocalSettings _settings;

  /// Null where there is no phone to tell of, such as in a browser.
  final Future<DeviceFacts> Function()? _facts;

  /// A random name for this install. It goes when the app is deleted.
  static const _install = 'install_id';

  String? _toldFor;

  @override
  Future<Result<void>> tell() async {
    final player = _backend.playerId;
    final ask = _facts;
    if (ask == null || player == null || player == _toldFor) {
      return const Ok(null);
    }
    _toldFor = player;
    final result = await _backend.guard(() async {
      final facts = await ask();
      await _backend.client.rpc<void>(
        'device_seen',
        params: {'p_install': await _installId(), 'p': _json(facts)},
      );
    });
    if (result is! Ok && _toldFor == player) _toldFor = null;
    return result;
  }

  Future<String> _installId() async {
    if ((await _settings.all())[_install] case final kept?) return kept;
    final id = const Uuid().v4();
    await _settings.set(_install, id);
    return id;
  }

  static Map<String, Object?> _json(DeviceFacts facts) => {
    'platform': facts.platform.name,
    'brand': ?facts.brand,
    'model': ?facts.model,
    'os': ?facts.system,
    'version': ?facts.appVersion,
    'build': ?facts.appBuild,
    'language': ?facts.language,
    'zone': ?facts.timeZone,
    if (facts.screen case (final width, final height))
      'screen': '$width × $height',
    'memory': ?facts.memory,
    'tablet': facts.isTablet,
    'emulator': facts.isEmulator,
  };
}
