/// The games Game Night offers. [id] matches the `game` value the backend uses.
enum GameKind {
  doubleSix('double_six'),
  snakes('snakes'),
  carrom('carrom'),
  kat('kat'),
  ludo('ludo', isNew: true, isNearby: false),
  ticTacToe('tic_tac_toe', isNew: true);

  const GameKind(this.id, {this.isNew = false, this.isNearby = true});

  final String id;

  /// Whether it is on only where the server says so. The others are on until
  /// the server turns them off.
  final bool isNew;

  /// Whether phones close by can play it with each other, without the server.
  final bool isNearby;

  /// What the server is told about this app. It keeps the games an app doesn't
  /// name away from it.
  static final List<String> ids = [for (final kind in values) kind.id];

  /// Looks up a game by its backend id. Returns null for an unknown id, so a
  /// newer server never crashes an older app.
  static GameKind? fromId(String id) {
    for (final kind in values) {
      if (kind.id == id) return kind;
    }
    return null;
  }
}
