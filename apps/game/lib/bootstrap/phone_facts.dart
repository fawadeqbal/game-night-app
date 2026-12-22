import 'dart:io';
import 'dart:ui';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// What this phone is. `privacy` on the website says what is sent; keep the
/// two the same.
Future<DeviceFacts> phoneFacts(Future<String> Function() timeZone) async {
  final (app, zone) = await (PackageInfo.fromPlatform(), timeZone()).wait;
  final device = DeviceInfoPlugin();
  final view = PlatformDispatcher.instance.views.first;
  final size = view.physicalSize;
  final language = PlatformDispatcher.instance.locale.toLanguageTag();
  final screen = (size.shortestSide.round(), size.longestSide.round());
  final isTablet = size.shortestSide / view.devicePixelRatio >= 600;
  if (Platform.isIOS) {
    final phone = await device.iosInfo;
    return DeviceFacts(
      platform: DevicePlatform.ios,
      brand: 'Apple',
      model: phone.modelName,
      system: phone.systemVersion,
      appVersion: app.version,
      appBuild: app.buildNumber,
      language: language,
      timeZone: zone,
      screen: screen,
      memory: phone.physicalRamSize,
      isTablet: isTablet,
      isEmulator: !phone.isPhysicalDevice,
    );
  }
  final phone = await device.androidInfo;
  return DeviceFacts(
    platform: DevicePlatform.android,
    brand: phone.brand,
    model: phone.model,
    system: phone.version.release,
    appVersion: app.version,
    appBuild: app.buildNumber,
    language: language,
    timeZone: zone,
    screen: screen,
    memory: phone.physicalRamSize,
    isTablet: isTablet,
    isEmulator: !phone.isPhysicalDevice,
  );
}
