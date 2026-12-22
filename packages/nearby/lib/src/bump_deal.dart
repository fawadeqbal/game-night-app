import 'package:gn_domain/gn_domain.dart';

/// What one player asks the other after their phones met.
final class BumpOffer {
  const BumpOffer(this.game, {required this.isOnline, this.insteadOf});

  /// Null when [note] isn't one, or has a game this app doesn't know.
  static BumpOffer? read(NearbyNote note) => switch (note) {
    {'play': final String game, 'online': final bool isOnline} =>
      switch (GameKind.fromId(game)) {
        final kind? => BumpOffer(
          kind,
          isOnline: isOnline,
          insteadOf: switch (note['instead']) {
            final String other => GameKind.fromId(other),
            _ => null,
          },
        ),
        null => null,
      },
    _ => null,
  };

  final GameKind game;

  /// Whether their phone has the internet right now.
  final bool isOnline;

  /// What the other player had asked for, when they saw that.
  final GameKind? insteadOf;

  NearbyNote write() => {
    'play': game.id,
    'online': isOnline,
    if (insteadOf case final other?) 'instead': other.id,
  };
}

/// Two players agree on a game. Each phone keeps its own side, and both come to
/// the same end whatever crosses on the way.
final class BumpDeal {
  BumpDeal({required this.isHost});

  /// Whether this phone opens the table. The other phone is the guest.
  final bool isHost;

  BumpOffer? _mine;
  BumpOffer? _theirs;

  BumpOffer? get mine => _mine;
  BumpOffer? get theirs => _theirs;

  /// The game, once both want the same one.
  GameKind? get agreed =>
      _mine != null && _mine?.game == _theirs?.game ? _mine?.game : null;

  bool get areBothOnline =>
      (_mine?.isOnline ?? false) && (_theirs?.isOnline ?? false);

  /// This player wants [game]. The offer goes to the other phone.
  BumpOffer want(GameKind game, {required bool isOnline}) =>
      _mine = BumpOffer(game, isOnline: isOnline, insteadOf: _theirs?.game);

  void hear(BumpOffer offer) {
    if (agreed != null) return;
    final mine = _mine;
    if (mine != null && mine.game != offer.game) {
      final isAnswer = offer.insteadOf == mine.game;
      // Both asked at the same moment, for two games. The host's one stays.
      if (!isAnswer && isHost) return;
      _mine = null;
    }
    _theirs = offer;
  }
}
