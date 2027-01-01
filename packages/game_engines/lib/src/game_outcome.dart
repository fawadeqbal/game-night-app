import 'package:gn_domain/gn_domain.dart';

/// How a game went for one person.
enum OutcomeFor {
  win,

  /// Level with another side for the first place.
  tie,
  loss,

  /// They left before the end.
  left,

  /// They didn't play.
  watched,
}

/// How a finished game ended. The one place that decides it, for every
/// result, scorecard, row of history and shared text.
///
/// A side is one player, or a team of two: partners win together, and that is
/// no tie. A tie is only between sides.
final class GameOutcome {
  GameOutcome._({required this.hasTeams, required this.sides, this._userId});

  /// [players] with the place each came in. [userId] is who is looking, and
  /// [rules] say whether a game that can be for teams was.
  factory GameOutcome.of(
    GameKind game,
    List<OutcomePlayer> players, {
    String? userId,
    GameRules? rules,
  }) {
    final hasTeams = teamsIn(game, players.length, rules);
    final groups = hasTeams
        ? _teams(players)
        : [
            for (final p in players) [p],
          ];
    final sides = [
      for (final group in groups)
        if (group.isNotEmpty)
          OutcomeSide._(group, hasTeams ? _teamPlace(group, groups) : null),
    ];
    // Stable: level sides stay in the order of their seats.
    final order = [for (final (at, side) in sides.indexed) (at, side)]
      ..sort((a, b) {
        final (atA, sideA) = a;
        final (atB, sideB) = b;
        if (sideA.place != sideB.place) return sideA.place - sideB.place;
        if (sideA.score != sideB.score) return sideB.score - sideA.score;
        return atA - atB;
      });
    return GameOutcome._(
      hasTeams: hasTeams,
      sides: [for (final (_, side) in order) side],
      userId: userId,
    );
  }

  /// The game a room just played. [gone] are players who were in it and have
  /// left the room since.
  factory GameOutcome.ofRoom(
    RoomSnapshot snapshot, {
    String? userId,
    List<RoomPlayer> gone = const [],
  }) {
    final everyone = [...snapshot.players, ...gone]
      ..sort((a, b) => a.seat - b.seat);
    final playing = [
      for (final player in everyone)
        if (!player.forfeited) player,
    ];
    return GameOutcome.of(
      snapshot.room.game,
      [
        for (final player in everyone)
          OutcomePlayer(
            userId: player.userId,
            name: player.name,
            seat: player.seat,
            score: player.score,
            hasLeft: player.forfeited,
            place: player.forfeited
                ? playing.length + 1
                : 1 + playing.where((p) => _isAbove(p, player)).length,
          ),
      ],
      userId: userId,
      rules: snapshot.room.rules,
    );
  }

  /// A game from history.
  factory GameOutcome.ofRecord(GameRecord record, {String? userId}) =>
      GameOutcome.of(
        record.game,
        [
          for (final player in record.players)
            OutcomePlayer(
              userId: player.userId,
              name: player.name,
              seat: player.seat,
              score: player.score,
              hasLeft: player.hasLeft,
              place: record.isLevel ? 1 : player.rank,
            ),
        ],
        userId: userId,
        rules: record.rules,
      );

  /// Whether [players] people at [game] are two teams. Three can only be a
  /// doubles game that someone left: it starts with two or four.
  static bool teamsIn(GameKind game, int players, [GameRules? rules]) =>
      players >= 3 &&
      (game == GameKind.carrom ||
          game == GameKind.rung ||
          (rules is LudoRules && rules.teams));

  /// The same, as someone who didn't play sees it.
  late final GameOutcome told = GameOutcome._(hasTeams: hasTeams, sides: sides);

  final bool hasTeams;

  /// Best first.
  final List<OutcomeSide> sides;
  final String? _userId;

  /// Everyone, best side first.
  Iterable<OutcomePlayer> get players => sides.expand((side) => side.players);

