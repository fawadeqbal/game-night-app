/// The code friends share for a room or a tournament: six letters and
/// numbers.
abstract final class JoinCode {
  static const length = 6;

  static final _link = RegExp('/(?:join|t|room|cj|club)/([A-Za-z0-9]{6})');
  static final _other = RegExp('[^A-Z0-9]');

  static bool isLink(String text) => _link.hasMatch(text);

  /// The code in [text], which may be a whole invite link. What isn't a code
  /// comes back cleaned, so [isValid] can say no.
  static String of(String text) =>
      (_link.firstMatch(text)?[1] ?? text).toUpperCase().replaceAll(_other, '');

  static bool isValid(String code) =>
      code.length == length && !_other.hasMatch(code);
}
