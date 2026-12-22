import 'package:freezed_annotation/freezed_annotation.dart';

/// Something to say with one tap during a game. It shows for a moment and
/// isn't kept.
@immutable
final class QuickEmote {
  const QuickEmote(this.id, this.value, {this.isPhrase = false});

  final String id;

  /// An emoji, or a few words in English.
  final String value;
  final bool isPhrase;

  /// What there is until the server's own list is known.
  static const builtIn = [
    QuickEmote('e_clap', '👏'),
    QuickEmote('e_fire', '🔥'),
    QuickEmote('e_wow', '😮'),
    QuickEmote('e_luck', '🍀'),
    QuickEmote('e_laugh', '😂'),
    QuickEmote('e_cry', '😭'),
    QuickEmote('p_nice', 'Nice roll!', isPhrase: true),
    QuickEmote('p_gg', 'Good game', isPhrase: true),
    QuickEmote('p_close', 'So close!', isPhrase: true),
    QuickEmote('p_turn', 'Your turn', isPhrase: true),
  ];
}

/// Stickers that come together.
enum StickerPack {
  /// Everyone has these.
  free,
  party,
  royal,
}

/// The stickers of the room chat. The server knows them by [name].
enum Sticker {
  gg('🤝'),
  lucky('🍀'),
  toogood('😎'),
  nexttime('😤'),
  haha('🤣'),
  ouch('💥'),
  hurry('⏰'),
  wow('🤩'),
  party('🎉', StickerPack.party),
  clutch('🔥', StickerPack.party),
  gl('🙏', StickerPack.party),
  oops('🙈', StickerPack.party),
  crown('👑', StickerPack.royal),
  bow('🙇', StickerPack.royal),
  boss('🦁', StickerPack.royal),
  gem('💎', StickerPack.royal);

  const Sticker(this.emoji, [this.pack = StickerPack.free]);

  final String emoji;
  final StickerPack pack;

  static List<Sticker> of(StickerPack pack) => [
    for (final sticker in values)
      if (sticker.pack == pack) sticker,
  ];
}

/// What the server lets through in a room's chat.
abstract final class ChatRules {
  static const emoji = ['😂', '🔥', '👏', '😮', '😡', '🎉', '😭', '🙏'];

  /// What people watching can send the players.
  static const cheers = ['👏', '🔥', '😮', '🍀', '😂'];
  static const longest = 200;

  /// Between two cheers of one watcher.
  static const cheerPause = Duration(milliseconds: 500);

  /// Between two quick emotes of one player.
  static const emotePause = Duration(seconds: 2);
}
