import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:game_night/bootstrap/phone_picture_files.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  late Directory cache;
  var asked = 0;
  var status = 200;
  final address = Uri.parse('https://photos.test/public/ali/1.webp');

  setUp(() {
    cache = Directory.systemTemp.createTempSync('pictures');
    asked = 0;
    status = 200;
  });
  tearDown(() => cache.deleteSync(recursive: true));

  PhonePictureFiles open({Future<Directory> Function()? at}) =>
      PhonePictureFiles(
        client: MockClient((_) async {
          asked++;
          return http.Response.bytes(const [1, 2, 3], status);
        }),
        cache: at ?? () async => cache,
      );

  /// Writing goes on after the picture is shown.
  Future<void> untilKept() async {
    final folder = Directory('${cache.path}/photos');
    for (var tries = 0; tries < 1500; tries++) {
      final files = folder.listSync();
      if (files.length == 1 && !files.single.path.contains('.webp.')) {
        final name = files.single.uri.pathSegments.last;
        if (!name.contains('.')) return;
      }
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    fail('It was not kept');
  }

  test('a photo comes from the internet once', () async {
    expect(await open().load(address), [1, 2, 3]);
    await untilKept();
    status = 503;
    expect(await open().load(address), [1, 2, 3]);
    expect(asked, 1);
  });

  test('a failure is not kept', () async {
    status = 404;
    await expectLater(open().load(address), throwsA(isA<HttpException>()));
    status = 200;
    expect(await open().load(address), [1, 2, 3]);
  });

  test('works without a folder', () async {
    final files = open(at: () async => throw const FileSystemException());
    expect(await files.load(address), [1, 2, 3]);
    expect(await files.load(address), [1, 2, 3]);
    expect(asked, 2);
  });

  test('keeps only the ones added last', () async {
    final folder = Directory('${cache.path}/photos')..createSync();
    for (var at = 0; at < PhonePictureFiles.most + 5; at++) {
      File('${folder.path}/$at')
        ..writeAsStringSync('x')
        ..setLastModifiedSync(DateTime(2026).add(Duration(minutes: at)));
    }
    await open().load(address);
    // The oldest goes last. A busy machine takes seconds to start the isolate.
    for (var tries = 0; tries < 1500; tries++) {
      if (!File('${folder.path}/0').existsSync()) break;
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    expect(File('${folder.path}/0').existsSync(), isFalse);
    expect(
      File('${folder.path}/${PhonePictureFiles.most}').existsSync(),
      isTrue,
    );
  });
}
