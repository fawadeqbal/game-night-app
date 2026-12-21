import 'dart:math';

/// What's wrong with a name a player typed.
enum NameProblem { empty, tooLong, guestName }

/// The rules for a player's name.
abstract final class PlayerName {
  static const maxLength = 24;

  static final _guest = RegExp(r'^Guest \d{4}$');

  /// A fresh name for a guest, such as "Guest 4821".
  static String guest(Random random) => 'Guest ${1000 + random.nextInt(9000)}';

  static bool isGuestName(String name) => _guest.hasMatch(name);

  /// Null when [name] is fine to use.
  static NameProblem? check(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return NameProblem.empty;
    if (trimmed.length > maxLength) return NameProblem.tooLong;
    if (isGuestName(trimmed)) return NameProblem.guestName;
    return null;
  }
}

/// The rules for an email address and the code sent to it.
abstract final class EmailAddress {
  static final _shape = RegExp(r'^\S+@\S+\.\S+$');
  static final _code = RegExp(r'^\d{6,10}$');

  static String clean(String input) => input.trim().toLowerCase();

  static bool isValid(String input) => _shape.hasMatch(clean(input));

  /// A code as the sign-in server sends them: 6 to 10 digits.
  static bool isCode(String input) => _code.hasMatch(input);
}
