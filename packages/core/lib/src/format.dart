/// Short amounts for chips, exactly like the web's `fmtShort`: whole
/// numbers with commas below 10,000, then 12.3K, 4.5M, 1.2B, 3T, rounded
/// down so a balance never looks bigger than it is.
String formatShort(int n) {
  final a = n.abs();
  if (a < 10000) return formatFull(n);
  final (d, u) = a >= 1e12
      ? (1e12, 'T')
      : a >= 1e9
      ? (1e9, 'B')
      : a >= 1e6
      ? (1e6, 'M')
      : (1e3, 'K');
  final x = a / d;
  final t = x >= 100 ? x.floor() : (x * 10).floor() / 10;
  final text = t == t.truncate() ? t.truncate().toString() : t.toString();
  return '${n < 0 ? '-' : ''}$text$u';
}

/// Round amounts such as stakes, shorter still: 500, 5K, 1M (`fmtK`).
String formatStake(int n) {
  for (final (size, unit) in const [
    (1000000000000, 'T'),
    (1000000000, 'B'),
    (1000000, 'M'),
    (1000, 'K'),
  ]) {
    if (n < size) continue;
    return '${n % size == 0 ? n ~/ size : n / size}$unit';
  }
  return '$n';
}

/// Every digit, with commas: 12,480.
String formatFull(int n) {
  final digits = n.abs().toString();
  final out = StringBuffer(n < 0 ? '-' : '');
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) out.write(',');
    out.write(digits[i]);
  }
  return out.toString();
}
