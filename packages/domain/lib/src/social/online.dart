import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gn_domain/src/game_kind.dart';

part 'online.freezed.dart';

/// What a player is doing. The names are the ones the web app sends.
enum DoingWhat {
  menu('menu'),
  lobby('lobby'),

  /// In a room after a game.
  room('room'),
  search('search'),
  play('play'),
  cpu('cpu'),
  watch('watch');

  const DoingWhat(this.id);

  final String id;

  bool get isPlaying => this == play || this == cpu;
}

@freezed
abstract class Doing with _$Doing {
  const factory Doing(
    DoingWhat what, {
    GameKind? game,

    /// The lobby is open to anyone.
    @Default(false) bool isPublic,
  }) = _Doing;
}

/// Everyone who has the game open, by user id.
@freezed
abstract class Online with _$Online {
  const factory Online(Map<String, Doing> players) = _Online;

  const Online._();

  int count({GameKind? game, bool Function(DoingWhat what)? where}) => players
      .values
      .where((doing) => game == null || doing.game == game)
      .where((doing) => where?.call(doing.what) ?? true)
      .length;

  int playing({GameKind? game}) =>
      count(game: game, where: (what) => what.isPlaying);

  int searching({GameKind? game}) =>
      count(game: game, where: (what) => what == DoingWhat.search);
}

/// Who is online, and showing that this player is.
abstract interface class OnlineRepository {
  /// Everyone online, now and after each change. The player is online to
  /// others while someone listens. Null while there is no connection.
  Stream<Online?> watch();

  /// Players who have just changed what they wear or their photo. This player
  /// too, when it was on another phone.
  Stream<String> get restyled;

  /// Tells the others what this player is doing.
  void tell(Doing doing);
}
