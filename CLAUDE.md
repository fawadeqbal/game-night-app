# Working in this repo

- The plan and tracker is `ludo-game/docs/flutter/PLAN.md`. Each PR is one task id; tick it there when the PR merges.
- The web app in ludo-game stays as it is: never edit its `js/`, `css/`, `index.html`, `sw.js`, `admin/` or `site/` as part of Flutter work.
- Backend changes must be additive (new RPC or new optional parameter). Never rename, remove or change the meaning of an RPC the web app uses.
- Colours, sizes, radii and fonts come from `packages/design_system` only, with values from `ludo-game/docs/flutter/DESIGN_TOKENS.md`.
- Only `packages/data` imports Supabase. `packages/domain` and `packages/game_engines` are pure Dart.
- Before a PR: `dart format .`, `flutter analyze` (no issues), and the tests in every package (see `.github/workflows/ci.yml`).
