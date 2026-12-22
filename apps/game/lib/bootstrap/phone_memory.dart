import 'dart:io';

/// Whether this is a phone with little memory, which also has a slow
/// processor. Only Android says so; no iPhone that runs the app is one.
bool isSmallPhone() {
  const small = 3 * 1024 * 1024;
  try {
    final total = RegExp(r'MemTotal:\s+(\d+) kB')
        .firstMatch(File('/proc/meminfo').readAsStringSync());
    return total != null && int.parse(total[1]!) <= small;
  } on FileSystemException {
    return false;
  }
}
