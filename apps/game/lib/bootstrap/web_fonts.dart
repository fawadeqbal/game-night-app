import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:gn_design_system/gn_design_system.dart';

/// Gets the Urdu letters, which `tool/web_build.py` keeps out of what a page
/// loads first because they are the biggest files of all.
///
/// Whoever reads Urdu waits for them. For others they come a little later:
/// a friend's name can be in Urdu too.
Future<void> prepareUrdu({required String? language}) async {
  const later = Duration(seconds: 4);
  final spoken = language ?? PlatformDispatcher.instance.locale.languageCode;
  if (spoken == 'ur') return _load();
  Timer(later, () => unawaited(_load()));
}

Future<void> _load() async {
  const package = 'packages/${GameFonts.package}';
  final letters = FontLoader('$package/${GameFonts.urdu}');
  for (final weight in const [400, 700]) {
    letters.addFont(
      rootBundle.load('$package/fonts/${GameFonts.urdu}-$weight.ttf'),
    );
  }
  try {
    await letters.load();
  } on Object catch (error) {
    // The browser's own Urdu letters do until the next time.
    debugPrint('No Urdu letters: $error');
  }
}

/// The small pictures in the game's own words and prices. The rest of them
/// come when someone uses one in a chat.
const _pictures =
    '⏰☕⚓⚔⚙⚠⚡✅✓✨➕⭐🌆🌋🌹🍀🎁🎉🎟🎮🎯🎰🎲🏅🏆🏛🏮🏰🐉🐍👏👑👾💌💎💠💥💯'
    '💰📅📣📦🔄🔊🔔🔥😂😎😡😤😭😮🙇🙈🙏🚀🛍🛒🛠🛡🤝🤣🤩🥇🥈🥉🦁🦅🧊🧰🪙🪜';

/// Gets [_pictures] while the player looks at the first page. A browser has
/// them in pieces, and with each piece that comes everything on the screen is
/// measured again, so they had better not come while a page opens.
void prepareEmoji() {
  const later = Duration(milliseconds: 1500);
  Timer(later, () {
    // Measuring them is what makes the engine ask for them.
    TextPainter(
        text: const TextSpan(text: _pictures),
        textDirection: TextDirection.ltr,
      )
      ..layout()
      ..dispose();
  });
}
