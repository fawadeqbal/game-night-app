# Fonts

All under the SIL Open Font License 1.1 (the OFL files here).

- `LilitaOne-Regular.ttf` from google/fonts `ofl/lilitaone`.
- `Nunito-500/700/800/900.ttf`: static instances of google/fonts `ofl/nunito/Nunito[wght].ttf`, made with `fonttools varLib.instancer Nunito[wght].ttf wght=<w> --static`. These are the four weights the web app loads.
- `NotoNastaliqUrdu-400/700.ttf`: static instances of google/fonts `ofl/notonastaliqurdu/NotoNastaliqUrdu[wght].ttf`, made the same way. Used for Urdu letters, which the other two don't have.
- `NotoColorEmoji-Game.ttf` and `NotoSymbols-Game.ttf`: only the small pictures that the game itself uses, for browsers. Without them Flutter downloads 2 MB of them in ten pieces, and measures all text again for each. From the `NotoColorEmoji` and `NotoSansSymbols2` files of Google Fonts, with

      pyftsubset NotoColorEmoji.ttf --text="↩⏰☕⚓⚔⚙⚠⚡✅✨➕⭐🌆🌋🌹🍀🎁🎉🎟🎮🎯🎰🎲🏅🏆🏛🏮🏰🐉🐍👏👑👾💌💎💠💥💯💰📅📣📦🔄🔊🔔🔥😂😎😡😤😭😮🙇🙈🙏🚀🛍🛒🛠🛡🤝🤣🤩🥇🥈🥉🦁🦅🧊🧰🪙🪜" --unicodes=U+FE0F,U+200D --drop-tables+=SVG --layout-features='*' --no-hinting
      pyftsubset NotoSansSymbols2.ttf --unicodes=U+2713 --no-hinting

  Another picture still shows, but comes late. Add it here when the game starts to use it.
