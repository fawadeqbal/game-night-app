# Design token fixtures

`extract_colors.py` loads the web app's `css/theme.css` in Chrome and reads every semantic colour for all 12 boards in light and dark mode, as Chrome paints it (8-bit sRGB). It writes `packages/design_system/test/fixtures/web_colors.json`.

`packages/design_system/test/game_colors_test.dart` checks that `GameColors.resolve` lands on exactly the same values, with no tolerance.

`design_changes.css` holds the places where Flutter is deliberately better than the web. Every extractor adds it after the web's CSS (through `web.py`), so the fixtures are "the web plus our logged changes".

Re-run it whenever `css/theme.css` changes:

```sh
python3 tools/tokens/extract_colors.py ../ludo-game
```
