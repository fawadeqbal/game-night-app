import 'package:flutter/foundation.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:gn_domain/gn_domain.dart';

/// Who sits where at a card table, as whoever holds this phone sees it: they
/// are at the foot, and the others follow in the order of the game.
@immutable
final class CardSide {
  const CardSide._(this.seats, {required this.mine});

  /// [seats] are everyone's, in order.
  factory CardSide.of(PlayTable table, List<int> seats) {
    final players = table.view.snapshot.players;
    final mine = table.isShared
        ? table.onTurn?.seat
        : players
              .where((player) => player.userId == table.userId)
              .firstOrNull
              ?.seat;
    final at = mine == null ? 0 : seats.indexOf(mine);
    return CardSide._(
      at <= 0 ? seats : [...seats.skip(at), ...seats.take(at)],
      mine: mine,
    );
  }

  /// In the order of their places. The first is at the foot.
  final List<int> seats;

  /// Whose cards lie at the foot. Null for someone who only watches.
  final int? mine;

  int placeOf(int seat) => seats.indexOf(seat);

  /// Who sits in [seat]. The cards of someone who left may still be in the
  /// game, so they stay at the table.
  static RoomPlayer playerIn(PlayTable table, int seat) {
    final RoomSnapshot(:players, :room) = table.view.snapshot;
    return players.where((player) => player.seat == seat).firstOrNull ??
        RoomPlayer(
          userId: 'gone:$seat',
          name: (room.state['gone'] as Map?)?['$seat'] as String? ?? '–',
          seat: seat,
          forfeited: true,
        );
  }

  /// Their name, or null when it is this player.
  static String? nameOf(PlayTable table, int seat) {
    final player = playerIn(table, seat);
    return table.isMe(player) ? null : player.name;
  }
}
