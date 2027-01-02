/// The games Game Night offers. [id] matches the `game` value the backend uses.
enum GameKind {
  doubleSix('double_six'),
  snakes('snakes'),
  carrom('carrom'),
  kat('kat'),
  ludo('ludo', isNew: true, isNearby: false),
  ticTacToe('tic_tac_toe', isNew: true),
  rung('rung', isNew: true, isNearby: false),
  callBreak('call_break', isNew: true, isNearby: false),
  bluff('bluff', isNew: true, isNearby: false),
  archery('archery', isNew: true);

  const GameKind(this.id, {this.isNew = false, this.isNearby = true});

  final String id;

  /// Whether it is on only where the server says so. The others are on until
  /// the server turns them off.
  final bool isNew;

  /// Whether phones close by can play it with each other, without the server.
  final bool isNearby;

  /// Whether everyone holds cards that the others mustn't see.
  bool get hasHands => this == rung || this == callBreak || this == bluff;

  /// Whether strangers may walk in. With coins on a card table they may not:
  /// two of them could show each other their cards. The server says so too.
  bool mayBePublic({required bool hasCoins}) => !(hasHands && hasCoins);

  /// A score as players read it. Call Break counts in tenths: 32 is 3.2, and a
  /// minus stays in front of it in Urdu too.
  String scoreText(int score) {
    if (this != callBreak) return '$score';
    return '${score < 0 ? '\u200E' : ''}${(score / 10).toStringAsFixed(1)}';
  }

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
