import 'package:flutter/services.dart';
import 'package:game_night/app/code_scanner.dart';
import 'package:gn_core/gn_core.dart';

/// The camera, by way of `CodeScanner.kt` and `CodeScanner.swift`.
final class PhoneCodeScanner implements CodeScanner {
  const PhoneCodeScanner();

  static const _calls = MethodChannel('game_night/code_scanner');

  @override
  Future<Result<String?>> scan({required String cancel}) async {
    try {
      return Ok(await _calls.invokeMethod<String>('scan', {'cancel': cancel}));
    } on PlatformException catch (error) {
      return Err(UnexpectedFailure('${error.message}'));
    }
  }
}
