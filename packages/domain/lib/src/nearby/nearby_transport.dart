import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/src/game_kind.dart';
import 'package:meta/meta.dart';

/// What goes from phone to phone: one JSON object at a time.
typedef NearbyNote = Map<String, Object?>;

/// A table on a phone nearby that others can come to.
@immutable
final class NearbyTable {
  const NearbyTable({
    required this.id,
    required this.version,
    required this.hostName,
    required this.game,
    required this.players,
    required this.places,
    this.isPlaying = false,
  });

  final String id;

  /// Of the messages its phone understands.
  final int version;
  final String hostName;
  final GameKind game;
  final int players;
  final int places;

  /// The game has begun, so only those who were in it can come back.
  final bool isPlaying;

  bool get isFull => players >= places;
}

/// The line between two phones. It says when it breaks and never mends:
/// whoever wants to go on opens another.
abstract interface class NearbyLine {
  /// Whether both phones are on one Wi-Fi or hotspot, and not only within
  /// Bluetooth's reach. Voice needs that.
  bool get isOnNetwork;

  /// What the other phone says, in order. Ends when the line breaks or either
  /// side closes it. One listener.
  Stream<NearbyNote> get notes;

  /// Nothing happens once the line is broken.
  void send(NearbyNote note);

  Future<void> close();
}

/// A table that other phones can find.
abstract interface class NearbyStand {
  /// A line for every phone that comes, before it is known whose it is. One
  /// listener.
  Stream<NearbyLine> get lines;

  /// Shows the table as it is now.
  Future<void> show(NearbyTable table);

  Future<void> close();
}

/// Whether a phone may look for others.
enum NearbyAccess {
  ready,

  /// The player has to allow it first.
  mustAsk,

  /// The player said no. Only the phone's settings can change that now.
  refused,

  /// Allowed, but Bluetooth or location is switched off.
  off,

  /// This phone can't do it.
  missing,
}

/// One way for phones to reach each other without a server. Games and screens
/// don't know which one it is.
abstract interface class NearbyTransport {
  Future<NearbyAccess> access();

  /// Asks the player. Nothing is asked when there is no need to.
  Future<NearbyAccess> askAccess();

  /// Lets other phones find [table].
  Future<Result<NearbyStand>> host(NearbyTable table);

  /// The tables around, now and whenever that changes. Looking stops with the
  /// last listener. A failure is why it can't look.
  Stream<Result<List<NearbyTable>>> find();

  Future<Result<NearbyLine>> join(NearbyTable table);
}
