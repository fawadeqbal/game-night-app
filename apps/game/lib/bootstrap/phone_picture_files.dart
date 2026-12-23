import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:game_night/app/kept_photo.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Pictures in the phone's cache folder. The phone may empty it when it is
/// full, and then they come from the internet again.
final class PhonePictureFiles implements PictureFiles {
  PhonePictureFiles({http.Client? client, Future<Directory> Function()? cache})
    : _client = client ?? http.Client(),
      _cache = cache ?? getApplicationCacheDirectory;

  static const _patience = Duration(seconds: 20);

  /// The ones added last. A photo is about 20 KB.
  static const most = 400;

  final http.Client _client;
  final Future<Directory> Function() _cache;
  late final Future<Directory> _folder = _open();

  Future<Directory> _open() async {
    final folder = Directory(p.join((await _cache()).path, 'photos'));
    await folder.create(recursive: true);
    unawaited(_tidy(folder).onError((_, _) {}));
    return folder;
  }

  @override
  Future<Uint8List> load(Uri address) async {
    final file = await _fileFor(address);
    try {
      if (file != null) return await file.readAsBytes();
    } on FileSystemException {
      // Not here yet.
    }
    final answer = await _client.get(address).timeout(_patience);
    if (answer.statusCode != HttpStatus.ok || answer.bodyBytes.isEmpty) {
      throw HttpException('${answer.statusCode}', uri: address);
    }
    if (file != null) unawaited(_keep(file, answer.bodyBytes));
    return answer.bodyBytes;
  }

  /// Null when the phone gives no folder. Then nothing is kept.
  Future<File?> _fileFor(Uri address) async {
    try {
      final name = base64Url.encode(utf8.encode(address.path));
      return File(p.join((await _folder).path, name));
    } on Object {
      return null;
    }
  }

  /// Under another name first, so that half a picture is never read.
  Future<void> _keep(File file, Uint8List bytes) async {
    try {
      final half = File('${file.path}.${bytes.hashCode}');
      await half.writeAsBytes(bytes, flush: true);
      await half.rename(file.path);
    } on FileSystemException {
      // A full phone still shows it.
    }
  }

  /// Beside the app, because it asks about every file. Pictures come in
  /// meanwhile, and one that was half there a moment ago has another name now.
  static Future<void> _tidy(Directory folder) => Isolate.run(() {
    final files = [
      for (final file in folder.listSync().whereType<File>())
        if (file.statSync() case FileStat(:final type, :final modified)
            when type != FileSystemEntityType.notFound)
          (file, modified),
    ]..sort((a, b) => b.$2.compareTo(a.$2));
    for (final (file, _) in files.skip(most)) {
      try {
        file.deleteSync();
      } on FileSystemException {
        // Gone by itself.
      }
    }
  });
}
