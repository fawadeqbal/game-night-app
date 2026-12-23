/// The games Game Night offers. [id] matches the `game` value the backend uses.
enum GameKind {
  doubleSix('double_six'),
  snakes('snakes'),
  carrom('carrom'),
  kat('kat'),
  ludo('ludo', isOnline: false);

  const GameKind(this.id, {this.isOnline = true});

  final String id;

  /// Whether the server knows it. Without that it is played on this phone
  /// only.
  final bool isOnline;

  /// Looks up a game by its backend id. Returns null for an unknown id, so a
  /// newer server never crashes an older app.
  static GameKind? fromId(String id) {
    for (final kind in values) {
      if (kind.id == id) return kind;
    }
    return null;
  }
}
