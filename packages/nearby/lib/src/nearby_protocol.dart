import 'package:gn_domain/gn_domain.dart';

/// What phones nearby say to each other. Every note has a `t`, which is one of
/// these.
///
/// A new kind of note is fine: older apps leave out what they don't know. When
/// the meaning of one changes, [version] goes up and the phones refuse each
/// other with "please update".
///
/// 2: carrom goes by the official laws, and both phones have to know them.
abstract final class NearbyProtocol {
  static const version = 2;

  // From a guest.
  static const hello = 'hello';
  static const ask = 'ask';

  // From the host.
  static const welcome = 'welcome';
  static const refused = 'refused';
  static const answer = 'answer';
  static const room = 'room';
  static const event = 'event';
  static const said = 'said';
  static const gone = 'gone';

  // From both.
  static const signal = 'signal';
  static const ping = 'ping';

  /// A phone says something at least this often.
  static const pingEvery = Duration(seconds: 3);

  /// Without a word for this long the other phone is gone.
  static const silence = Duration(seconds: 10);

  static NearbyNote note(String kind, [NearbyNote more = const {}]) => {
    't': kind,
    ...more,
  };
}

/// Why a host turns a phone away.
enum NearbyRefusal implements Exception {
  /// This app is older than the host's, or newer.
  version,
  wrongCode,

  /// Too many wrong codes: wait a little.
  tooManyTries,
  full,

  /// The game goes on without them.
  started,

  /// The host took them out.
  removed,

  /// Somebody with this account is here already.
  taken,
}

/// Everything a player can ask the referee, by name.
enum NearbyAsk {
  rename,
  rules,
  kick,
  seat,
  shuffle,
  start,
  rematch,
  reopen,
  leave,
  forfeit,
  close,
  say,
  roll,
  move,
  shoot,
  offerDraw,
  answerDraw,
  resign,
  late,
  skip,
  back,
}
