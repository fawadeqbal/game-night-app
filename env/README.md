# Build settings per flavor

Copy an example and fill it in. The real files (`env/dev.json`, `env/prod.json`) are git-ignored and never committed. Only the Firebase settings of the live game are, in `env/firebase.prod.json`: every copy of the app and the web game carries them. A release takes them from there, whatever `PROD_ENV_JSON` says (`tool/prod_env.py`).

```sh
cp env/dev.example.json env/dev.json
cd apps/game
flutter run --dart-define-from-file=../../env/dev.json
flutter build apk --release --dart-define-from-file=../../env/prod.json
```

| Key | What |
|---|---|
| `FLAVOR` | `dev` (local Supabase) or `prod` (the live project). Missing or unknown means `dev`. |
| `SUPABASE_URL` | The project's API URL. |
| `SUPABASE_ANON_KEY` | The public anon (publishable) key. Never a service key. |
| `FIREBASE_API_KEY`, `FIREBASE_PROJECT_ID`, `FIREBASE_SENDER_ID` | From the Firebase console, Project settings. Leave empty to run without Crashlytics and, on Android, without notifications. The steps are in ludo-game's `docs/push-notifications.md`. |
| `FIREBASE_ANDROID_APP_ID`, `FIREBASE_IOS_APP_ID` | The app ids of the Android and iOS apps registered in that Firebase project. |
| `FIREBASE_WEB_APP_ID`, `FIREBASE_WEB_PUSH_KEY` | For notifications in a browser: the app id of the web app registered in that Firebase project, and the public key under Cloud Messaging > Web Push certificates. Leave empty to run without them. |

CI builds with the example files, so a build never needs a secret.

## Local backend for the dev flavor

`tool/local_supabase.sh` starts Supabase in Docker with every migration from `ludo-game` at the commit in `supabase/WEB_REF`, then prints the URL and anon key for `env/dev.json`. `tool/local_supabase.sh stop` removes it. To test against newer migrations, bump `supabase/WEB_REF` in a PR.
