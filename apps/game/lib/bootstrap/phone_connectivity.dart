import 'package:connectivity_plus/connectivity_plus.dart' as plus;
import 'package:gn_core/gn_core.dart';

/// Whether the phone is on Wi-Fi or mobile data. That a server can't be
/// reached all the same shows when it is asked.
final class PhoneConnectivity implements Connectivity {
  PhoneConnectivity._(this._phone, this._isOnline) {
    _changes =
        _phone.onConnectivityChanged.map(_online).distinct().asBroadcastStream()
          ..listen((online) => _isOnline = online);
  }

  static Future<PhoneConnectivity> create([plus.Connectivity? phone]) async {
    final connectivity = phone ?? plus.Connectivity();
    return PhoneConnectivity._(
      connectivity,
      _online(await connectivity.checkConnectivity()),
    );
  }

  final plus.Connectivity _phone;
  late final Stream<bool> _changes;
  bool _isOnline;

  static bool _online(List<plus.ConnectivityResult> ways) =>
      ways.any((way) => way != plus.ConnectivityResult.none);

  @override
  bool get isOnline => _isOnline;

  @override
  Stream<bool> watch() async* {
    yield _isOnline;
    yield* _changes;
  }
}
