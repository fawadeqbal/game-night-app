# Game Night app (Flutter)

The iOS and Android app for Game Night. It sits next to the web app ([fawadeqbal/ludo-game](https://github.com/fawadeqbal/ludo-game)), which stays as it is. Both apps share one Supabase backend, so players on either app play together.

- **Plan and tracker:** [ludo-game/docs/flutter/PLAN.md](https://github.com/fawadeqbal/ludo-game/blob/main/docs/flutter/PLAN.md)
- **Design tokens (pixel-perfect source):** [ludo-game/docs/flutter/DESIGN_TOKENS.md](https://github.com/fawadeqbal/ludo-game/blob/main/docs/flutter/DESIGN_TOKENS.md)
- **Database:** migrations live in `ludo-game/supabase/migrations`. This repo never changes the database.

## Layout

```
apps/game                 the player app
apps/widgetbook           component catalog (cd apps/widgetbook && flutter run -d chrome)
packages/core             Result, Failure, logging, clock, l10n helpers
packages/domain           pure Dart entities and repository interfaces
packages/game_engines     GameEngine interface + the rules of each game
packages/data             Supabase repositories (the only Supabase import)
packages/design_system    tokens, board themes, shared widgets
packages/game_render      board renderers (widgets and Flame)
```

Dependencies point down only: `app → features → domain`; `data` implements `domain`; `domain` imports neither Flutter nor Supabase.

## Run

Flutter 3.50.3 (stable). This is a Dart pub workspace, so one `flutter pub get` at the root resolves everything.

```
flutter pub get
flutter analyze
cp env/dev.example.json env/dev.json   # fill in, see env/README.md
tool/local_supabase.sh                 # local backend for the dev flavor
cd apps/game && flutter run --dart-define-from-file=../../env/dev.json
```

The app also builds for a browser, where it is the game at gamenight.fawadiqbal.dev:

```
python3 tool/web_build.py --env env/prod.json   # apps/game/build/web, ready to put online
```

A browser can't find phones nearby or scan codes, so those are left out there. Vercel builds it from `main` with `tool/vercel_build.sh` (project `game-night-web-test`, also at https://game-night-web-test.vercel.app). Anywhere else, serve the folder with the headers in its `vercel.json`: they let Chrome draw on a thread of its own and keep files for good.

The web app that was at the address before is the Vercel project `game-night-classic`, built from `main` of ludo-game. What this app has no file for comes from there (`rewrites` in `vercel.json`): the admin panel at `/admin/`, the logo in sign-in emails and the offline page. Players keep their sign-in, settings and notifications (`old_web_app.dart`). To go back, move the domain to `game-night-classic` in Vercel.

Never commit keys: `env/*.json` is git-ignored.

Signed Android APKs are built by GitHub Actions: see [docs/android-release.md](docs/android-release.md).

## Rules

See section 4 of the plan. In short: no colours or sizes outside `design_system`, no Supabase outside `data`, no logic in widgets, files ≤ 400 lines, one task id per PR (`F2.3: Button component`).
