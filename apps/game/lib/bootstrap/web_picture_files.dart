import 'dart:typed_data';

import 'package:game_night/app/kept_photo.dart';
import 'package:http/http.dart' as http;

/// Pictures from the internet. The browser keeps them by itself.
final class WebPictureFiles implements PictureFiles {
  WebPictureFiles([http.Client? client]) : _client = client ?? http.Client();

  static const _patience = Duration(seconds: 20);
  static const _ok = 200;

  final http.Client _client;

  @override
  Future<Uint8List> load(Uri address) async {
    final answer = await _client.get(address).timeout(_patience);
    if (answer.statusCode != _ok || answer.bodyBytes.isEmpty) {
      throw http.ClientException('${answer.statusCode}', address);
    }
    return answer.bodyBytes;
  }
}
