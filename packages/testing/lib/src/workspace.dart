import 'dart:io';

/// The top folder of the repository, from whichever package a test runs in.
final Directory workspace = () {
  var folder = Directory.current;
  while (!File('${folder.path}/tool/check_rules.dart').existsSync()) {
    if (folder.path == folder.parent.path) {
      throw StateError('Run the tests inside the repository');
    }
    folder = folder.parent;
  }
  return folder;
}();
