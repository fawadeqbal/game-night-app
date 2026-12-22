import 'package:gn_game_engines/src/kat/kat_position.dart';
import 'package:gn_game_engines/src/kat/kat_rulebook.dart';
import 'package:gn_game_engines/src/kat/kat_state.dart';

/// A move as the screens show it, with the board after it. [toMap] and
/// [KatEvent.fromMap] are the server's form.
final class KatEvent {
  const KatEvent({
    required this.position,
    required this.lightSeat,
    required this.turn,
    this.end,
    this.winner,
    this.key,
  });

  factory KatEvent.fromMap(Map<String, Object?> map) => KatEvent(
    position: KatPosition.fromMap(map),
    lightSeat: (map['w'] as num?)?.toInt() ?? 0,
    turn: switch (map['mv']) {
      final Map<dynamic, dynamic> move => KatTurn.fromMap({
        ...move.cast(),
        'm': map['m'],
        'fly': map['fly'],
        'auto': map['auto'],
      }),
      _ => null,
    },
    end: KatEnd.values.asNameMap()[map['end']],
    winner: KatSide.of(map['win']),
    key: map['k'] as String?,
  );

  /// Whether [map] has a board in it.
  static bool isIn(Map<String, Object?>? map) => map?['b'] is String;

  final KatPosition position;
  final int lightSeat;

  /// Null when nobody moved: the players agreed to a draw.
  final KatTurn? turn;
  final KatEnd? end;
  final KatSide? winner;
  final String? key;

  Map<String, Object?> toMap(int size) => {
    ...position.toMap(size),
    'w': lightSeat,
    'mv': turn?.move.toMap(),
    'm': turn?.mills ?? 0,
    'end': end?.name,
    'win': winner?.code ?? 0,
    'k': key,
    'fly': turn?.hasFlown ?? false,
    'auto': turn?.isAuto ?? false,
  };
}
