import 'package:gn_core/gn_core.dart';

enum DevicePlatform { android, ios }

/// What a phone tells every app about itself. It names a kind of phone, not
/// the person: no advertising id, serial number, name of the phone, address or
/// place. The privacy page lists the same.
final class DeviceFacts {
  const DeviceFacts({
    required this.platform,
    this.brand,
    this.model,
    this.system,
    this.appVersion,
    this.appBuild,
    this.language,
    this.timeZone,
    this.screen,
    this.memory,
    this.isTablet = false,
    this.isEmulator = false,
  });

  final DevicePlatform platform;
  final String? brand;
  final String? model;

  /// The version of Android or iOS.
  final String? system;
  final String? appVersion;
  final String? appBuild;

  /// Such as `ur-PK`.
  final String? language;
  final String? timeZone;

  /// In pixels.
  final (int width, int height)? screen;

  /// In MB.
  final int? memory;
  final bool isTablet;
  final bool isEmulator;
}

/// Which phones the game is played on, so that it is made for them.
abstract interface class DevicesRepository {
  /// Says that the player who is signed in uses this phone. Once per start and
  /// player; calling it again does nothing unless it failed.
  Future<Result<void>> tell();
}