  /// The sides that share the first place: one, unless it is a tie.
  late final List<OutcomeSide> winningSides = [
    for (final side in sides)
      if (side.place == 1 && !side.hasLeft) side,
  ];

  Iterable<OutcomePlayer> get winners =>
      winningSides.expand((side) => side.players);

  bool get isTie => winningSides.length > 1;

  /// The side of who is looking. Null when they didn't play.
  late final OutcomeSide? mine = sides
      .where((side) => side.players.any((p) => p.userId == _userId))
      .firstOrNull;

  bool get iWon => result == OutcomeFor.win;

  late final OutcomeFor result = switch (mine) {
    null => OutcomeFor.watched,
    final side when side.players.any((p) => p.userId == _userId && p.hasLeft) =>
      OutcomeFor.left,
    OutcomeSide(place: > 1) => OutcomeFor.loss,
    _ when isTie => OutcomeFor.tie,
    _ => OutcomeFor.win,
  };

  /// How many sides played to the end.
  late final int sidesLeft = sides.where((side) => !side.hasLeft).length;

  /// Won because everyone else left, with nobody to beat.
  bool get isWalkover => sidesLeft == 1 && sides.length > 1;

  /// Snakes and Ludo give everyone a place: who finished first, then how far
  /// they came. Everywhere else it is the score.
  static bool _isAbove(RoomPlayer other, RoomPlayer player) {
    final placeOfOther = (other.state['place'] as num?)?.toInt();
    final place = (player.state['place'] as num?)?.toInt();
    if (place != null) return placeOfOther != null && placeOfOther < place;
    return placeOfOther != null || other.score > player.score;
  }

  /// Partners sit opposite: first and third in seat order against second and
  /// fourth. With someone missing, those who share the first place against
  /// the others.
  static List<List<OutcomePlayer>> _teams(List<OutcomePlayer> players) {
    if (players.length == 4) {
      final bySeat = [...players]..sort((a, b) => a.seat - b.seat);
      return [
        [bySeat[0], bySeat[2]],
        [bySeat[1], bySeat[3]],
      ];
    }
    bool isFirst(OutcomePlayer p) => p.place == 1 && !p.hasLeft;
    if (players.every(isFirst)) {
      return [
        for (final p in players) [p],
      ];
    }
    return [
      players.where(isFirst).toList(),
      players.where((p) => !isFirst(p)).toList(),
    ];
  }

  static int _teamPlace(
    List<OutcomePlayer> team,
    List<List<OutcomePlayer>> teams,
  ) {
    bool hasLeft(List<OutcomePlayer> team) => team.every((p) => p.hasLeft);
    bool beats(List<OutcomePlayer> a, List<OutcomePlayer> b) =>
        hasLeft(a) == hasLeft(b) ? _best(a) > _best(b) : hasLeft(b);
    return 1 +
        teams.where((other) => other.isNotEmpty && beats(other, team)).length;
  }

  static int _best(List<OutcomePlayer> team) => team
      .map((player) => player.score)
      .reduce((best, score) => score > best ? score : best);
}

/// One player, or partners, with the place they share.
final class OutcomeSide {
  OutcomeSide._(this.players, int? place)
    : place = place ?? players.first.place,
      score = GameOutcome._best(players);

  final List<OutcomePlayer> players;

  /// 1 for the winner. Level sides share a place.
  final int place;

  /// Partners share their score.
  final int score;

  /// Nobody of this side was there at the end.
  bool get hasLeft => players.every((player) => player.hasLeft);
}

final class OutcomePlayer {
  const OutcomePlayer({
    required this.userId,
    required this.name,
    required this.seat,
    required this.score,
    required this.place,
    this.hasLeft = false,
  });

  final String userId;
  final String name;
  final int seat;
  final int score;

  /// Their own place, as the game or the server counted it. In a team game
  /// the place of their [OutcomeSide] is the one to show.
  final int place;
  final bool hasLeft;
}
