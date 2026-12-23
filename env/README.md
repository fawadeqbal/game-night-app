# Build settings per flavor

Copy an example and fill it in. The real files (`env/dev.json`, `env/prod.json`) are git-ignored and never committed.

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
| `VAPID_PUBLIC_KEY` | For notifications in a browser: the public half of the key `send-push` signs with, the same as `vapidPublicKey` in the web app. Leave empty to run without them. |
| `FIREBASE_API_KEY`, `FIREBASE_PROJECT_ID`, `FIREBASE_SENDER_ID` | From the Firebase console, Project settings. Leave empty to run without Crashlytics and, on Android, without notifications. The steps are in ludo-game's `docs/push-notifications.md`. |
| `FIREBASE_ANDROID_APP_ID`, `FIREBASE_IOS_APP_ID` | The app ids of the Android and iOS apps registered in that Firebase project. |

CI builds with the example files, so a build never needs a secret.

## Local backend for the dev flavor

`tool/local_supabase.sh` starts Supabase in Docker with every migration from `ludo-game` at the commit in `supabase/WEB_REF`, then prints the URL and anon key for `env/dev.json`. `tool/local_supabase.sh stop` removes it. To test against newer migrations, bump `supabase/WEB_REF` in a PR.
