/// The games Game Night offers. [id] matches the `game` value the backend uses.
enum GameKind {
  doubleSix('double_six'),
  snakes('snakes'),
  carrom('carrom'),
  kat('kat');

  const GameKind(this.id);

  final String id;

  /// Looks up a game by its backend id. Returns null for an unknown id, so a
  /// newer server never crashes an older app.
  static GameKind? fromId(String id) {
    for (final kind in values) {
      if (kind.id == id) return kind;
    }
    return null;
  }
}
